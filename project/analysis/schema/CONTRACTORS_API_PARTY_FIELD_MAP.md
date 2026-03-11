# Contractors API → PARTY Schema Field Map

**Purpose:** Quick reference for where each REST API field lives in the PARTY schema
**Assumption:** Data is already migrated to PARTY schema by data team (ETL is out of scope)
**Based on:**
- extraction_patterns_guide 1.md (Section 9 - Target Table Patterns)
- ✅ **Actual OforceMacroServices codebase** (entity definitions confirmed)
- ✅ **Data team feedback** (3/6/2026)

---

## ✅ CONFIRMED from OforceMacroServices

**Key findings from actual OMS entity files:**

1. ✅ **Status Field:** `party.status` column (dedicated, not JSONB) - Enum: ACTIVE, INACTIVE, PENDING, UNKNOWN
2. ✅ **Master/Sub Relationships:** `party_relationship` table is **AUTHORITATIVE** - NO SSN joins!
3. ✅ **Locations:** `party_relationship` with `relationship_type='LOCATION_OF_CLIENT'` - NOT in contract_details
4. ✅ **Rollup Data:** **GONE** as first-class table. Only historical reference in `party_attributes->'legacy_ids'`
5. ✅ **party_attributes JSONB:** Contains `person`, `identity`, `work`, `organization`, `media`, `legacy_ids`, `master_info`, `sub_info` blocks

**See PARTY_SCHEMA_FINDINGS.md for detailed OMS codebase exploration results.**

---

## Query Strategy

**All queries use PARTY schema only.** Typical query structure:

```sql
SELECT
    -- From party table
    p.id,
    p.legal_name,
    p.status,
    p.party_attributes,  -- JSONB document with most fields

    -- From party_address (LEFT JOIN)
    pa.line1, pa.line2, pa.city, pa.state_province, pa.postal_code, pa.country,

    -- From party_contact (LEFT JOIN)
    pc_email.value AS email,
    pc_mobile.value AS mobile_phone,
    pc_home.value AS home_phone,

    -- From contract (JOIN)
    c.contract_date, c.termination_date, c.expected_termination_date,
    c.status AS contract_status, c.type AS contract_type,
    c.contract_details,  -- JSONB document

    -- From xwalk_bridge (LEFT JOIN for legacy IDs)
    xwalk_guid.external_id AS contractor_guid,
    xwalk_ic.external_id AS ic_id,

    -- From user_account (LEFT JOIN)
    ua.id AS account_id

FROM party p
JOIN contract c ON c.contractor_party_id = p.id
LEFT JOIN party_address pa ON pa.party_id = p.id AND pa.is_primary = true
LEFT JOIN party_contact pc_email ON pc_email.party_id = p.id AND pc_email.contact_type = 'EMAIL'
LEFT JOIN party_contact pc_mobile ON pc_mobile.party_id = p.id AND pc_mobile.contact_type = 'PHONE_MOBILE'
LEFT JOIN xwalk_bridge xwalk_guid ON xwalk_guid.party_id = p.id AND xwalk_guid.id_type = 'CONTRACTOR_GUID'
LEFT JOIN xwalk_bridge xwalk_ic ON xwalk_ic.party_id = p.id AND xwalk_ic.id_type = 'IC_ID'
LEFT JOIN user_account ua ON ua.party_id = p.id
```

---

## Field Mapping: GET /contractors/{contractor_id} (ContractorOutDto)

### Identity Fields

| REST API Field | PARTY Schema Location | Type | Notes |
|---|---|---|---|
| **id** | `xwalk_bridge.external_id` WHERE `id_type='CONTRACTOR_GUID'` | UUID | contractor_guid (legacy ID) |
| **of_id** | `xwalk_bridge.external_id` WHERE `id_type='IC_ID'` | string | IC_ID as string |
| **account_id** | `user_account.id` | UUID | Authentication account (joins to party.id) |
| **contractor_numeric_id** | `xwalk_bridge.external_id` WHERE `id_type='USER_NUMERIC_ID'` | int32 | Numeric user ID from ICM |
| **external_id** | `party.external_id` OR `party_attributes->'legacy'->>'external_id'` | string | Client-specific ID |

### Name Fields

