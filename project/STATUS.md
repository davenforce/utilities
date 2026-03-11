# OMS Dev Database - Migration Status Report

**Generated:** 2026-03-09
**Database:** dev-oms-db-pg17 (oms_core database)

---

## Executive Summary

✅ **3 clients have been migrated** with a total of **5,059 contractors**

**Client Breakdown:**
1. **Yzer 3PL LLC** (Client ID: 1178) - 2,381 active contractors, 2,624 active contracts
2. **TForce** (Client ID: 1069) - 779 active contractors, 791 active contracts
3. **T & T Logistics LLC** (Client ID: 1579) - 57 active contractors, 59 active contracts

**Total Active Contractors:** 3,217 (63.6% of migrated contractors)

---

## Database Schema Overview

The OMS Dev database contains the following key databases:

| Database | Purpose |
|----------|---------|
| `oms_core` | **Core domain** - Party, Contract, Enrollment, Documents |
| `oms_contractor` | Contractor-specific services |
| `oms_user` | User accounts and authentication |
| `oms_document` | Document management |
| `oms_enrollment` | Enrollment workflows |
| `oms_settlement` | Settlement processing |
| `oms_integration` | External integrations |
| `oms_insurance` | Insurance policies |
| `oms_authorization` | Authorization and permissions |

### Party Schema (Unified Contractor/Client Model)

The `party` table is the foundation of the new unified schema:

```sql
party (
  id UUID PRIMARY KEY,
  party_type VARCHAR(20),         -- 'PERSON' or 'ORGANIZATION'
  legal_name VARCHAR(500),
  status VARCHAR(20),              -- 'ACTIVE' or 'INACTIVE'
  external_id VARCHAR(255),        -- Legacy ID for crosswalk
  party_attributes JSONB,          -- Flexible attribute storage
  created_at TIMESTAMP,
  updated_at TIMESTAMP
)
```

**Party Counts:**
- **Organizations:** 139 (133 active, 6 inactive) - These are clients
- **Persons:** 5,612 (1,810 active, 3,802 inactive) - These are contractors

---

## Migration Crosswalk (xwalk_bridge)

The `xwalk_bridge` table maps legacy IDs to new Party IDs:

| ID Type | Count | Purpose |
|---------|-------|---------|
| `CONTRACTOR_GUID` | 5,059 | Legacy contractor_guid → Party ID |
| `IC_ID` | 5,059 | Legacy IC ID (ICM) → Party ID |
| `USER_NUMERIC_ID` | 5,612 | Legacy user numeric ID → Party ID |

**Note:** All 5,059 contractors have both CONTRACTOR_GUID and IC_ID mappings, enabling bidirectional lookups between legacy systems and OMS.

---

## Migrated Clients - Detailed Analysis

### 1. Yzer 3PL LLC (Largest Client)

**Client Info:**
- **Party ID:** `1c724978-bb37-4186-b87e-677e81e92a3c`
- **External ID (Client ID):** `1178`
- **Status:** ACTIVE
- **Created:** 2025-04-08

**Migration Stats:**
- **Active Contractors:** 2,381
- **Active Contracts:** 2,624
- **Contract Date Range:** 2020-04-06 to 2026-03-04
- **Total Contractors (including inactive):** 2,934

**Sample Contractors:**

| Party ID | Legal Name | Status | External ID | Contractor GUID | IC ID |
|----------|-----------|---------|-------------|-----------------|-------|
| `00413d47-4818-47c4-bc71-5c5e4b0e2262` | Alex Hutchinson | ACTIVE | 846147 | `8890386A-C471-4359-4437-08DCC8FFCFFF` | 846147 |
| `002d091f-9061-4df9-97d9-31aa1e18b9af` | LORENA HERNANDEZ REYES | INACTIVE | 817564 | `6338C31D-F0BE-406A-C4BB-08DC8F85A810` | 817564 |
| `0054e939-415c-457a-a7f2-cd6f0f7d4481` | Tyreese Lofton | INACTIVE | 745471 | `2F47B3D4-D9D7-467A-012C-08DC01AB57B8` | 745471 |

---

### 2. TForce (Second Largest Client)

