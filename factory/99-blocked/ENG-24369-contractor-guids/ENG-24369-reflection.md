# ENG-24369: Contractor-Guids Reflection

## Status

🚫 **BLOCKED** — Moved to 99-blocked on 2026-03-27

---

## Blocker: OMS Party Schema Lacks SSN for PII Lookup

### Root Cause

The `GET /contractor-guids` endpoint requires matching a contractor by:
- `last_name`
- `date_of_birth`
- `government_id` (SSN, 9-digit plaintext input)
- `country_code`

The OMS party schema does **not** store full SSN. `party_attributes.person.ssn_last4` holds the last 4 hex characters of the encrypted SSN string — not the plaintext last 4 digits, and certainly not enough to verify a full SSN input.

Without SSN in the party model, this endpoint cannot be implemented purely against OMS data.

### Data Sources Investigated

| Source | Has SSN? | Has DOB? | Has last_name? | Coverage |
|--------|----------|----------|----------------|----------|
| `party.party_attributes.person` | No (ssn_last4 is hex, not verifiable) | ✅ Yes | ✅ Yes | ~15,500 migrated |
| `tbl_ICS` (bbd_staging) | ✅ Yes (3DES encrypted) | ✅ Yes | ✅ Yes | ~850K legacy |
| `contractor_guids` (contractors_uat SQL Server) | ✅ Yes (plaintext) | ✅ Yes | ✅ Yes | ~850K legacy |
| `contractor_guids_bkp` (oms_core postgres) | ✅ Yes (plaintext) | ✅ Yes | ✅ Yes | 1 row (test data only) |

### What the Legacy System Does

`api.contractors` queries `contractor_guids` table in the `contractors_uat` SQL Server database:
- `Server=uat-db.cmsprod.local`
- `Database=contractors_uat`
- `Table=dbo.contractor_guids`
- Match on: `last_name + date_of_birth + government_id (plaintext) + country_code`
- Returns: `contractor_guids.id` (UNIQUEIDENTIFIER)

### Current OMS Implementation (Partial)

`GetContractorGuids.cs` queries `tbl_ICS` (bbd_staging SQL Server):
- Encrypts incoming SSN with 3DES
- Matches `last_name + date_of_birth + encrypted_ssn`
- Returns `tbl_ICS.contractor_guid` → optionally mapped via `xwalk_bridge` to OMS party_id

**Problem**: `tbl_ICS.contractor_guid` and `contractor_guids.id` are likely the same GUID (same data
lineage), but this was not fully verified. 48/52 recorded fixture tests pass — the 4 failures are
not yet diagnosed.

### Path to Unblock

Two options:

**Option A — Wait for SSN migration to OMS**
OMS needs to store encrypted SSN in the party model (either in `party_attributes` or a dedicated
`party_identity` table). Once SSN is in OMS, this can be done purely against party + xwalk_bridge.

**Option B — Proxy to contractors_uat**
Add a SQL Server connection from OforceMacroServices to `contractors_uat` and query the
`contractor_guids` table directly. This keeps legacy behavior exactly and avoids the encryption
mismatch entirely. Requires infra work to expose `contractors_uat` to the OMS service.

Option A is preferred — it aligns with the migration goal. Option B is a pragmatic fallback if
this endpoint needs to ship before SSN migration is complete.

---

## What Was Accomplished

- Implemented `GetContractorGuids.cs` using tbl_ICS (48/52 tests pass)
- Recorded 50 fixture scenarios from UAT
- Wrote TEST_PLAN.md documenting recorded vs. synthetic fixture strategy
- Added MCP server config for `contractors_uat` database exploration
- Confirmed `contractor_guids_bkp` exists in oms_core but has only 1 row (not production data)
- Confirmed party schema has DOB + last_name but no verifiable SSN for full match

## Previous Reflection Notes

### Process Deviation
Jumped to implementation before fixtures were recorded. For next migration, strictly follow:
1. Record fixtures → 2. Write failing tests → 3. Implement

### tbl_ICS Country Code
`DDCountry` in tbl_ICS is mostly NULL — cannot implement country filtering from tbl_ICS.

### Naming Convention
Legacy uses camelCase (`lastName`), OMS uses snake_case (`last_name`).
