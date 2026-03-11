# API Migration Feasibility Summary

**Generated:** 2026-03-05
**Status:** Tier 1 Analysis Complete

---

## Executive Summary

Feasibility analysis completed for **top 3 Contractors API endpoints** (13% of migrating traffic, 4.9M requests/month).

### Overall Assessment

| Endpoint | Requests/Month | Complexity | Effort | Status | Priority |
|----------|----------------|------------|--------|--------|----------|
| `/contractors` | 2.8M | MEDIUM | 13.5-23.5 days | CONDITIONAL GO | MEDIUM-HIGH |
| `/contractors/{contractor_id}` | 1.3M | HIGH | 12-14 days | BLOCKER | HIGH |
| `/contractors/{contractor_id}/phones` | 824K | MEDIUM | 4-5 days | PROCEED | HIGH |

**Total Effort Estimate:** 30-42.5 developer days (6-8.5 weeks with 1 FTE)

**Critical Blockers Identified:**
1. 🔴 **ICM Data Migration** - DOT, FMCSA, driver's license data not yet in Party JSONB
2. 🟡 **PII Decryption Service** - SSN/TIN access pattern unclear
3. 🟡 **Authorization Mapping** - OAuth Client ID → OMS scoping needs definition
4. 🟡 **Phone Extension Handling** - Architecture decision required

---

## Detailed Findings

### 1. GET `/contractors` - List Contractors (2.8M requests)

**Complexity: MEDIUM (6/10)**

#### Current Implementation
- Aggregates 35+ fields from 5 data sources:
  - Settlement DB (tbl_ICS)
  - ICM Database
  - AWS DynamoDB (PII)
  - Authorization layer
  - Enrollment system
- Supports complex filtering: icmClientId, external_id, of_id, date ranges
- Pagination: count/offset model

#### Target Architecture
- **Primary Entity:** Party (unified identity)
- **Related Entities:** Contract, PartyAddress, PartyContact
- **Existing GraphQL:** `GetContracts()` query exists but needs extension
- **Database View:** vw_Contract needs contractor detail fields

#### Data Migration Requirements
```sql
-- Core contractor data
tbl_ICS → party (party_type=PERSON, party_attributes)

-- Professional credentials (BLOCKER: Not yet migrated)
Dynamic3/Dynamic6 → party_attributes.work.dot_number
Dynamic3/Dynamic6 → party_attributes.work.fmcsa_number

-- PII (Needs architecture decision)
DynamoDB contractor_guids → party_attributes.identity.government_id

-- Authorization
OAuth clientId → Contracts.client_party_id filtering
```

#### GraphQL Design
```graphql
query GetContractors(
  $clientId: UUID,
  $externalId: String,
  $ofId: String,
  $createdAfter: DateTime,
  $createdBefore: DateTime,
  $updatedAfter: DateTime,
  $first: Int,
  $after: String
) {
  contracts(
    where: {
      clientPartyId: { eq: $clientId }
      contractor: {
        externalId: { eq: $externalId }
        # Additional filters...
      }
    }
    first: $first
    after: $after
  ) {
    nodes {
      contractor {
        id
        legalName
        partyAttributes # JSONB extraction
        addresses { ... }
        contacts { ... }
      }
      contractDetails # JSONB for contract_role
      effectiveDate
      status
    }
    pageInfo { ... }
  }
}
```

#### Effort Estimate
- **GraphQL Extension:** 16 hours (2 days)
- **REST Proxy Controller:** 24 hours (3 days)
- **Data Validation:** 16 hours (2 days)
- **Testing & Load Testing:** 24 hours (3 days)
- **Feature Flag & Rollout:** 20 hours (2.5 days)
- **Total:** 100 hours (13.5 days) to 188 hours (23.5 days)

#### Risks
- 🔴 **HIGH:** Data completeness gaps in Party tables (ICM migration)
- 🟡 **MEDIUM:** Performance regression (2.8M requests)
- 🟡 **MEDIUM:** Authorization mapping complexity
- 🟢 **LOW:** Pagination model change (cursor vs offset)

#### Recommendation
**CONDITIONAL GO** - Proceed only if:
1. ✅ ICM data migration is complete
2. ✅ PII decryption service available
3. ✅ Authorization scoping defined
4. ✅ Load testing passes (target: <200ms p95)

