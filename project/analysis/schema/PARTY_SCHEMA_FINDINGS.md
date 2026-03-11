# PARTY Schema Findings from OforceMacroServices

**Date:** 2026-03-06
**Source:** Actual OMS codebase + Data team feedback

---

## Key Findings

### 1. Schema Structure (Confirmed from Entity Files)

**Core Tables:**
- ✅ `party` - Main entity with `party_attributes` JSONB
- ✅ `party_address` - Dedicated table (NOT in party_attributes)
- ✅ `party_contact` - Dedicated table (NOT in party_attributes)
- ✅ `party_relationship` - **AUTHORITATIVE** for all relationships
- ✅ `contract` - Contract records
- ✅ `xwalk_bridge` - Legacy ID mappings

### 2. Status Field (Confirmed)

**Location:** `party.status` column (dedicated column, NOT in JSONB)
**Type:** String enum
**Values:** ACTIVE, INACTIVE, PENDING, UNKNOWN

```csharp
// From Party.cs
[Column("status")]
[MaxLength(20)]
public string Status { get; set; } = "ACTIVE";
```

### 3. Rollup Data (CRITICAL - From Data Team)

> "The rollup as a first-class data concept is gone. Rollup as a historical reference field inside a JSON blob still exists."

**OLD:** TBL_ROLLUPS table with ROLLUPID, OWNER_SSN, etc.
**NEW:** No rollup table. Master/sub relationships use `party_relationship`

**How Master/Sub Works Now:**
```sql
-- Find master for a sub
SELECT pr.from_party_id AS master_party_id
FROM party_relationship pr
WHERE pr.to_party_id = :sub_party_id
  AND pr.relationship_type = 'MASTER_SUB_CONTRACTOR'
  AND pr.status = 'ACTIVE'
```

**Historical Rollup Reference (in party_attributes JSONB):**
- `legacy_ids` - Contains old ROLLUP_ID for reference
- `master_info` - Historical master contractor info
- `sub_info` - Historical sub contractor info

### 4. Location Data (From Data Team)

**NOT in contract_details JSONB.**

**Location Sources:**
1. **Primary:** `party_relationship` with `relationship_type = 'LOCATION_OF_CLIENT'`
2. **Secondary:** `enrollment.client_location_id` (for enrollment-specific location)

```sql
-- Get contractor's work locations
SELECT
    p_loc.id AS location_party_id,
    p_loc.legal_name AS location_name
FROM party_relationship pr
JOIN party p_loc ON p_loc.id = pr.to_party_id
WHERE pr.from_party_id = :contractor_party_id
  AND pr.relationship_type = 'LOCATION_OF_CLIENT'
  AND pr.status = 'ACTIVE'
```

### 5. party_attributes JSONB Structure (Inferred)

**From Party.cs comment:**
> "Contains party_subtype, source, and type-specific blocks (person, organization, identity, work, location, industry, etc.)"

**From Data Team:**
- `legacy_ids` - Historical reference IDs (rollup_id, etc.)
- `master_info` - Historical master contractor data
- `sub_info` - Historical sub contractor data

**From extraction_patterns_guide:**
- `person` block - first_name, last_name, middle_name, date_of_birth
- `identity` block - ssn (last 4), tax_id, drivers_license_*, etc.
- `work` block - dot_number, motor_carrier_number
- `organization` block - company_name (for businesses)
- `media` block - profile_photo_uri

**Inferred Structure:**
```json
{
  "party_subtype": "DIRECT|MASTER|SUB|ICM_ONLY",
  "source": "ICM|ICP|MANUAL",
  "person": {
    "first_name": "John",
    "last_name": "Doe",
    "middle_name": "A",
    "date_of_birth": "1980-01-01"
  },
  "identity": {
    "ssn": "1234",
    "tax_id": "5678",
    "drivers_license_number": "D1234567",
    "drivers_license_state": "CA",
    "drivers_license_expiration_date": "2025-12-31"
  },
  "work": {
    "dot_number": "12345",
    "motor_carrier_number": "MC-67890"
  },
  "organization": {
    "company_name": "Acme Trucking LLC"
  },
  "media": {
    "profile_photo_uri": "https://s3.amazonaws.com/..."
  },
  "legacy_ids": {
    "rollup_id": 789,
    "ic_type_id": 1,
    "based_state": "CA"
  },
  "master_info": {
    "rollup_name": "Acme Master Rollup",
    "owner_ssn_last4": "1234"
  },
  "sub_info": {
    "master_party_id": "uuid-of-master"
  }
}
```