| REST API Field | PARTY Schema Location | JSON Path | Notes |
|---|---|---|---|
| **first_name** | `party_attributes` | `->'person'->>'first_name'` | |
| **last_name** | `party_attributes` | `->'person'->>'last_name'` | |
| **middle_name** | `party_attributes` | `->'person'->>'middle_name'` | |
| **company_name** | `party.legal_name` OR `party_attributes` | `->'organization'->>'company_name'` | For master contractors |

**Query Example:**
```sql
SELECT
    party_attributes->'person'->>'first_name' AS first_name,
    party_attributes->'person'->>'last_name' AS last_name,
    party_attributes->'person'->>'middle_name' AS middle_name,
    COALESCE(party_attributes->'organization'->>'company_name', legal_name) AS company_name
FROM party
WHERE id = :party_id
```

### Contact Fields

| REST API Field | PARTY Schema Location | Notes |
|---|---|---|
| **email** | `party_contact.value` WHERE `contact_type='EMAIL'` | Use `is_primary=true` for primary email |

**Query Example:**
```sql
SELECT value AS email
FROM party_contact
WHERE party_id = :party_id
  AND contact_type = 'EMAIL'
  AND is_primary = true
```

### Address Fields

| REST API Field | PARTY Schema Location | Column | Notes |
|---|---|---|---|
| **address1** | `party_address` | `line1` | Use `is_primary=true` |
| **address2** | `party_address` | `line2` | Use `is_primary=true` |
| **city** | `party_address` | `city` | Use `is_primary=true` |
| **state** | `party_address` | `state_province` | Use `is_primary=true` |
| **postal_code** | `party_address` | `postal_code` | Use `is_primary=true` |
| **country** | `party_address` | `country` | Use `is_primary=true` |

**Query Example:**
```sql
SELECT
    line1 AS address1,
    line2 AS address2,
    city,
    state_province AS state,
    postal_code,
    country
FROM party_address
WHERE party_id = :party_id
  AND is_primary = true
  AND status = 'ACTIVE'
```

### Date Fields

| REST API Field | PARTY Schema Location | JSON Path | Notes |
|---|---|---|---|
| **date_of_birth** | `party_attributes` | `->'person'->>'date_of_birth'` | |
| **contracted_on** | `contract.contract_date` | | From contract table |
| **termination_date** | `contract.termination_date` | | From contract table |
| **expected_termination_date** | `contract.expected_termination_date` | | From contract table |
| **modified_at** | `party.updated_at` | | Timestamp column |

**Query Example:**
```sql
SELECT
    p.party_attributes->'person'->>'date_of_birth' AS date_of_birth,
    c.contract_date AS contracted_on,
    c.termination_date,
    c.expected_termination_date,
    p.updated_at AS modified_at
FROM party p
JOIN contract c ON c.contractor_party_id = p.id
WHERE p.id = :party_id
```

### PII Fields (Encrypted)

| REST API Field | PARTY Schema Location | JSON Path | Notes |
|---|---|---|---|
| **ssn** | `party_attributes` | `->'identity'->>'ssn'` | ⚠️ **Last 4 digits only** per extraction guide |
| **tin** | `party_attributes` | `->'identity'->>'tax_id'` | ⚠️ **Last 4 digits only** per extraction guide |

**⚠️ CRITICAL:** Per extraction_patterns_guide Section 9.2:
> PII: SSN/EIN stored as last-4 only (RIGHT(SSN, 4))

**If REST API returns full SSN/TIN, need to clarify:**
1. Is full SSN available somewhere in PARTY schema?
2. Or does REST API only return last 4?
3. Or is there a separate decryption service?

### License & DOT Fields

| REST API Field | PARTY Schema Location | JSON Path | Notes |
|---|---|---|---|
| **drivers_license_number** | `party_attributes` | `->'identity'->>'drivers_license_number'` | |
| **drivers_license_state** | `party_attributes` | `->'identity'->>'drivers_license_state'` | |
| **drivers_license_expiration_date** | `party_attributes` | `->'identity'->>'drivers_license_expiration_date'` | |
| **department_of_transportation_number** | `party_attributes` | `->'work'->>'dot_number'` | |
| **motor_carrier_number** | `party_attributes` | `->'work'->>'motor_carrier_number'` | |

**Query Example:**
```sql
SELECT
    party_attributes->'identity'->>'drivers_license_number' AS drivers_license_number,
    party_attributes->'identity'->>'drivers_license_state' AS drivers_license_state,
    party_attributes->'identity'->>'drivers_license_expiration_date' AS drivers_license_expiration_date,
    party_attributes->'work'->>'dot_number' AS department_of_transportation_number,
    party_attributes->'work'->>'motor_carrier_number' AS motor_carrier_number
FROM party
WHERE id = :party_id
```

