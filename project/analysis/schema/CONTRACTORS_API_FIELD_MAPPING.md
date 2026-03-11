# Contractors API Field Mapping

**Purpose:** Map REST API response fields to PARTY schema (PostgreSQL) for GraphQL/REST API implementation
**Source Documents:**
- `extraction_patterns_guide 1.md` - **HOW data was migrated** from ICM/ICP to PARTY (ETL reference)
- `contractors-api.json` - OpenAPI specification for REST API
- `portal_integration_guide.md` - Legacy ID mapping (xwalk_bridge)

## ⚠️ CRITICAL CONSTRAINT: PARTY SCHEMA ONLY

**NO LEGACY QUERIES**: The REST API will **ONLY** query the new PARTY schema. We will **NOT** query:
- ❌ TBL_ICS (Settlement database)
- ❌ ICM tables (ICM database)
- ❌ DynamoDB (ContractorGuids)
- ❌ Any other legacy data sources via "bridge pattern"

**Query Sources (Allowed)**:
- ✅ `party` table (and `party_attributes` JSONB)
- ✅ `party_address` table
- ✅ `party_contact` table
- ✅ `contract` table
- ✅ `party_relationship` table
- ✅ `xwalk_bridge` table (for legacy ID lookups only)
- ✅ `user_account` table

**How to Read This Document:**
- **"Source System" column**: Shows where data **originally came from** during ETL migration (for understanding data lineage)
- **"Source Table/Field" column**: Shows the legacy source (reference only - NOT queried by REST API)
- **"New Schema Access" section**: Shows **ACTUAL queries** the REST API will use (PARTY schema only)

**Data Migration is a Prerequisite**: ALL contractor data must be in PARTY schema BEFORE implementing REST API endpoints.

---

## Migration Context (Understanding Data Lineage)

The extraction_patterns_guide explains **how data was migrated** from legacy systems to PARTY schema:
1. **PARTY.ID = USERS.UNIQUEID (user_guid)**, NEVER TBL_ICS.CONTRACTOR_GUID
2. **ICM wins** when same field exists in both ICM and ICP during ETL: `COALESCE(icm_value, icp_value)`
3. **ICP is enrichment only** during ETL, never used for scoping/filtering
4. **Bridge pattern** was used during ETL: ESIGNINSTANCES → TBL_ESIGNENROLLMENT → TBL_ICS

**But for the REST API:** We only query the resulting PARTY schema tables. The bridge pattern is NOT used at query time.

---