---

### 2. GET `/contractors/{contractor_id}` - Get Single Contractor (1.3M requests)

**Complexity: HIGH (7-9/10)**

#### Current Implementation
- Returns single contractor with 35 fields
- Aggregates from 4 sources:
  - Settlement DB (tbl_ICS)
  - ICM Database (DOT, FMCSA, license)
  - AWS DynamoDB (SSN, profile photo)
  - Rollups (master/sub relationships)
- Optional `enrollment_id` query param for contract role filtering

#### Critical Blocker
🔴 **ICM Dynamic3/Dynamic6 data NOT yet in Party JSONB schema**

This is the hardest blocker. Without this data migrated, we cannot return:
- DOT number
- FMCSA number
- Driver's license info
- MC numbers
- Professional credentials

**Impact:** Blocks `/contractors/{id}`, `/contractors`, and likely other contractor endpoints.

#### Target Architecture
- **Primary Entity:** Party with JSONB attributes
- **JSONB Blocks Required:**
  - `party_attributes.person.*` (name, DOB, gender)
  - `party_attributes.identity.*` (SSN, photo)
  - `party_attributes.work.*` (DOT, FMCSA, license) ← **MISSING**
  - `party_attributes.source.*` (of_id, external_ids)

#### GraphQL Design
```graphql
query GetContractor($contractorId: UUID!, $enrollmentId: UUID) {
  party(id: $contractorId) {
    id
    legalName
    externalId
    status
    partyAttributes # Extract JSONB blocks
    addresses(where: { isPrimary: { eq: true }, status: { eq: "ACTIVE" } }) {
      line1, line2, city, stateProvince, postalCode, country
    }
    contacts(where: { contactType: { in: ["PHONE_MOBILE", "EMAIL"] }, status: { eq: "ACTIVE" } }) {
      contactType, value, isPrimary
    }
    # Master/Sub via relationships
    relationships(where: { relationshipType: { eq: "MASTER_SUB_CONTRACTOR" } }) {
      toParty { id, legalName }
    }
    # Contract role if enrollment_id provided
    contracts(where: { enrollmentId: { eq: $enrollmentId } }) {
      contractDetails # Extract contract_role from JSONB
    }
  }
}
```

#### Migration Scripts
```sql
-- Contractor to Party with JSONB
INSERT INTO party (party_type, legal_name, external_id, party_attributes)
SELECT
  'PERSON',
  CONCAT(firstname, ' ', lastname),
  contractor_guid::text,
  jsonb_build_object(
    'person', jsonb_build_object(
      'first_name', firstname,
      'last_name', lastname,
      'date_of_birth', dob,
      'gender', gender
    ),
    'work', jsonb_build_object(
      'dot_number', dynamic3, -- FROM ICM (BLOCKER)
      'fmcsa_number', dynamic6 -- FROM ICM (BLOCKER)
    ),
    'source', jsonb_build_object(
      'of_ids', string_to_array(ofid, ',')::jsonb
    )
  )
FROM tbl_ICS;

-- Master/Sub relationships
INSERT INTO party_relationship (from_party_id, to_party_id, relationship_type, status)
SELECT
  sub_party.id,
  master_party.id,
  'MASTER_SUB_CONTRACTOR',
  'ACTIVE'
FROM rollups r
JOIN party sub_party ON sub_party.external_id = r.sub_contractor_guid::text
JOIN party master_party ON master_party.external_id = r.master_contractor_guid::text;
```

#### Effort Estimate
- **ICM Data Migration (BLOCKER):** ??? hours (separate project)
- **GraphQL Query Development:** 24 hours (3 days)
- **REST Proxy Controller:** 24 hours (3 days)
- **JSONB Extraction Logic:** 16 hours (2 days)
- **Testing:** 16 hours (2 days)
- **Load Testing:** 16 hours (2 days)
- **Rollout:** 16 hours (2 days)
- **Total (without ICM migration):** 112 hours (14 days)

#### Risks
- 🔴 **HIGH:** ICM migration is a hard blocker
- 🔴 **HIGH:** Multiple OF IDs per contractor (deduplication logic)
- 🟡 **MEDIUM:** JSONB query performance at 1.3M requests/month
- 🟡 **MEDIUM:** enrollment_id filtering logic complexity
- 🟢 **LOW:** Photo URI handling (DynamoDB → S3 → Party)