### Status Fields

| REST API Field | PARTY Schema Location | Notes |
|---|---|---|---|
| **status** | `party.status` | ✅ **Confirmed:** Dedicated column (not JSONB). String enum: ACTIVE, INACTIVE, PENDING, UNKNOWN |

**Status Query:**
```sql
SELECT status  -- Dedicated column, not JSONB
FROM party
WHERE id = :party_id
```

**Status Mapping for REST API (integer codes):**
- `party.status` = "ACTIVE" → REST API returns 1
- `party.status` = "INACTIVE" → REST API returns 2
- `party.status` = "PENDING" → REST API returns 0
- `party.status` = "UNKNOWN" → REST API returns 3

### Location Fields

| REST API Field | PARTY Schema Location | Notes |
|---|---|---|---|
| **location** | `party_relationship` WHERE `relationship_type='LOCATION_OF_CLIENT'` | ✅ **Confirmed:** Use party_relationship (NOT contract_details) |
| **locations** | Multiple `party_relationship` WHERE `relationship_type='LOCATION_OF_CLIENT'` | Array of locations |

**⚠️ Data Team Confirmed:** Location is **NOT in contract_details JSONB**. Use `party_relationship` table.

**Query Example:**
```sql
-- Get all locations where contractor works
SELECT
    p_loc.id AS location_party_id,
    p_loc.legal_name AS location_name,
    pa_loc.line1 AS location_address,
    pa_loc.city AS location_city,
    pa_loc.state_province AS location_state
FROM party_relationship pr
JOIN party p_loc ON p_loc.id = pr.to_party_id
LEFT JOIN party_address pa_loc
    ON pa_loc.party_id = p_loc.id AND pa_loc.is_primary = true
WHERE pr.from_party_id = :contractor_party_id
  AND pr.relationship_type = 'LOCATION_OF_CLIENT'
  AND pr.status = 'ACTIVE'
ORDER BY p_loc.legal_name
```

**Alternative (for enrollment-specific location):**
```sql
-- Get location from enrollment
SELECT
    e.client_location_id,
    p_loc.legal_name
FROM enrollment e
JOIN party p_loc ON p_loc.id = e.client_location_id
WHERE e.contractor_party_id = :contractor_party_id
```

### Insurance & Media Fields

| REST API Field | PARTY Schema Location | JSON Path | Notes |
|---|---|---|---|
| **insured_id** | `contract.contract_details` | `->>'insured_id'` | JSONB field in contract |
| **profile_photo_uri** | `party_attributes` | `->'media'->>'profile_photo_uri'` | Photo URL |

**Query Example:**
```sql
SELECT
    p.party_attributes->'media'->>'profile_photo_uri' AS profile_photo_uri,
    c.contract_details->>'insured_id' AS insured_id
FROM party p
JOIN contract c ON c.contractor_party_id = p.id
WHERE p.id = :party_id
```

### Master/Sub Contractor Fields

| REST API Field | PARTY Schema Location | Notes |
|---|---|---|---|
| **type** | `party_attributes->'party_subtype'` OR `contract.type` | ✅ DIRECT, MASTER, SUB, ICM_ONLY (stored in party_attributes JSONB) |
| **master_contractor_id** | `party_relationship.from_party_id` WHERE `relationship_type='MASTER_SUB_CONTRACTOR'` | ✅ **Confirmed:** Use party_relationship (NO SSN joins!) |

**⚠️ CRITICAL - From User:** "We cannot lean on SSN anymore. We never should've joined on ssn."

**Old Way (GONE):**
```sql
-- ❌ Don't do this - no SSN joins!
SELECT master.*
FROM TBL_ICS sub
JOIN TBL_ROLLUPS r ON r.ID = sub.ROLLUPID
JOIN TBL_ICS master ON master.SSN = r.OWNER_SSN  -- ❌ NO!
```

**New Way (Correct):**
```sql
-- ✅ Use party_relationship table (NO SSN!)
SELECT
    pr.from_party_id AS master_party_id,
    p_master.legal_name AS master_name,
    xwalk.external_id AS master_contractor_guid
FROM party_relationship pr
JOIN party p_master ON p_master.id = pr.from_party_id
JOIN xwalk_bridge xwalk
    ON xwalk.party_id = pr.from_party_id
    AND xwalk.id_type = 'CONTRACTOR_GUID'
WHERE pr.to_party_id = :sub_party_id
  AND pr.relationship_type = 'MASTER_SUB_CONTRACTOR'
  AND pr.status = 'ACTIVE'
```