**Client Info:**
- **Party ID:** `ed5f6dbc-da93-4ec1-beb2-fd08ed880746`
- **External ID (Client ID):** `1069`
- **Status:** ACTIVE
- **Created:** 2023-07-18

**Migration Stats:**
- **Active Contractors:** 779
- **Active Contracts:** 791
- **Contract Date Range:** 2013-12-18 to 2025-10-08
- **Total Contractors (including inactive):** 1,510

---

### 3. T & T Logistics LLC (Newest Client)

**Client Info:**
- **Party ID:** `502eb6ff-c0b4-4b43-8f21-1408af8d3d5e`
- **External ID (Client ID):** `1579`
- **Status:** ACTIVE
- **Created:** 2026-01-07

**Migration Stats:**
- **Active Contractors:** 57
- **Active Contracts:** 59
- **Contract Date Range:** 2026-01-08 to 2026-02-24
- **Total Contractors (including inactive):** 60

---

## Sample Contractor Data Analysis

### Example: Alex Hutchinson (Yzer 3PL LLC Contractor)

**Party ID:** `00413d47-4818-47c4-bc71-5c5e4b0e2262`

#### Basic Info
- **Legal Name:** Alex Hutchinson
- **Status:** ACTIVE
- **External ID:** 846147
- **Contractor GUID:** `8890386A-C471-4359-4437-08DCC8FFCFFF`
- **IC ID:** 846147
- **Created:** 2024-09-11

#### Contact Information (party_contact)

| Type | Value | Status | Primary |
|------|-------|--------|---------|
| EMAIL | a.hutchinson1980@hotmail.com | ACTIVE | ✅ |
| PHONE_MOBILE | 9736686315 | ACTIVE | ✅ |
| PHONE_HOME | 973-668-6315 | ACTIVE | ❌ |

#### Address Information (party_address)

| Type | Address | City | State | ZIP | Primary |
|------|---------|------|-------|-----|---------|
| HOME | 523 4TH AVE | BETHLEHEM | PA | 18018 | ✅ |

#### Party Attributes (party_attributes JSONB)

**✅ Migrated Data:**

```json
{
  "work": {
    "ic_status": 1,
    "ic_type_id": 1,
    "based_state": null,
    "contracted_date": "2024-09-11",
    "terminated_date": null
  },
  "person": {
    "email": "a.hutchinson1980@hotmail.com",
    "phone": "9736686315",
    "last_name": "Hutchinson",
    "ssn_last4": "FD0F",
    "first_name": "Alex",
    "middle_name": null,
    "date_of_birth": "1980-01-12"
  },
  "identity": {
    "license_state": "PA",
    "license_expiration": null,
    "license_number_last4": null,
    "drivers_license_last4": "6564"
  },
  "sub_info": {
    "rollup_id": 152325,
    "rollup_guid": "759E7C0B-1F58-4CB5-B217-674C5C4BA459",
    "rollup_name": "LOLA & LOLA",
    "relationship_method": "ICP_ROLLUPS_SSN_MATCH",
    "master_contractor_guid": "6B28EB5F-E2B6-479B-987C-08D6553B28AF",
    "master_contractor_name": "KENNETH HUTCHINSON"
  },
  "legacy_ids": {
    "ic_id": 846147,
    "user_id": "00413D47-4818-47C4-BC71-5C5E4B0E2262",
    "rollup_id": 152325,
    "contractor_guid": "8890386A-C471-4359-4437-08DCC8FFCFFF",
    "user_numeric_id": 4966720
  },
  "icm_profile": {
    "user_id": "00413D47-4818-47C4-BC71-5C5E4B0E2262",
    "username": "a.hutchinson1980@hotmail.com",
    "user_status": 1,
    "last_activity": "2024-08-13 09:46:09.000",
    "user_numeric_id": 4966720
  },
  "data_sources": "ICM (CONTACTS, PHONES, USERS) + ICP (TBL_ICS)",
  "party_subtype": "CONTRACTOR",
  "contractor_type": "SUB",
  "enrichment_status": "ICP_ENRICHED"
}
```

**❌ NOT Migrated (Critical Blocker):**

According to `project/MIGRATION_STRATEGY.md` Phase 0 Blocker 1, the following ICM Dynamic3/Dynamic6 professional credentials are **NOT yet migrated**:

```json
{
  "work": {
    "dot_number": "...",           // ❌ MISSING
    "fmcsa_number": "...",          // ❌ MISSING
    "driver_license_number": "...", // ❌ MISSING (only last4 available)
    "driver_license_state": "...",  // ✅ Available (as "license_state")
    "driver_license_expiration": "..." // ❌ MISSING
  }
}
```

---

## Contract Relationships

### Contract Structure

Contracts link clients (ORGANIZATION parties) to contractors (PERSON parties):

```
contract (id, enrollment_id, contract_type, status, effective_date, termination_date)
  └─ contract_party (contract_id, party_id, role_type)
       ├─ role_type = 'CLIENT' (links to ORGANIZATION party)
       ├─ role_type = 'CONTRACTOR' (links to PERSON party)
       └─ role_type = 'MASTER_CONTRACTOR' (40 relationships)
```

**Contract Party Role Breakdown:**
- **CLIENT:** 5,044 relationships
- **CONTRACTOR:** 5,044 relationships
- **MASTER_CONTRACTOR:** 40 relationships (master-sub relationships)

---

## Migration Coverage Analysis

### What Has Been Migrated ✅

1. **Core Party Data**
   - Legal names
   - Party types (PERSON/ORGANIZATION)
   - Status (ACTIVE/INACTIVE)
   - External IDs for crosswalk

2. **Contact Information**
   - Email addresses
   - Phone numbers (mobile, home, business)
   - Primary contact flags

3. **Address Information**
   - Home addresses
   - City, state, ZIP
   - Primary address flags

4. **Legacy ID Mappings**
   - Contractor GUIDs → Party IDs
   - IC IDs → Party IDs
   - User Numeric IDs → Party IDs

5. **Contract Relationships**
   - Client-contractor contracts
   - Contract effective/termination dates
   - Master-sub contractor relationships

6. **Rich JSONB Attributes**
   - Person info (names, DOB, SSN last4)
   - Identity info (license state, license last4)
   - ICM profile data (username, status, last activity)
   - Sub/rollup relationships
   - Work history (contracted date, terminated date)
   - Data source attribution

### What Has NOT Been Migrated ❌

Per `project/MIGRATION_STRATEGY.md` Phase 0 - Critical Blockers:

1. **Professional Credentials (ICM Dynamic3/Dynamic6)**
   - DOT numbers
   - FMCSA numbers
   - Full driver's license numbers
   - Driver's license expiration dates

2. **Impact:** Blocks migration of:
   - `/contractors` endpoint (GET list)
   - `/contractors/{id}` endpoint (GET single contractor)
   - Related endpoints that expose professional credentials
   - **Represents 4.1M requests/month (90% of migration traffic)**

---

## Recommendations for UAT Fixture Capture

### Recommended Client for Testing: **Yzer 3PL LLC (Client ID 1178)**

**Reasons:**
1. ✅ **Largest dataset:** 2,381 active contractors (74% of all active contractors)
2. ✅ **Longest history:** Contracts dating back to 2020-04-06
3. ✅ **Representative sample:** Mix of active/inactive, sub/master relationships
4. ✅ **High volume:** 2,624 active contracts provide diverse test scenarios

### UAT Fixture Capture Strategy

Based on the migration strategy (Phase 1.2), prioritize these endpoints for Yzer 3PL LLC:

**Phase 2 Pilot - No ICM Blocker:**
1. ✅ `/contractors/{id}/phones` - **READY** (phones migrated, 824K requests/month)
   - Sample contractor: Alex Hutchinson (ID: 846147)
   - Has mobile + home phone
   - Primary phone flag set

**Phase 3 Core - Requires ICM Migration:**
2. ⏳ `/contractors` - **BLOCKED** (needs DOT/FMCSA data, 1.15M requests/month)
3. ⏳ `/contractors/{id}` - **BLOCKED** (needs DOT/FMCSA data, 904K requests/month)

**Phase 4 Remaining:**
4. ✅ `/contractors/{id}/clients` - **READY** (contract relationships migrated, 621K req/month)

### Sample Contractors for Fixture Capture

Use these Yzer 3PL LLC contractors for UAT testing:

| Contractor | Party ID | Status | Has Contacts? | Has Address? | Contract Date |
|------------|----------|--------|---------------|--------------|---------------|
| Alex Hutchinson | `00413d47-4818-47c4-bc71-5c5e4b0e2262` | ACTIVE | ✅ (email, 2 phones) | ✅ (home) | 2024-09-11 |
| LORENA HERNANDEZ REYES | `002d091f-9061-4df9-97d9-31aa1e18b9af` | INACTIVE | ✅ | ✅ | 2024-06-25 |
| Tyreese Lofton | `0054e939-415c-457a-a7f2-cd6f0f7d4481` | INACTIVE | ✅ | ✅ | 2023-12-27 |

---

## Database Connection Strings

### For .mcp.json Configuration

Update `.mcp.json` with these connection strings for each OMS database:

```json
{
  "mcpServers": {
    "postgres-oms-core": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-postgres",
        "postgresql://postgres:-#:Zl8?_lJcEdTwv#K:(CXuv<IpD@dev-oms-db-pg17.cxausyo8uxjr.us-east-1.rds.amazonaws.com:5432/oms_core"
      ]
    },
    "postgres-oms-contractor": {
      "command": "npx",
      "args": [
        "-y",
        "@modelcontextprotocol/server-postgres",
        "postgresql://postgres:-#:Zl8?_lJcEdTwv#K:(CXuv<IpD@dev-oms-db-pg17.cxausyo8uxjr.us-east-1.rds.amazonaws.com:5432/oms_contractor"
      ]
    }
  }
}
```

---

## Next Actions

### Immediate (Week 1)
1. ✅ **Confirm migration status** - Report findings to team
2. 🔴 **Block on ICM data migration** - Escalate to Data Engineering
3. ✅ **Start Phase 2 pilot with `/phones`** - No ICM blocker

### Short Term (Week 2-3)
4. ⏳ **Set up UAT environment** - Get VPN access, API credentials
5. ⏳ **Build fixture capture tooling** - Integration test harness
6. ⏳ **Capture `/phones` fixtures** - Use Yzer 3PL LLC sample contractors

### Medium Term (Week 4+)
7. ⏳ **Wait for ICM migration** - DOT/FMCSA/license data
8. ⏳ **Capture `/contractors` fixtures** - Once ICM blocker resolved
9. ⏳ **Begin GraphQL schema extensions** - Party queries, filters

---

## Related Documents

- `project/MIGRATION_STRATEGY.md` - Complete migration strategy
- `project/PARTY_SCHEMA_FINDINGS.md` - Party schema analysis
- `project/CONTRACTORS_API_FIELD_MAPPING.md` - Field mapping reference
- `project/feasibility_analysis/contractor_phones_endpoint.md` - /phones migration plan

---

## Database Query Examples

### Find all contractors for a client

```sql
SELECT
  contractor_p.id,
  contractor_p.legal_name,
  contractor_p.status,
  c.effective_date,
  c.termination_date
FROM party client_p
JOIN contract_party client_cp ON client_p.id = client_cp.party_id AND client_cp.role_type = 'CLIENT'
JOIN contract c ON client_cp.contract_id = c.id
JOIN contract_party contractor_cp ON c.id = contractor_cp.contract_id AND contractor_cp.role_type = 'CONTRACTOR'
JOIN party contractor_p ON contractor_cp.party_id = contractor_p.id
WHERE client_p.external_id = '1178'  -- Yzer 3PL LLC
  AND c.status = 'ACTIVE'
ORDER BY contractor_p.legal_name;
```

### Get contractor with all related data

```sql
-- Basic party info
SELECT * FROM party WHERE external_id = '846147';

-- Crosswalk IDs
SELECT * FROM xwalk_bridge WHERE party_id = '00413d47-4818-47c4-bc71-5c5e4b0e2262';

-- Contacts
SELECT * FROM party_contact WHERE party_id = '00413d47-4818-47c4-bc71-5c5e4b0e2262';

-- Addresses
SELECT * FROM party_address WHERE party_id = '00413d47-4818-47c4-bc71-5c5e4b0e2262';

-- Contracts
SELECT c.*
FROM contract c
JOIN contract_party cp ON c.id = cp.contract_id
WHERE cp.party_id = '00413d47-4818-47c4-bc71-5c5e4b0e2262'
  AND cp.role_type = 'CONTRACTOR';
```