#### Recommendation
**GO (with conditions)**

Phase 1: **Complete ICM migration** (separate workstream - BLOCKER)
Phase 2: **Build GraphQL/REST proxy** (3-4 weeks, 1 FTE)
Phase 3: **Gradual rollout** with feature flags (10% → 50% → 100%)
Phase 4: **Optimize & deprecate** legacy after validation

❌ **Do NOT proceed if ICM migration cannot be prioritized.**

---

### 3. GET `/contractors/{contractor_id}/phones` - Get Contractor Phones (824K requests)

**Complexity: MEDIUM (5/10)**

#### Current Implementation
- Returns array of phone objects: `[{ type, number, extension }]`
- Queries ICM database across 5 tables
- Handles multiple internal IC IDs per contractor
- Supports 4 phone types: Business (0), Mobile (1), Home (2), Fax (3)

#### Target Architecture
- **Primary Entity:** PartyContact
- **Table:** `party_contact` with:
  - `contact_type`: PHONE_MOBILE, PHONE_HOME, PHONE_SUPPORT
  - `value`: Phone number string
  - `status`: ACTIVE/INACTIVE
  - `is_primary`: Boolean flag

#### Critical Decision Required
**How to store phone extensions?**

Three options:
1. **Concatenate into value:** `"555-123-4567 ext 123"`
2. **JSON in value:** `{"number":"555-123-4567","ext":"123"}`
3. **New JSONB field:** Add `contact_details` JSONB column

**Recommendation:** Option 1 (concatenate) for simplicity, or Option 3 if extensibility needed.

#### GraphQL Design
```graphql
query GetPartyPhones($partyId: UUID!) {
  party(id: $partyId) {
    contacts(
      where: {
        contactType: { startsWith: "PHONE_" },
        status: { eq: "ACTIVE" }
      }
    ) {
      contactType
      value
      isPrimary
    }
  }
}
```

#### Response Transformation
```csharp
// REST Proxy Controller
public async Task<IActionResult> GetPhones(Guid contractorId)
{
    var graphqlResponse = await _graphqlClient.Query(
        "GetPartyPhones",
        new { partyId = contractorId }
    );

    var phones = graphqlResponse.Party.Contacts
        .Select(c => new {
            type = MapContactTypeToLegacy(c.ContactType), // PHONE_MOBILE → "Mobile"
            number = ParseNumber(c.Value), // Extract number from "555-123 ext 123"
            extension = ParseExtension(c.Value) // Extract extension
        });

    return Ok(phones);
}
```

#### Migration Script
```sql
-- Migrate phones from ICM to PartyContact
INSERT INTO party_contact (party_id, contact_type, value, status, is_primary)
SELECT
  p.id AS party_id,
  CASE ic_phones.phone_type
    WHEN 0 THEN 'PHONE_SUPPORT' -- Business
    WHEN 1 THEN 'PHONE_MOBILE'
    WHEN 2 THEN 'PHONE_HOME'
    WHEN 3 THEN 'PHONE_SUPPORT' -- Fax (map to support)
  END AS contact_type,
  CASE
    WHEN ic_phones.extension IS NOT NULL
    THEN ic_phones.phone_number || ' ext ' || ic_phones.extension
    ELSE ic_phones.phone_number
  END AS value,
  'ACTIVE' AS status,
  (ROW_NUMBER() OVER (PARTITION BY ic.contractor_guid, ic_phones.phone_type ORDER BY ic_phones.phone_id) = 1) AS is_primary
FROM ic_phones
JOIN ic ON ic.ic_id = ic_phones.ic_id
JOIN party p ON p.external_id = ic.contractor_guid::text
WHERE ic_phones.is_deleted = 0;
```

#### Effort Estimate
- **GraphQL Query Setup:** 8 hours (1 day)
- **REST Proxy Controller:** 8 hours (1 day)
- **Response Transformation Logic:** 4 hours (0.5 day)
- **Migration Script:** 8 hours (1 day)
- **Data Reconciliation:** 4 hours (0.5 day)
- **Testing:** 4 hours (0.5 day)
- **Load Testing:** 4 hours (0.5 day)
- **Total:** 40 hours (5 days)

**Team:** 1 backend developer (3 days) + 1 data engineer (2 days)