**Contractor Type Query:**
```sql
-- Get contractor type from party_attributes
SELECT
    party_attributes->>'party_subtype' AS contractor_type,  -- DIRECT, MASTER, SUB, ICM_ONLY
    party_attributes->'legacy_ids'->>'rollup_id' AS rollup_id_historical  -- Historical reference only
FROM party
WHERE id = :party_id
```

**Data Team Note:** "Rollup as a first-class data concept is gone. Rollup as a historical reference field inside a JSON blob still exists."

---

## Field Mapping: GET /contractors/{contractor_id}/phones (PhoneDto)

| REST API Field | PARTY Schema Location | Notes |
|---|---|---|
| **type** | `party_contact.contact_type` | PHONE_MOBILE, PHONE_HOME, PHONE_WORK, PHONE_OTHER |
| **number** | `party_contact.value` | Phone number string |
| **extension** | `party_contact.metadata` | JSONB: `->>'extension'` |

**Query Example:**
```sql
SELECT
    contact_type AS type,  -- PHONE_MOBILE, PHONE_HOME, etc.
    value AS number,
    metadata->>'extension' AS extension
FROM party_contact
WHERE party_id = :party_id
  AND contact_type LIKE 'PHONE_%'
  AND status = 'ACTIVE'
ORDER BY
    CASE contact_type
        WHEN 'PHONE_MOBILE' THEN 1
        WHEN 'PHONE_HOME' THEN 2
        WHEN 'PHONE_WORK' THEN 3
        ELSE 4
    END
```

---

## Field Mapping: GET /contractors/{contractor_id}/deposit-options (DepositOptionsDto)

**⚠️ CRITICAL:** This data is **NOT in PARTY schema**. This is settlements/payment data.

**Options:**
1. ❌ Query legacy ICP Settlement tables (violates PARTY-only constraint)
2. ✅ Return error "Out of scope - use legacy Settlements API"
3. ✅ Migrate payment data to new Payment schema (separate project)
4. ✅ GraphQL federation to legacy Settlements API

**Recommendation:** Out of scope for initial migration. Settlements API is not being migrated (per MIGRATION_SCOPE.md).

---

## Field Mapping: GET /contractors/{contractor_id}/ic_ids

**Returns:** IC_ID (integer)

**Query:**
```sql
SELECT external_id AS ic_id
FROM xwalk_bridge
WHERE party_id = :party_id
  AND id_type = 'IC_ID'
```

---

## Field Mapping: GET /contractors/{contractor_id}/rollup_ids (RollupDto)

**⚠️ Data Team:** "Rollup as a first-class data concept is gone. Rollup as a historical reference field inside a JSON blob still exists."

| REST API Field | PARTY Schema Location | JSON Path | Notes |
|---|---|---|---|
| **id** | `party_attributes` | `->'legacy_ids'->>'rollup_id'` | ✅ Historical reference only (TBL_ROLLUPS.ID from legacy) |
| **of_id** | Same as id | | "of_id" = "id" in response |

**Query Example (Historical Reference):**
```sql
SELECT
    party_attributes->'legacy_ids'->>'rollup_id' AS id,
    party_attributes->'legacy_ids'->>'rollup_id' AS of_id,
    party_attributes->'master_info'->>'rollup_name' AS rollup_name_historical
FROM party
WHERE id = :party_id
```

**⚠️ IMPORTANT:**
- Rollup is NO LONGER a table - it's just a legacy reference in party_attributes
- For current master/sub relationships, use `party_relationship` table with `relationship_type='MASTER_SUB_CONTRACTOR'`
- This endpoint may need to be deprecated or redefined to return master/sub relationships instead of rollup IDs

---

## Field Mapping: GET /contractors/{contractor_id}/clients (ContractorClientDto)