**⚠️ TODO:** Need to find actual typed interfaces in OMS code to confirm exact structure.

### 6. PartyRelationship (Confirmed)

**From PartyRelationship.cs:**

```csharp
[Table("party_relationship")]
public class PartyRelationship : BaseDataEntity
{
    public Guid FromPartyId { get; set; }
    public Guid ToPartyId { get; set; }
    public string RelationshipType { get; set; }  // MASTER_SUB_CONTRACTOR, WORKS_AT_LOCATION, etc.
    public string Status { get; set; } = "ACTIVE";
    public DateOnly? EffectiveDate { get; set; }
    public DateOnly? EndDate { get; set; }
    public JsonDocument? RelationshipDetails { get; set; }
}
```

**Relationship Types (from comment):**
- `WORKS_AT_LOCATION` - Contractor works at a location
- `CONTRACTED_BY_CLIENT` - Contractor contracted by client
- `LOCATION_OF_CLIENT` - Location belongs to client
- `MASTER_SUB_CONTRACTOR` - Master → Sub relationship

### 7. NO SSN Joins (From User)

> "We cannot lean on SSN anymore and hopefully we don't need it to write queries anymore. We never should've joined on ssn."

**Implication:** The old way of matching master contractors (TBL_ROLLUPS.OWNER_SSN = TBL_ICS.SSN) is GONE.

**New Way:** Use `party_relationship` with `relationship_type = 'MASTER_SUB_CONTRACTOR'`

---

## Updated Query Patterns

### Get Contractor with All Data

```sql
SELECT
    -- Party core fields
    p.id AS party_id,
    p.party_type,
    p.legal_name,
    p.status,  -- ✅ Dedicated column, not JSONB
    p.external_id,
    p.party_attributes,  -- JSONB document

    -- Address
    pa.line1, pa.line2, pa.city, pa.state_province, pa.postal_code, pa.country,

    -- Contacts
    pc_email.value AS email,
    pc_mobile.value AS mobile_phone,

    -- Contract
    c.contract_date, c.termination_date, c.expected_termination_date,
    c.status AS contract_status, c.type AS contract_type,

    -- Legacy IDs
    xwalk_guid.external_id AS contractor_guid,
    xwalk_ic.external_id AS ic_id,

    -- User account
    ua.id AS account_id

FROM party p
LEFT JOIN party_address pa
    ON pa.party_id = p.id AND pa.is_primary = true AND pa.status = 'ACTIVE'
LEFT JOIN party_contact pc_email
    ON pc_email.party_id = p.id AND pc_email.contact_type = 'EMAIL' AND pc_email.is_primary = true
LEFT JOIN party_contact pc_mobile
    ON pc_mobile.party_id = p.id AND pc_mobile.contact_type = 'PHONE_MOBILE'
LEFT JOIN contract c
    ON c.contractor_party_id = p.id
LEFT JOIN xwalk_bridge xwalk_guid
    ON xwalk_guid.party_id = p.id AND xwalk_guid.id_type = 'CONTRACTOR_GUID'
LEFT JOIN xwalk_bridge xwalk_ic
    ON xwalk_ic.party_id = p.id AND xwalk_ic.id_type = 'IC_ID'
LEFT JOIN user_account ua
    ON ua.party_id = p.id

WHERE p.id = :party_id
```

### Get Master/Sub Relationships (NO SSN!)