#### Risks
- 🔴 **HIGH:** 824K request volume (needs caching at PartyContact level)
- 🟡 **MEDIUM:** Extension storage decision blocks development
- 🟡 **MEDIUM:** Multiple IC IDs need deduplication in migration
- 🟢 **LOW:** Fax phone type mapping (Business vs Support?)

#### Recommendation
**PROCEED - HIGH PRIORITY**

This is a **good candidate for early migration** because:
1. ✅ Straightforward mapping (phones → PartyContact)
2. ✅ No complex dependencies (no ICM blocker)
3. ✅ High traffic (824K requests - high impact)
4. ✅ Establishes patterns for other simple endpoints

**Blockers:**
1. **MUST DECIDE:** Extension storage strategy (blocking development)
2. **MUST VERIFY:** Phone type enum mappings exist in schema
3. **MUST CONFIRM:** contractor_guid → Party.id mapping complete

**Rollout Strategy:**
- Phase 1: Feature flag at 10% traffic (validate correctness)
- Phase 2: Ramp to 50% (validate performance)
- Phase 3: Ramp to 100% (full cutover)
- Phase 4: Deprecate legacy endpoint after 30 days

---

## Critical Path Analysis

### Blocker Resolution Order
1. 🔴 **ICM Data Migration** (blocks `/contractors`, `/contractors/{id}`)
   - Estimated: 2-4 weeks (separate project)
   - Owner: Data Engineering team
   - Blocks: 4.1M requests (90% of migrating traffic)

2. 🟡 **Extension Storage Decision** (blocks `/contractors/{id}/phones`)
   - Estimated: 1 day (architecture decision)
   - Owner: Tech lead + architect
   - Blocks: 824K requests (18% of migrating traffic)

3. 🟡 **Authorization Mapping** (blocks `/contractors`)
   - Estimated: 3-5 days (design + implementation)
   - Owner: Backend team + security
   - Blocks: 2.8M requests (61% of migrating traffic)

### Recommended Sequence
```
Week 1-2:  ICM Migration (data engineering) || Extension decision + `/phones` development
Week 3-4:  `/phones` rollout + monitoring || Authorization mapping
Week 5-6:  `/contractors` development (list endpoint)
Week 7-8:  `/contractors` rollout + monitoring
Week 9-10: `/contractors/{id}` development (single endpoint)
Week 11-12: `/contractors/{id}` rollout + full validation
```

---

## Success Metrics

### Performance Targets
- **Latency:** p95 < 200ms (current baseline: ~150ms)
- **Throughput:** Support 2.8M requests/month per endpoint
- **Availability:** 99.9% uptime (3 nines)

### Data Quality Targets
- **Completeness:** 100% of active contractors in Party table
- **Accuracy:** <0.1% data discrepancies vs legacy
- **Consistency:** Real-time sync between old and new schemas during transition

### Business Metrics
- **Zero service disruptions** during cutover
- **No client complaints** about data accuracy
- **Performance improvement** or parity with legacy

---

## Next Steps

1. **Prioritize ICM Migration** (CRITICAL PATH)
   - Assign data engineering resources
   - Define migration timeline (target: 2-4 weeks)
   - Validate Dynamic3/Dynamic6 → Party JSONB mapping

2. **Architecture Decisions**
   - ✅ Phone extension storage strategy (1 day)
   - ✅ Authorization OAuth → OMS scoping (3-5 days)
   - ✅ PII decryption service pattern (2-3 days)

3. **Pilot Migration: `/contractors/{id}/phones`**
   - Lowest complexity, high impact
   - Establishes REST proxy patterns
   - Validates GraphQL performance at scale
   - Target: Complete in 2 weeks

4. **Update Migration Strategy Document**
   - Incorporate findings from feasibility analysis
   - Add detailed technical design section
   - Update timeline and resource estimates

5. **Stakeholder Review**
   - Present findings to tech leads
   - Get buy-in on blocker resolution
   - Confirm resource allocation

---

## Detailed Documents

Full feasibility analyses available at:
- `/contractors` - `/project/feasibility_analysis/contractors_endpoint.md`
- `/contractors/{id}` - `/project/feasibility_analysis/contractors_by_id_endpoint.md`
- `/contractors/{id}/phones` - `/project/feasibility_analysis/contractor_phones_endpoint.md`