## Table of Contents
- [GET /contractors/{contractor_id}](#get-contractorscontractor_id-contractoroutdto)
- [GET /contractor-guids](#get-contractor-guids)
- [GET /contractors/{contractor_id}/phones](#get-contractorscontractor_idphones-phonedto)
- [GET /contractors/{contractor_id}/deposit-options](#get-contractorscontractor_iddeposit-options-depositoptionsdto)
- [GET /contractors/{contractor_id}/ic_ids](#get-contractorscontractor_idic_ids)
- [GET /contractors/{contractor_id}/rollup_ids](#get-contractorscontractor_idrollup_ids-rollupdto)
- [GET /contractors/{contractor_id}/clients](#get-contractorscontractor_idclients-contractorclientdto)
- [GET /icm/user/{id}](#get-icmuserid-icmuserdto)
- [GET /mastersub/{contractor_id}](#get-mastersubcontractor_id-mastersuboutdto)

---

## GET /contractors/{contractor_id} (ContractorOutDto)

### Identity Fields

| REST API Field | Type | Legacy Source (ETL) | New Schema Query | Notes |
|---|---|---|---|---|
| **id** | UUID | TBL_ICS.CONTRACTOR_GUID | `xwalk_bridge.external_id` WHERE `id_type='CONTRACTOR_GUID'` | ⚠️ REST API uses contractor_guid as "id", but PARTY.ID = user_guid |
| **of_id** | string | TBL_ICS.ID (IC_ID) | `xwalk_bridge.external_id` WHERE `id_type='IC_ID'` | Integer IC_ID converted to string |
| **account_id** | UUID | USERS.UNIQUEID | `user_account.id` (joins to `party.id`) | This is the PARTY.ID in new schema |
| **contractor_numeric_id** | int32 | USERS.ID (numeric) | `xwalk_bridge.external_id` WHERE `id_type='USER_NUMERIC_ID'` | Numeric user ID from ICM |
| **external_id** | string | TBL_ICS.EXTERNALID | `party.external_id` OR `party_attributes->'legacy'->>'external_id'` | Client-specific ID |

**New Schema Query Example:**
```sql
SELECT
    p.id AS party_id,  -- PARTY.ID (user_guid)
    xwalk_guid.external_id AS id,  -- contractor_guid for REST API "id" field
    xwalk_ic.external_id AS of_id,  -- IC_ID
    ua.id AS account_id,  -- user account GUID
    xwalk_numeric.external_id::INTEGER AS contractor_numeric_id,
    p.external_id  -- client-specific external ID
FROM party p
JOIN user_account ua ON ua.party_id = p.id
LEFT JOIN xwalk_bridge xwalk_guid
    ON xwalk_guid.party_id = p.id AND xwalk_guid.id_type = 'CONTRACTOR_GUID'
LEFT JOIN xwalk_bridge xwalk_ic
    ON xwalk_ic.party_id = p.id AND xwalk_ic.id_type = 'IC_ID'
LEFT JOIN xwalk_bridge xwalk_numeric
    ON xwalk_numeric.party_id = p.id AND xwalk_numeric.id_type = 'USER_NUMERIC_ID'
WHERE p.id = :party_id
```

**Key Decision:** REST API uses `contractor_guid` as primary identifier, but new schema uses `user_guid` (PARTY.ID). How do we handle the identifier mismatch?

**Options:**
1. ✅ **Recommended**: Keep REST API using contractor_guid (lookup via `xwalk_bridge`)
   - Path parameter: `/contractors/{contractor_guid}`
   - Query: `xwalk_bridge.party_id` WHERE `external_id = :contractor_guid AND id_type = 'CONTRACTOR_GUID'`
   - Response includes contractor_guid as "id" field
2. Change REST API to use user_guid (breaking change for clients)
3. Support both (expose both in response, accept both in path parameter)

---

### Name Fields

| REST API Field | Type | Source System | Source Table/Field | Join Path | Transformation | Priority |
|---|---|---|---|---|---|---|
| **company_name** | string | ICM + ICP | COALESCE(icm, icp) | See below | Coalesce | ICM first |
| **first_name** | string | ICM + ICP | COALESCE(icm, icp) | See below | Coalesce | ICM first |
| **last_name** | string | ICM + ICP | COALESCE(icm, icp) | See below | Coalesce | ICM first |
| **middle_name** | string | ICM + ICP | COALESCE(icm, icp) | See below | Coalesce | ICM first |

**ICM Name Sources:**
```
USERS.ID(numeric) → USERCONTACTS.USERID → CONTACTS.ID
    → CONTACTS.FIRSTNAME
    → CONTACTS.LASTNAME
    → CONTACTS.COMPANYNAME (for company_name)
Dedup: ROW_NUMBER() OVER (PARTITION BY user_guid ORDER BY CONTACTS.ID)
```

**ICP Name Sources:**
```
[bridge] → TBL_ICS.FNAME
         → TBL_ICS.LNAME
         → TBL_ICS.MNAME
         → TBL_ICS.COMPANY_NAME
```

**New Schema Access:**
```sql
-- Via PARTY table
SELECT
    legal_name,  -- company_name
    PARTY_ATTRIBUTES->'person'->>'first_name',
    PARTY_ATTRIBUTES->'person'->>'last_name',
    PARTY_ATTRIBUTES->'person'->>'middle_name'
FROM party
WHERE id = :user_guid
```

**⚠️ DECISION NEEDED:** Does GraphQL ContractorsQuery expose name fields? Or do we query PARTY table directly?

---

### Contact Fields

| REST API Field | Type | Source System | Source Table/Field | Join Path | Transformation | Priority |
|---|---|---|---|---|---|---|
| **email** | string | ICM + ICP | COALESCE(icm, icp, membership) | See below | LOWER(TRIM(...)) | ICM first |

**ICM Email Sources:**
```
1. CONTACTS.EMAILADDRESSES (XML parse):
   REGEXP_SUBSTR(CONTACTS.EMAILADDRESSES, '<EmailAddress>([^<]+)</EmailAddress>', 1, 1, 'e', 1)

2. USERMEMBERSHIP.EMAIL:
   USERS.ID → USERMEMBERSHIP.USERID → USERMEMBERSHIP.EMAIL
```

**ICP Email Sources:**
```
3. TBL_ICS.EMAIL (via [bridge])
4. TBL_ESIGNENROLLMENT.EMAIL (via [bridge])
```

**Priority:** `COALESCE(icm_contacts_email, icm_membership_email, icp_email, enrollment_email)`

**New Schema Access:**
```sql
-- Via PARTY_CONTACT table
SELECT value
FROM party_contact
WHERE party_id = :user_guid
  AND contact_type = 'EMAIL'
ORDER BY is_primary DESC
LIMIT 1
```

**⚠️ DECISION NEEDED:** Which email source is authoritative? User says "PARTY wins" for writes, but reads need priority order.

---

### Address Fields

| REST API Field | Type | Source System | Source Table/Field | Join Path | Transformation |
|---|---|---|---|---|---|
| **address1** | string | ICM + ICP | COALESCE(icm, icp) | See below | Trim/normalize |
| **address2** | string | ICM + ICP | COALESCE(icm, icp) | See below | Trim/normalize |
| **city** | string | ICM + ICP | COALESCE(icm, icp) | See below | Trim/normalize |
| **state** | string | ICM + ICP | COALESCE(icm, icp) | See below | Uppercase |
| **country** | string | ICM + ICP | COALESCE(icm, icp, 'USA') | See below | 'United States' → 'USA' |
| **postal_code** | string | ICM + ICP | COALESCE(icm, icp) | See below | Strip non-numeric, first 5 |

**ICM Address Source (HOME):**
```
USERS.ID(numeric) → USERADDRESSES.USERID → ADDRESSES.ID
    WHERE ADDRESSTYPE = 1  -- 1=home, 2=secondary
    → ADDRESSES.LINE1 (address1)
    → ADDRESSES.LINE2 (address2)
    → ADDRESSES.CITY
    → ADDRESSES.STATE
    → ADDRESSES.COUNTRY
    → ADDRESSES.POSTALCODE
Dedup: PARTITION BY (user_guid, ADDRESSTYPE) ORDER BY ADDRESSES.ID DESC
```

**ICP Address Source:**
```
[bridge] → TBL_ICS.ADDR1
         → TBL_ICS.ADDR2
         → TBL_ICS.CITY
         → TBL_ICS.STATE
         → TBL_ICS.ZIP
         → TBL_ICS.COUNTRY

Fallback: TBL_ESIGNENROLLMENT.ADDR* fields
```

**New Schema Access:**
```sql
-- Via PARTY_ADDRESS table
SELECT
    address_line1,
    address_line2,
    city,
    state,
    country,
    postal_code
FROM party_address
WHERE party_id = :user_guid
  AND address_type = 'HOME'  -- or 'BUSINESS'
ORDER BY updated_at DESC
LIMIT 1
```

**⚠️ DECISION NEEDED:** Should REST API return HOME or BUSINESS address? Or both? Current behavior?

---

### Date Fields

| REST API Field | Type | Source System | Source Table/Field | Join Path | Transformation |
|---|---|---|---|---|---|
| **date_of_birth** | datetime | ICP | TBL_ICS.DATEOFBIRTH | [bridge] | Format as ISO 8601 |
| **contracted_on** | datetime | ICM + ICP | COALESCE(icm, icp) | See below | Format as ISO 8601 |
| **termination_date** | datetime | ICP | TBL_ICS.TERMDATE | [bridge] | Format as ISO 8601 |
| **expected_termination_date** | datetime | ICP | TBL_ICS.EXPECTED_TERMDATE? | [bridge] | Format as ISO 8601 |
| **modified_at** | datetime | ICM + ICP | MAX(icm_date, icp_date) | Multiple | Latest modification |

**Contracted Date Sources:**
```
1. ORIGINALCONTRACTDATES.CONTRACTDATE (authoritative)
   ESIGNINSTANCES.ID → ORIGINALCONTRACTDATES.ENROLLMENTID

2. ESIGNINSTANCES.FINISHED (fallback)
   When STATUS = 6 (COMPLETED)

3. TBL_ICS.CONTDATE (ICP alternative)
   Via [bridge]
```

**Priority:** `COALESCE(ORIGINALCONTRACTDATES.CONTRACTDATE, ESIGNINSTANCES.FINISHED, TBL_ICS.CONTDATE)`

**New Schema Access:**
```sql
-- Via CONTRACT table
SELECT effective_date
FROM contract
JOIN contract_party cp ON cp.contract_id = contract.id
WHERE cp.party_id = :user_guid
  AND cp.role = 'CONTRACTOR'
ORDER BY effective_date DESC
LIMIT 1

-- Or via PARTY_ATTRIBUTES
SELECT PARTY_ATTRIBUTES->'person'->>'date_of_birth'
FROM party
WHERE id = :user_guid
```

**⚠️ DECISION NEEDED:** Which contracted_on date should be returned if contractor has multiple contracts/enrollments?

---

### License & DOT Fields

| REST API Field | Type | Source System | Source Table/Field | Join Path | Transformation |
|---|---|---|---|---|---|
| **drivers_license_number** | string | ICP | TBL_ICS.LICENSE_NUMBER? | [bridge] | Mask/encrypt? |
| **drivers_license_state** | string | ICP | TBL_ICS.LICENSE_STATE? | [bridge] | Uppercase |
| **drivers_license_expiration_date** | datetime | ICP | TBL_ICS.LICENSE_EXP? | [bridge] | Format as ISO 8601 |
| **department_of_transportation_number** | string | ICP | TBL_ICS.DOT_NUMBER? | [bridge] | Direct |
| **motor_carrier_number** | string | ICP | TBL_ICS.MC_NUMBER? | [bridge] | Direct |

**⚠️ CRITICAL DECISION:** Are these fields in TBL_ICS? Or in ICDOCUMENTS (documents)? Need to verify actual column names.

**Options:**
1. Fields are in TBL_ICS (simple bridge query)
2. Fields are in DOCUMENT table as uploaded documents (complex join via enrollment)
3. Fields are in PARTY_ATTRIBUTES JSON (check extraction patterns)

**New Schema Access (if in PARTY_ATTRIBUTES):**
```sql
SELECT
    PARTY_ATTRIBUTES->'identity'->>'drivers_license_number',
    PARTY_ATTRIBUTES->'identity'->>'drivers_license_state',
    PARTY_ATTRIBUTES->'identity'->>'drivers_license_expiration_date',
    PARTY_ATTRIBUTES->'work'->>'department_of_transportation_number',
    PARTY_ATTRIBUTES->'work'->>'motor_carrier_number'
FROM party
WHERE id = :user_guid
```

---

### PII Fields

| REST API Field | Type | Source System | Source Table/Field | Join Path | Transformation |
|---|---|---|---|---|---|
| **ssn** | string | ICP | TBL_ICS.SSN | [bridge] | **Last 4 only:** RIGHT(SSN, 4) |
| **tin** | string | ICP | TBL_ICS.EIN | [bridge] | **Last 4 only:** RIGHT(EIN, 4) |

**⚠️ SECURITY WARNING:** Extraction patterns guide states PII is stored as **last 4 digits only** in PARTY schema (Section 9.2).

**Current REST API behavior:** Does it return full SSN/TIN or last 4? Need to verify.

**New Schema Access:**
```sql
SELECT
    PARTY_ATTRIBUTES->'identity'->>'ssn_last4',
    PARTY_ATTRIBUTES->'business'->>'ein_last4'
FROM party
WHERE id = :user_guid
```

**If full SSN is needed:**
- Must query TBLICS directly via bridge
- Requires elevated permissions
- May need separate encrypted storage

---

### Status Fields

| REST API Field | Type | Source System | Source Table/Field | Join Path | Transformation |
|---|---|---|---|---|---|
| **status** | int32 | ICM + ICP | COALESCE(icm, icp) | See below | Status code mapping |

**ICM Status Mapping:**
```
USERS.STATUS:
  0 → PENDING (0)
  1 → ACTIVE (1)
  2 → LOCKED (2)
  3 → INACTIVE (3)
```

**ICP Status Mapping:**
```
TBL_ICS.ICSTATUS:
  1 → ACTIVE (1)
  2 → INACTIVE (3)
  4 → DEACTIVATED (4)
  5/6 → IN_PROCESS (5)
```

**New Schema:**
```sql
SELECT status  -- Enum: PENDING, ACTIVE, LOCKED, INACTIVE
FROM party
WHERE id = :user_guid
```

**⚠️ DECISION NEEDED:**
1. Does REST API use ICM status codes or ICP status codes?
2. If contractor has different status in ICM vs ICP, which wins?
3. Map status enum to integer codes for backward compatibility

---

### Location Fields

| REST API Field | Type | Source System | Source Table/Field | Join Path | Transformation |
|---|---|---|---|---|---|
| **location** | string | ICM | CLIENTLOCATIONS.NAME | See below | First location name |
| **locations** | array[string] | ICM | CLIENTLOCATIONS.NAME | See below | All location names |

**ICM Source:**
```
ESIGNINSTANCES.CLIENTID → CLIENTS.ID
ESIGNINSTANCES.LOCATION* fields (need to verify structure)

Or via enrollment:
ENROLLMENT.CLIENT_PARTY_ID → PARTY_RELATIONSHIP
  WHERE RELATIONSHIP_TYPE = 'LOCATION_OF_CLIENT'
```

**New Schema Access:**
```sql
-- Via PARTY_RELATIONSHIP
SELECT p.legal_name
FROM party_relationship pr
JOIN party p ON p.id = pr.to_party_id
WHERE pr.from_party_id = :user_guid
  AND pr.relationship_type = 'WORKS_FOR_CLIENT'
ORDER BY pr.effective_date DESC
```

**⚠️ DECISION NEEDED:** Verify if REST API returns client locations or work locations. Are these the same?

---

### Insurance Fields

| REST API Field | Type | Source System | Source Table/Field | Join Path | Transformation |
|---|---|---|---|---|---|
| **insured_id** | UUID | External (Insurance API) | Insurance.Contractor.ID? | Via CONTRACTOR_GUID | Direct |
| **profile_photo_uri** | string | ICM or ICP | ICDOCUMENTS? / USERS? | TBD | S3 URL |

**⚠️ CRITICAL DECISION:**
1. **insured_id:** This is from external Insurance API. Does it use contractor_guid or user_guid? Need to check Insurance schema.
2. **profile_photo_uri:** Where is this stored? S3 bucket? ICDOCUMENTS table? PARTY_ATTRIBUTES JSON?

**Likely Source for insured_id:**
```
Insurance API uses TBL_ICS.CONTRACTOR_GUID as primary identifier
To get insured_id from user_guid:
  1. user_guid → party_external_id (id_type='CONTRACTOR_GUID') → contractor_guid
  2. Query Insurance API with contractor_guid
  3. Return insured_id
```

---

## GET /contractor-guids

**Purpose:** Lookup contractor_guid by PII (last_name, dob, ssn)

**Input Parameters:**
- last_name (string)
- date_of_birth (date)
- government_id (string, 9 digits) - SSN
- country_code (string, 3 chars)

**Response:** contractor_guid (string UUID)

### Implementation Strategy

**Current (Legacy):**
```sql
-- Query ICP directly
SELECT CONTRACTOR_GUID
FROM TBL_ICS
WHERE LOWER(LNAME) = LOWER(:last_name)
  AND DATEOFBIRTH = :date_of_birth
  AND SSN = :government_id  -- Full SSN comparison
```

**New Schema (PROBLEM):**
- PARTY stores **SSN last 4 only** (per extraction patterns guide)
- Cannot do full SSN lookup in PARTY schema
- **Must query TBLICS directly** via bridge

**Migration Options:**

**Option 1: Keep querying TBLICS (read-only)**
```sql
-- Query legacy ICP, return contractor_guid
SELECT ic.CONTRACTOR_GUID
FROM TBL_ICS ic
WHERE LOWER(ic.LNAME) = LOWER(:last_name)
  AND ic.DATEOFBIRTH = :date_of_birth
  AND ic.SSN = :government_id
```

**Option 2: Store hashed SSN in PARTY for lookup**
```sql
-- New PARTY_PII_LOOKUP table (hashed SSN for privacy)
SELECT party_id  -- user_guid
FROM party_pii_lookup
WHERE last_name_hash = MD5(LOWER(:last_name))
  AND dob_hash = MD5(:date_of_birth)
  AND ssn_hash = SHA256(:government_id)

-- Then resolve user_guid → contractor_guid via party_external_id
SELECT external_id  -- contractor_guid
FROM party_external_id
WHERE party_id = :user_guid
  AND id_type = 'CONTRACTOR_GUID'
```

**Option 3: Deprecate endpoint**
- This endpoint enables SSN-based lookup (privacy risk)
- Consider replacing with authenticated user-context lookups
- Clients must already know contractor_guid to make API calls

**⚠️ CRITICAL DECISION:**
1. Keep querying TBLICS directly? (simple, but keeps dependency)
2. Add PII lookup table? (complex, security implications)
3. Deprecate endpoint? (breaking change for clients)

---

## GET /contractors/{contractor_id}/phones (PhoneDto)

**Response Schema:**
```json
{
  "type": "string",      // "MOBILE", "HOME", "WORK", "OTHER"
  "number": "string",
  "extension": "string"
}
```

### Field Mapping

| REST API Field | Source System | Source Table/Field | Join Path | Transformation |
|---|---|---|---|---|---|
| **type** | ICM + ICP | Multiple | See below | Type mapping |
| **number** | ICM + ICP | COALESCE(icm, icp) | See below | Phone formatting |
| **extension** | ICP | TBL_ICS.PHWORK_EXT? | [bridge] | Direct |

**ICM Phone Source:**
```
CONTACTS.ID → PHONES.CONTACTID
    → PHONES.NUMBER
    → PHONES.TYPE:
        1 → MOBILE
        0 → HOME
        else → OTHER
Priority: TYPE=1 (mobile) first
```

**ICP Phone Sources:**
```
[bridge] → TBL_ICS.PHMOBILE (type: MOBILE)
         → TBL_ICS.PHHOME (type: HOME)
         → TBL_ICS.PHWORK (type: WORK)
         → TBL_ESIGNENROLLMENT.CELLPHONE (type: MOBILE)
         → TBL_ESIGNENROLLMENT.HOMEPHONE (type: HOME)
```

**Priority:** `COALESCE(icm_phone, icp_phone, enrollment_phone)` per type

**New Schema Access:**
```sql
-- Via PARTY_CONTACT table
SELECT
    contact_type,  -- PHONE_MOBILE, PHONE_HOME, PHONE_WORK, PHONE_OTHER
    value,         -- phone number
    metadata->>'extension'
FROM party_contact
WHERE party_id = :user_guid
  AND contact_type LIKE 'PHONE_%'
ORDER BY
    CASE contact_type
        WHEN 'PHONE_MOBILE' THEN 1
        WHEN 'PHONE_HOME' THEN 2
        WHEN 'PHONE_WORK' THEN 3
        ELSE 4
    END
```

**⚠️ DECISION NEEDED:** Does REST API return all phones or just primary? Current behavior?

---

## GET /contractors/{contractor_id}/deposit-options (DepositOptionsDto)

**Response Schema:**
```json
{
  "client_id": 123,
  "client_name": "Acme Corp",
  "has_business": true,
  "business_id": 456,
  "business_name": "John's Trucking LLC",
  "payment_option": 1,
  "payment_option_name": "Direct Deposit",
  "has_held_funds": false,
  "has_direct_deposit": true,
  "direct_deposit_type": 1,
  "direct_deposit_type_name": "Checking",
  "direct_deposit_routing": "123456789",
  "direct_deposit_account": "****1234",
  "direct_deposit_country": "USA",
  "has_payment_card": false,
  "payment_card_option": null,
  "payment_card_customer_id": null,
  "payment_card_number": null,
  "payment_card_number_mask": null,
  "payment_card_status": null,
  "has_check": true
}
```

### Source System

**⚠️ CRITICAL:** This data is **NOT in PARTY schema**. This is **settlements/payment data** stored in **legacy ICP Settlement tables**.

**ICP Settlement Tables:**
- TBL_BANKS (direct deposit info)
- TBL_CHECKS (check history)
- TBL_CARDHOLDERS (payment card info)
- TBL_CLIENTS (client info)
- TBL_BUSINESS (business info for rollups)

**Bridge Path:**
```
user_guid → party_external_id (id_type='IC_ID') → ic_id
  → TBL_ICS (ICID = ic_id)
  → TBL_BANKS (ICID = ic_id)
  → TBL_CARDHOLDERS (ICID = ic_id)
  → TBL_BUSINESS (ROLLUPID = TBL_ICS.ROLLUPID)
```

### Migration Strategy

**Option 1: Keep querying ICP Settlement tables directly**
- Settlements functionality is OUT OF SCOPE
- Payment data stays in legacy ICP
- Query via bridge: user_guid → ic_id → TBL_BANKS

**Option 2: Expose via GraphQL federation**
- GraphQL query resolves payment data from legacy system
- Transparent to REST API (queries GraphQL)

**Option 3: Separate microservice**
- Create Payment Service that owns this data
- Migrates from ICP Settlement to new Payment schema
- Out of scope for current migration

**⚠️ USER DECISION:** Settlements API is out of scope. How should payment/deposit data be accessed?

**Recommended:** Option 1 (query legacy ICP directly via bridge) for now, Option 2 (GraphQL federation) for future.

---

## GET /contractors/{contractor_id}/ic_ids

**Purpose:** Return IC_ID (ICP primary key) for a contractor

**Response:** String (integer as string)

**Source:**
```
user_guid → party_external_id (id_type='IC_ID') → external_id (ic_id)
```

**New Schema Access:**
```sql
-- Via XWALK_BRIDGE (party_external_id in PARTY schema)
SELECT external_id
FROM xwalk_bridge
WHERE party_id = :user_guid
  AND id_type = 'IC_ID'
```

**Simple mapping.** ✅

---

## GET /contractors/{contractor_id}/rollup_ids (RollupDto)

**Response Schema:**
```json
{
  "id": 789,       // TBL_ROLLUPS.ID
  "of_id": 789     // Same as id
}
```

**Source:**
```
[bridge] → TBL_ICS.ROLLUPID → TBL_ROLLUPS.ID
         → TBL_ROLLUPS.TGUID (not returned?)
```

**New Schema Access:**
```sql
-- Via PARTY_ATTRIBUTES (if stored there)
SELECT PARTY_ATTRIBUTES->'rollup'->>'rollup_id'
FROM party
WHERE id = :user_guid

-- Or query TBLICS directly via bridge
SELECT r.ID, r.TGUID, r.NAME, r.OWNER_SSN
FROM party_external_id pei
JOIN TBL_ICS ic ON ic.ID = CAST(pei.external_id AS INTEGER)
JOIN TBL_ROLLUPS r ON r.ID = ic.ROLLUPID
WHERE pei.party_id = :user_guid
  AND pei.id_type = 'IC_ID'
  AND ic.ROLLUPID IS NOT NULL
  AND ic.ROLLUPID != 0
```

**⚠️ DECISION NEEDED:** Is rollup data in PARTY_ATTRIBUTES or must query TBLICS?

---

## GET /contractors/{contractor_id}/clients (ContractorClientDto)

**Response Schema:**
```json
{
  "of_id": 123,                    // IC_ID
  "client_name": "Acme Corp",
  "client_id": 456,                // TBL_CLIENTS.ID (ICP)
  "icm_client_id": 789,            // CLIENTS.ID (ICM) - integer form
  "payroll_frequency": 2,          // Weekly=1, Biweekly=2, Monthly=3, Semimonthly=4
  "status": 1,                     // 1=Active, 2=Inactive, etc.
  "termination_date": "2024-01-01T00:00:00Z",
  "expected_termination_date": null,
  "contracted_on": "2023-01-01T00:00:00Z"
}
```

### Source System

**ICM Client Relationship:**
```
ENROLLMENT.CLIENT_PARTY_ID → PARTY (where party_type='ORGANIZATION')
  → legal_name (client_name)
```

**ICP Client Relationship:**
```
[bridge] → TBL_ICS.ICID
         → TBL_CLIENTS (where CLIENTID = ?)
         → TBL_CLIENTS.NAME (client_name)
```

**Status/Dates from ICP:**
```
TBL_ICS.ICSTATUS
TBL_ICS.CONTDATE (contracted_on)
TBL_ICS.TERMDATE (termination_date)
```

**New Schema Access:**
```sql
-- Via PARTY_RELATIONSHIP
SELECT
    pr.to_party_id AS client_party_id,
    p.legal_name AS client_name,
    pr.effective_date AS contracted_on,
    pr.end_date AS termination_date,
    pr.metadata->>'status' AS status
FROM party_relationship pr
JOIN party p ON p.id = pr.to_party_id
WHERE pr.from_party_id = :user_guid
  AND pr.relationship_type = 'WORKS_FOR_CLIENT'
  AND p.party_type = 'ORGANIZATION'
ORDER BY pr.effective_date DESC
```

**⚠️ DECISION NEEDED:**
1. Is payroll_frequency in PARTY schema? Or must query TBL_CLIENTS?
2. Does a contractor have multiple client relationships? (return array or single?)
3. icm_client_id vs client_id - need both? Why two IDs?

---

## GET /icm/user/{id} (IcmUserDto)

**Input:** id (int32) - USERS.ID (numeric ICM user ID)

**Response Schema:**
```json
{
  "user_id": 123,
  "user_name": "john.doe@example.com",
  "first_name": "John",
  "last_name": "Doe",
  "dob": "1980-01-01T00:00:00Z",
  "email": "john.doe@example.com"
}
```

### Source System

**ICM Only (no ICP enrichment):**
```
USERS.ID (numeric) → USERS.UNIQUEID (user_guid)
                   → USERS.USERNAME
                   → USERCONTACTS → CONTACTS.FIRSTNAME/LASTNAME
                   → CONTACTS.EMAILADDRESSES (XML parse)
```

**DOB from ICP:**
```
USERS.UNIQUEID → [bridge] → TBL_ICS.DATEOFBIRTH
```

**New Schema Access:**
```sql
-- Via USER_ACCOUNT + PARTY
SELECT
    ua.user_profile->>'user_numeric_id' AS user_id,
    ua.username AS user_name,
    p.PARTY_ATTRIBUTES->'person'->>'first_name',
    p.PARTY_ATTRIBUTES->'person'->>'last_name',
    p.PARTY_ATTRIBUTES->'person'->>'date_of_birth' AS dob,
    ua.email
FROM user_account ua
JOIN party p ON p.id = ua.party_id
WHERE CAST(ua.user_profile->>'user_numeric_id' AS INTEGER) = :id
```

**⚠️ DECISION NEEDED:** Why does this endpoint exist? Is it for ICM-only users (no PARTY record)? Or admin user lookup?

---

## GET /mastersub/{contractor_id} (MasterSubOutDto)

**Response Schema:**
```json
{
  "id": "uuid",                      // Contractor's contractor_guid
  "master_contractor_id": "uuid",    // Master's contractor_guid
  "of_id": "123",                    // IC_ID
  "company_name": "John's Trucking",
  "first_name": "John",
  "last_name": "Doe",
  "middle_name": "A",
  "email": "john@example.com",
  "type": "SUB",                     // MASTER, SUB, or DIRECT
  "termination_date": "2024-01-01T00:00:00Z",
  "contracted_on": "2023-01-01T00:00:00Z"
}
```

### Source System

**Contractor Classification (from extraction patterns Section 6):**
```
ICM_ONLY  -- No ICP bridge match
DIRECT    -- ICP matched, but ROLLUPID is NULL/0 or single-member rollup
MASTER    -- ICP matched, multi-member rollup, SSN matches OWNER_SSN
SUB       -- ICP matched, multi-member rollup, SSN does NOT match OWNER_SSN
```

**ICP Source:**
```
[bridge] → TBL_ICS.ROLLUPID → TBL_ROLLUPS
         → TBL_ROLLUPS.OWNER_SSN
         → Compare: LOWER(TBL_ICS.SSN) = LOWER(TBL_ROLLUPS.OWNER_SSN)
            Yes → MASTER
            No → SUB
```

**Master Contractor ID Resolution:**
```
If type = SUB:
  1. Get ROLLUPID from TBL_ICS
  2. Find MASTER contractor in same rollup:
     SELECT ic2.CONTRACTOR_GUID
     FROM TBL_ICS ic2
     JOIN TBL_ROLLUPS r ON r.ID = ic2.ROLLUPID
     WHERE ic2.ROLLUPID = :rollup_id
       AND LOWER(ic2.SSN) = LOWER(r.OWNER_SSN)
  3. Return master's contractor_guid
```

**New Schema Access:**
```sql
-- Via PARTY and PARTY_RELATIONSHIP
SELECT
    p.id,  -- contractor's user_guid
    p.legal_name AS company_name,
    p.PARTY_ATTRIBUTES->'person'->>'first_name',
    p.PARTY_ATTRIBUTES->'person'->>'last_name',
    p.PARTY_ATTRIBUTES->'person'->>'middle_name',
    pc.value AS email,
    p.party_subtype AS type,  -- ICM_ONLY, DIRECT, MASTER, SUB
    pr_master.from_party_id AS master_party_id
FROM party p
LEFT JOIN party_contact pc ON pc.party_id = p.id AND pc.contact_type = 'EMAIL'
LEFT JOIN party_relationship pr_master
    ON pr_master.to_party_id = p.id
    AND pr_master.relationship_type = 'MASTER_SUB_CONTRACTOR'
WHERE p.id = :user_guid

-- Then resolve party_id → contractor_guid via party_external_id
SELECT external_id
FROM party_external_id
WHERE party_id = :master_party_id
  AND id_type = 'CONTRACTOR_GUID'
```

**⚠️ DECISION NEEDED:**
1. Is party_subtype stored in PARTY table? Or must calculate from PARTY_ATTRIBUTES?
2. Is MASTER_SUB_CONTRACTOR relationship in PARTY_RELATIONSHIP? (per extraction guide: yes, Section 9.5)

---

## Summary of Critical Decisions

### 🔴 BLOCKING (Must Resolve Before Implementation)

1. **Identifier Strategy**
   - REST API uses `contractor_guid` as primary ID
   - PARTY schema uses `user_guid` as primary ID
   - **Decision:** Keep contractor_guid in REST API? Switch to user_guid? Support both?

2. **SSN Lookup (/contractor-guids endpoint)**
   - PARTY stores SSN last 4 only
   - Endpoint requires full SSN lookup
   - **Decision:** Query TBLICS directly? Add PII lookup table? Deprecate endpoint?

3. **Settlements/Payment Data (/deposit-options endpoint)**
   - Settlement tables NOT migrating to PARTY
   - **Decision:** Query ICP Settlement directly? GraphQL federation? Separate microservice?

4. **Field Source Authority**
   - Many fields exist in both ICM and ICP
   - **Decision:** Create field-by-field mapping document showing COALESCE priority

### 🟡 HIGH PRIORITY (Impacts Multiple Endpoints)

5. **Address Type**
   - REST API returns single address
   - PARTY schema has HOME, BUSINESS, SECONDARY, HEADQUARTERS
   - **Decision:** Which address type to return? Current behavior?

6. **Status Code Mapping**
   - ICM uses 0-3, ICP uses 1-6
   - REST API returns integer status
   - **Decision:** Document status code mapping ICM/ICP → REST API

7. **Name Fields**
   - ICM: CONTACTS.FIRSTNAME/LASTNAME
   - ICP: TBL_ICS.FNAME/LNAME
   - **Decision:** COALESCE priority confirmed as ICM first?

8. **DOT/License Fields**
   - Need to verify actual column names in TBL_ICS
   - May be in ICDOCUMENTS instead
   - **Decision:** Locate source tables for DOT/MC/License fields

### 🟢 MEDIUM PRIORITY (Affects Specific Endpoints)

9. **Client Relationships**
   - Contractor may have multiple client relationships
   - **Decision:** Return array or single client? Latest by date?

10. **Phone Numbers**
    - Multiple phone types (mobile, home, work)
    - **Decision:** Return all phones or just primary?

11. **Rollup Data**
    - Is rollup info cached in PARTY_ATTRIBUTES?
    - **Decision:** Query PARTY or TBLICS for rollup data?

12. **Master Contractor Resolution**
    - Master contractor identified by SSN match
    - **Decision:** Verify MASTER_SUB_CONTRACTOR relationship stored in PARTY_RELATIONSHIP

---

## Next Steps

### For User's Conversation with Data Team

**Bring this document** and ask for clarification on:

1. **Field-by-field verification:** Go through ContractorOutDto fields and confirm:
   - Which fields are in PARTY vs TBLICS
   - Which fields are in PARTY_ATTRIBUTES JSON
   - Actual column names for DOT/License fields

2. **GraphQL coverage:** Which fields are already exposed in OforceMacroServices GraphQL?
   - ContractorsQuery
   - ContractsQuery
   - Any existing resolvers for contractor data

3. **Write strategy confirmation:** User said "PARTY wins" for writes.
   - Does this mean TBL_ICS becomes read-only?
   - Any fields still written to both?
   - Sync strategy if dual-write needed

4. **Bridge performance:**
   - DataLoader pattern already implemented?
   - Caching strategy for cross-database joins?
   - Expected query performance for PARTY + TBLICS joins

### For Implementation

**After decisions are made:**

1. Create detailed GraphQL schema for contractor queries
2. Implement DataLoaders for efficient bridge queries
3. Build REST wrapper that queries GraphQL (or direct PARTY queries)
4. Write integration tests using UAT fixtures
5. Performance test cross-database joins

---

## Appendix: Join Path Quick Reference

### ICM → PARTY Schema

```sql
-- User GUID (PARTY.ID)
ESIGNINSTANCES.USERID = USERS.UNIQUEID = PARTY.ID

-- Names
USERS.ID(numeric) → USERCONTACTS.USERID → CONTACTS.ID
  → CONTACTS.FIRSTNAME/LASTNAME

-- Email
CONTACTS.EMAILADDRESSES (XML parse) or USERMEMBERSHIP.EMAIL

-- Phone
CONTACTS.ID → PHONES.CONTACTID → PHONES.NUMBER/TYPE

-- Address
USERS.ID(numeric) → USERADDRESSES.USERID → ADDRESSES.ID
  → ADDRESSES.LINE1/LINE2/CITY/STATE/POSTALCODE
```

### PARTY → TBLICS Bridge

```sql
-- From PARTY.ID (user_guid) to ICP data
SELECT *
FROM party p
JOIN party_external_id pei
    ON pei.party_id = p.id AND pei.id_type = 'IC_ID'
JOIN TBL_ICS ic
    ON ic.ID = CAST(pei.external_id AS INTEGER)
LEFT JOIN TBL_ROLLUPS r
    ON r.ID = ic.ROLLUPID
WHERE p.id = :user_guid
  AND ic.ID IS NOT NULL
  AND ic.ID != 0
```

### CONTRACTOR_GUID → PARTY.ID

```sql
-- Reverse lookup (for master contractor FK resolution)
SELECT p.id  -- user_guid
FROM party_external_id pei
JOIN party p ON p.id = pei.party_id
WHERE pei.id_type = 'CONTRACTOR_GUID'
  AND pei.external_id = :contractor_guid
```

### Client Relationship

```sql
-- Contractor → Client
SELECT
    pr.to_party_id AS client_party_id,
    p.legal_name AS client_name
FROM party_relationship pr
JOIN party p ON p.id = pr.to_party_id
WHERE pr.from_party_id = :user_guid
  AND pr.relationship_type = 'WORKS_FOR_CLIENT'
  AND p.party_type = 'ORGANIZATION'
```

### Master → Sub Relationship

```sql
-- Find subs for a master
SELECT
    pr.to_party_id AS sub_party_id,
    p.legal_name AS sub_name
FROM party_relationship pr
JOIN party p ON p.id = pr.to_party_id
WHERE pr.from_party_id = :master_user_guid
  AND pr.relationship_type = 'MASTER_SUB_CONTRACTOR'

-- Find master for a sub (reverse)
SELECT
    pr.from_party_id AS master_party_id,
    p.legal_name AS master_name
FROM party_relationship pr
JOIN party p ON p.id = pr.from_party_id
WHERE pr.to_party_id = :sub_user_guid
  AND pr.relationship_type = 'MASTER_SUB_CONTRACTOR'
```

---

**Document Version:** 1.0
**Last Updated:** 2026-03-06
**Status:** DRAFT - Awaiting data team input