| REST API Field | PARTY Schema Location | Notes |
|---|---|---|---|
| **of_id** | `xwalk_bridge.external_id` WHERE `id_type='IC_ID'` | IC_ID |
| **client_name** | `party.legal_name` (client party) | Via party_relationship or contract.client_party_id |
| **client_id** | TBD | ICP client ID (legacy) |
| **icm_client_id** | `contract.client_party_id` | Client's party ID (GUID) |
| **payroll_frequency** | `contract.contract_details` | JSONB: `->>'payroll_frequency'` |
| **status** | `contract.status` | Contract status enum |
| **termination_date** | `contract.termination_date` | |
| **expected_termination_date** | `contract.expected_termination_date` | |
| **contracted_on** | `contract.contract_date` | |

**Query Example:**
```sql
SELECT
    xwalk.external_id AS of_id,
    p_client.legal_name AS client_name,
    c.client_party_id AS icm_client_id,
    c.contract_details->>'payroll_frequency' AS payroll_frequency,
    c.status,
    c.termination_date,
    c.expected_termination_date,
    c.contract_date AS contracted_on
FROM contract c
JOIN party p_client ON p_client.id = c.client_party_id
JOIN xwalk_bridge xwalk
    ON xwalk.party_id = c.contractor_party_id
    AND xwalk.id_type = 'IC_ID'
WHERE c.contractor_party_id = :party_id
```

---

## Field Mapping: GET /contractor-guids (PII Lookup)

**Input:** last_name, date_of_birth, government_id (SSN)
**Output:** contractor_guid

**⚠️ PROBLEM:** PARTY schema stores **SSN last 4 only** (per extraction guide Section 9.2).

**Cannot do full SSN lookup in PARTY schema.**

**Options:**
1. ❌ Query legacy TBL_ICS directly (violates PARTY-only constraint)
2. ✅ Return error "Deprecated - use authenticated user context"
3. ✅ Add hashed SSN lookup table in PARTY schema (privacy-preserving)
4. ✅ Deprecate this endpoint (privacy risk)

**Recommendation:** Discuss with security team. This endpoint enables SSN-based lookup which is a privacy risk.

---

## Field Mapping: GET /icm/user/{id} (IcmUserDto)

**Input:** id (numeric ICM user ID)

| REST API Field | PARTY Schema Location | Notes |
|---|---|---|---|
| **user_id** | `xwalk_bridge.external_id` WHERE `id_type='USER_NUMERIC_ID'` | Numeric user ID |
| **user_name** | `user_account.username` | |
| **first_name** | `party_attributes->'person'->>'first_name'` | |
| **last_name** | `party_attributes->'person'->>'last_name'` | |
| **dob** | `party_attributes->'person'->>'date_of_birth'` | |
| **email** | `user_account.email` OR `party_contact.value` WHERE `contact_type='EMAIL'` | |

**Query Example:**
```sql
SELECT
    xwalk.external_id::INTEGER AS user_id,
    ua.username AS user_name,
    p.party_attributes->'person'->>'first_name' AS first_name,
    p.party_attributes->'person'->>'last_name' AS last_name,
    p.party_attributes->'person'->>'date_of_birth' AS dob,
    ua.email
FROM xwalk_bridge xwalk
JOIN party p ON p.id = xwalk.party_id
JOIN user_account ua ON ua.party_id = p.id
WHERE xwalk.id_type = 'USER_NUMERIC_ID'
  AND xwalk.external_id = :user_id::TEXT
```

---

## Field Mapping: GET /mastersub/{contractor_id} (MasterSubOutDto)

| REST API Field | PARTY Schema Location | Notes |
|---|---|---|---|
| **id** | `xwalk_bridge.external_id` WHERE `id_type='CONTRACTOR_GUID'` | contractor_guid |
| **master_contractor_id** | Via `party_relationship` (see query below) | Master's contractor_guid |
| **of_id** | `xwalk_bridge.external_id` WHERE `id_type='IC_ID'` | IC_ID |
| **company_name** | `party.legal_name` OR `party_attributes->'organization'->>'company_name'` | |
| **first_name** | `party_attributes->'person'->>'first_name'` | |
| **last_name** | `party_attributes->'person'->>'last_name'` | |
| **middle_name** | `party_attributes->'person'->>'middle_name'` | |
| **email** | `party_contact.value` WHERE `contact_type='EMAIL'` | |
| **type** | `party.party_subtype` OR `contract.type` | MASTER, SUB, DIRECT, ICM_ONLY |
| **termination_date** | `contract.termination_date` | |
| **contracted_on** | `contract.contract_date` | |