```sql
-- Find all subs for a master
SELECT
    p_sub.id AS sub_party_id,
    p_sub.legal_name AS sub_name,
    xwalk_sub.external_id AS sub_contractor_guid,
    pr.effective_date,
    pr.end_date,
    pr.status
FROM party p_master
JOIN party_relationship pr
    ON pr.from_party_id = p_master.id
    AND pr.relationship_type = 'MASTER_SUB_CONTRACTOR'
    AND pr.status = 'ACTIVE'
JOIN party p_sub
    ON p_sub.id = pr.to_party_id
LEFT JOIN xwalk_bridge xwalk_sub
    ON xwalk_sub.party_id = p_sub.id
    AND xwalk_sub.id_type = 'CONTRACTOR_GUID'
WHERE p_master.id = :master_party_id
```

### Get Contractor Locations (NOT in contract_details!)

```sql
-- Get all locations where contractor works
SELECT
    p_loc.id AS location_party_id,
    p_loc.legal_name AS location_name,
    pa_loc.line1 AS location_address,
    pa_loc.city AS location_city,
    pa_loc.state_province AS location_state
FROM party p_contractor
JOIN party_relationship pr
    ON pr.from_party_id = p_contractor.id
    AND pr.relationship_type = 'LOCATION_OF_CLIENT'
    AND pr.status = 'ACTIVE'
JOIN party p_loc
    ON p_loc.id = pr.to_party_id
LEFT JOIN party_address pa_loc
    ON pa_loc.party_id = p_loc.id
    AND pa_loc.is_primary = true
WHERE p_contractor.id = :contractor_party_id
```

### Get Rollup Data (Historical Reference Only)

**OLD (doesn't exist anymore):**
```sql
-- ❌ This table is gone
SELECT * FROM TBL_ROLLUPS WHERE ROLLUPID = :rollup_id
```

**NEW (from party_attributes JSONB):**
```sql
-- ✅ Historical reference only
SELECT
    party_attributes->'legacy_ids'->>'rollup_id' AS rollup_id,
    party_attributes->'master_info'->>'rollup_name' AS rollup_name
FROM party
WHERE id = :party_id
```

**For current master/sub structure, use party_relationship!**

---

## Key Decisions Made

| Question | Answer | Source |
|----------|--------|--------|
| Status location | `party.status` column | Party.cs entity |
| Rollup structure | ❌ Gone as table. ✅ `party_relationship` is authoritative | Data team |
| SSN joins | ❌ No SSN joins. ✅ Use `party_relationship` | User |
| Location data | ✅ `party_relationship` + `enrollment.client_location_id` | Data team |
| party_attributes defined in code | ✅ Should be typed interfaces (need to find) | Data team |

---

## Next Steps

1. ✅ **Confirmed:** Use `party.status` for contractor status (dedicated column)
2. ✅ **Confirmed:** Use `party_relationship` for master/sub (NO SSN joins)
3. ✅ **Confirmed:** Use `party_relationship` for locations (NOT contract_details)
4. ⚠️ **TODO:** Find typed interfaces for party_attributes JSON structure
5. ⚠️ **TODO:** Verify exact JSON paths with data team
6. ⚠️ **TODO:** Update CONTRACTORS_API_PARTY_FIELD_MAP.md with confirmed structure

---

## Questions for Data Team

1. **party_attributes typed interfaces:** Where are the C# classes that define the JSON structure?
   - Is there a `PartyAttributes.cs` model?
   - Or do we query JSONB paths directly?

2. **Exact JSON paths:** Can you confirm the structure?
   - `party_attributes->'person'->>'first_name'` ✅
   - `party_attributes->'identity'->>'ssn'` ✅
   - `party_attributes->'legacy_ids'->>'rollup_id'` ✅ (per data team)
   - `party_attributes->'master_info'->>'...'` ⚠️ (need fields)
   - `party_attributes->'sub_info'->>'...'` ⚠️ (need fields)

3. **PII (SSN):** Is it still last 4 digits only in party_attributes?
   - Extraction guide says "SSN/EIN stored as last-4 only"
   - Or is full SSN available (encrypted)?

4. **Contract details JSONB:** What goes in `contract.contract_details`?
   - User said locations NOT there
   - What IS in contract_details? (insured_id? payroll_frequency?)

---

**Document Version:** 1.0
**Last Updated:** 2026-03-06
**Status:** DRAFT - Based on OMS code exploration + data team feedback