**Query Example (with master lookup for subs):**
```sql
SELECT
    p.id AS party_id,
    xwalk_guid.external_id AS id,
    xwalk_ic.external_id AS of_id,
    p.legal_name AS company_name,
    p.party_attributes->'person'->>'first_name' AS first_name,
    p.party_attributes->'person'->>'last_name' AS last_name,
    p.party_attributes->'person'->>'middle_name' AS middle_name,
    pc.value AS email,
    p.party_subtype AS type,
    c.termination_date,
    c.contract_date AS contracted_on,
    -- Master contractor lookup (for subs only)
    xwalk_master.external_id AS master_contractor_id
FROM party p
LEFT JOIN party_contact pc
    ON pc.party_id = p.id AND pc.contact_type = 'EMAIL'
LEFT JOIN contract c
    ON c.contractor_party_id = p.id
LEFT JOIN xwalk_bridge xwalk_guid
    ON xwalk_guid.party_id = p.id AND xwalk_guid.id_type = 'CONTRACTOR_GUID'
LEFT JOIN xwalk_bridge xwalk_ic
    ON xwalk_ic.party_id = p.id AND xwalk_ic.id_type = 'IC_ID'
LEFT JOIN party_relationship pr_master
    ON pr_master.to_party_id = p.id
    AND pr_master.relationship_type = 'MASTER_SUB_CONTRACTOR'
LEFT JOIN xwalk_bridge xwalk_master
    ON xwalk_master.party_id = pr_master.from_party_id
    AND xwalk_master.id_type = 'CONTRACTOR_GUID'
WHERE xwalk_guid.external_id = :contractor_guid
```

---

## Key Questions for Data Team

### 1. party_attributes JSONB Structure

**Need to confirm exact JSON paths:**
- ✅ `party_attributes->'person'` (first_name, last_name, middle_name, date_of_birth)
- ✅ `party_attributes->'identity'` (ssn, tax_id, drivers_license_*)
- ✅ `party_attributes->'work'` (dot_number, motor_carrier_number)
- ✅ `party_attributes->'media'` (profile_photo_uri)
- ✅ `party_attributes->'organization'` (company_name for master contractors)
- ⚠️ `party_attributes->'rollup'` (rollup_id, rollup_name?) - **VERIFY**
- ⚠️ `party_attributes->'legacy'` (external_id, other legacy fields?) - **VERIFY**

### 2. Status Fields

**Which status should REST API return?**
- `party.status` (contractor's overall status)
- `contract.status` (specific contract status)
- Both? (depends on context)

### 3. Location Data

**Where is location data stored?**
- `contract.contract_details->>'location_name'` (single location)?
- `contract.contract_details->'locations'` (array)?
- `party_relationship` with `relationship_type='WORKS_AT_LOCATION'`?

### 4. PII (SSN/TIN)

**Confirm:** PARTY schema stores last 4 digits only?
- If yes: `/contractor-guids` endpoint cannot be implemented (needs full SSN)
- If no: Where is full SSN stored? How is it encrypted?

### 5. Rollup Data

**Where is rollup data stored?**
- `party_attributes->'rollup'` (cached)?
- Or must it be queried from legacy TBL_ROLLUPS? (violates PARTY-only constraint)

### 6. Payroll Frequency

**Is this field in PARTY schema?**
- `contract.contract_details->>'payroll_frequency'`?
- Or only in legacy TBL_CLIENTS?

---

## Summary

**Most fields are in `party_attributes` JSONB.** The key paths are:
- `party_attributes->'person'->>'...'` (names, DOB)
- `party_attributes->'identity'->>'...'` (SSN, license, TIN)
- `party_attributes->'work'->>'...'` (DOT, MC number)
- `party_attributes->'media'->>'...'` (photo)
- `party_attributes->'organization'->>'...'` (company name)

**Other key tables:**
- `party_address` - physical addresses
- `party_contact` - emails and phones
- `contract` - contract dates, status, type
- `xwalk_bridge` - legacy ID lookups (contractor_guid, IC_ID, user_numeric_id)
- `party_relationship` - master/sub relationships

**Blockers:**
1. ⚠️ PII (SSN) - stored as last 4 only, cannot support `/contractor-guids` endpoint
2. ⚠️ Settlements/payment data - not in PARTY schema (`/deposit-options` out of scope)
3. ⚠️ Need to verify party_attributes JSONB structure with data team

---

**Document Version:** 1.0
**Last Updated:** 2026-03-06
**Status:** DRAFT - Needs data team verification of party_attributes JSON paths
