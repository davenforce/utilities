# API Migration Approach

**Last Updated:** 2026-03-06
**Decision:** PARTY Schema Only - No Legacy Queries

---

## Critical Constraint

### ⚠️ NO LEGACY TABLE QUERIES IN REST API

The migrated REST API endpoints will **ONLY** query the new PARTY schema in OforceMacroServices PostgreSQL database.

**We will NOT query:**
- ❌ TBL_ICS (Settlement database / SQL Server / Snowflake)
- ❌ TBL_ROLLUPS, TBL_CLIENTS, TBL_BANKS (ICP tables)
- ❌ ICM tables (USERS, CONTACTS, PHONES, ADDRESSES, etc.)
- ❌ DynamoDB (ContractorGuids table)
- ❌ Any other legacy data sources

**We WILL query:**
- ✅ `party` table (and `party_attributes` JSONB)
- ✅ `party_address` table
- ✅ `party_contact` table
- ✅ `contract` table
- ✅ `party_relationship` table
- ✅ `xwalk_bridge` table (for legacy ID lookups)
- ✅ `user_account` table

---

## Why This Approach?

### Goal: Clean Break from Legacy Systems

1. **Unified Data Model**: All contractor data in one place (PARTY schema)
2. **Simplified Architecture**: No cross-database joins, no bridge patterns in production
3. **Performance**: Single-database queries are faster and easier to optimize
4. **Maintainability**: One source of truth, no data synchronization issues
5. **Migration Clarity**: Forces complete data migration before REST API goes live

### What This Means

**Data Migration is a Hard Prerequisite:**
- ALL contractor data must be migrated to PARTY schema BEFORE REST API implementation
- No "partial migration" or "gradual rollout" with fallback to legacy databases
- Data migration must be 100% complete and validated

**No Bridge Pattern at Query Time:**
- The extraction_patterns_guide describes how data was **migrated** (ETL process)
- The "bridge pattern" (ESIGNINSTANCES → TBL_ESIGNENROLLMENT → TBL_ICS) was used during ETL
- But the REST API does NOT use this bridge pattern - it queries the result (PARTY schema)

---

## Two-Phase Approach

### Phase 1: Data Migration (ETL)

**Owner:** Data Engineering team
**Goal:** Migrate all contractor data from legacy systems to PARTY schema

**Process:**
```
Legacy Systems                    PARTY Schema (PostgreSQL)
├── TBL_ICS (Settlement)    →    party, party_address, party_contact, contract
├── ICM (USERS, CONTACTS)   →    party_attributes, user_account
├── DynamoDB (SSN, photos)  →    party_attributes (encrypted)
└── TBL_ROLLUPS (master/sub) →   party_relationship
```

**Bridge Pattern Used During ETL:**
```sql
-- This is HOW data was migrated (ETL), NOT how REST API queries
SELECT
    u.UNIQUEID AS party_id,
    ic.CONTRACTOR_GUID,
    ic.FNAME,
    ic.LNAME,
    ic.SSN,
    ...
FROM ESIGNINSTANCES esi
JOIN TBL_ESIGNENROLLMENT tee ON tee.EXTERNALENROLLMENTID = esi.ID
JOIN TBL_ICS ic ON ic.ID = tee.ICID
JOIN USERS u ON u.UNIQUEID = esi.USERID
WHERE tee.ICID IS NOT NULL
  AND tee.ICID != 0
```

**Output:** PARTY schema fully populated with all contractor data.

**Quality Checks:**
- Row counts match (contractors in TBL_ICS = rows in party table)
- All required fields populated (no missing SSN, DOB, address, etc.)
- Relationships established (master/sub, client associations)
- Legacy IDs mapped (xwalk_bridge populated)

### Phase 2: REST API Implementation

**Owner:** Backend team (this project)
**Goal:** Implement REST API endpoints that query PARTY schema only

**Process:**
```
REST API Request
    ↓
GraphQL Query (OforceMacroServices)
    ↓
PARTY Schema Queries (PostgreSQL only)
    ↓
Response Transformation
    ↓
REST API Response (ContractorOutDto)
```

**Query Example:**
```sql
-- This is what REST API actually queries (PARTY schema only)
SELECT
    p.id,
    p.legal_name,
    p.party_attributes->'person'->>'first_name' AS first_name,
    p.party_attributes->'person'->>'last_name' AS last_name,
    pa.line1 AS address1,
    pc.value AS email,
    c.contract_date AS contracted_on,
    xwalk_guid.external_id AS contractor_guid,
    xwalk_ic.external_id AS ic_id
FROM party p
LEFT JOIN party_address pa ON pa.party_id = p.id AND pa.is_primary = true
LEFT JOIN party_contact pc ON pc.party_id = p.id AND pc.contact_type = 'EMAIL'
LEFT JOIN contract c ON c.contractor_party_id = p.id
LEFT JOIN xwalk_bridge xwalk_guid
    ON xwalk_guid.party_id = p.id AND xwalk_guid.id_type = 'CONTRACTOR_GUID'
LEFT JOIN xwalk_bridge xwalk_ic
    ON xwalk_ic.party_id = p.id AND xwalk_ic.id_type = 'IC_ID'
WHERE c.client_party_id = :client_party_id
ORDER BY p.legal_name
LIMIT :count OFFSET :offset
```

**No legacy database connections needed.**

---

## Data Flow Diagram

### Current State (Legacy)
```
Client Request
    ↓
api.contractors (.NET Core 2.1)
    ├→ Settlement DB (TBL_ICS) - SQL Server
    ├→ ICM DB (USERS, CONTACTS) - SQL Server
    ├→ DynamoDB (ContractorGuids) - AWS
    └→ Authorization Service
    ↓
Response (ContractorOutDto)
```

### Target State (Migrated)
```
Client Request
    ↓
api_factory REST Endpoint
    ↓
OforceMacroServices GraphQL
    ↓
PARTY Schema (PostgreSQL)
    ├→ party, party_attributes
    ├→ party_address
    ├→ party_contact
    ├→ contract
    ├→ party_relationship
    └→ xwalk_bridge
    ↓
Response (ContractorOutDto - same shape)
```

**No connections to legacy databases.**

---

## Implications

### What This Approach Requires

1. **Complete Data Migration**
   - All contractors migrated
   - All addresses migrated
   - All contacts migrated
   - All contracts migrated
   - All relationships migrated
   - All PII migrated (encrypted)
   - All legacy IDs mapped (xwalk_bridge)

2. **Data Completeness Validation**
   - Compare row counts: `TBL_ICS` vs `party` table
   - Verify all required fields populated
   - Test queries return expected results
   - Compare API responses: legacy vs new (field-by-field)

3. **No Fallback Mechanism**
   - REST API cannot fall back to legacy databases if data is missing
   - Must fix data migration issues BEFORE deploying REST API
   - "All or nothing" approach

### What This Approach Enables

1. **Clean Architecture**
   - Single database (PostgreSQL)
   - No cross-database joins
   - No connection pooling issues
   - Simpler deployment

2. **Better Performance**
   - All data in one place
   - Can use database indexes effectively
   - No network latency between databases
   - Can cache aggressively

3. **Easier Maintenance**
   - One schema to understand
   - No data synchronization bugs
   - Simpler testing (single database fixture)
   - Clear ownership (PARTY schema is source of truth)

4. **Future-Proof**
   - Can decommission legacy databases once all APIs migrated
   - GraphQL schema can evolve without legacy constraints
   - New features only touch PARTY schema

---

## Risks and Mitigations

### Risk 1: Data Migration Incompleteness

**Risk:** Some contractor data not migrated to PARTY schema
**Impact:** REST API returns incomplete or incorrect data
**Likelihood:** HIGH (data migration is complex)

**Mitigation:**
- Run comprehensive data quality checks
- Compare legacy vs new API responses for 1000+ contractors
- Identify and fix gaps before REST API deployment
- Block REST API deployment until data migration is 100% complete

### Risk 2: Missing Fields in PARTY Schema

**Risk:** Some fields from legacy API not available in PARTY schema
**Impact:** Cannot achieve response parity with legacy API
**Likelihood:** MEDIUM (schema may not have all fields)

**Mitigation:**
- Review field mapping document (CONTRACTORS_API_FIELD_MAPPING.md)
- Identify any missing fields early
- Add to `party_attributes` JSONB if needed
- Get schema changes approved and deployed before REST API work

### Risk 3: Performance Regression

**Risk:** PARTY schema queries slower than legacy queries
**Impact:** Increased latency, poor user experience
**Likelihood:** LOW (single database should be faster)

**Mitigation:**
- Load test with production-scale data
- Add indexes on query filters (client_party_id, external_id, etc.)
- Use GraphQL DataLoaders for N+1 prevention
- Optimize queries before deployment

### Risk 4: No Rollback Path

**Risk:** Issues discovered after deployment, but no fallback to legacy
**Impact:** Broken API until issues fixed
**Likelihood:** MEDIUM (complex migration)

**Mitigation:**
- Feature flag controls REST API traffic (can disable new endpoint)
- Keep legacy API running in parallel during transition
- Gradual rollout: 10% → 50% → 100% over several weeks
- Comprehensive monitoring and alerting

---

## Decision Log

| Date | Decision | Rationale |
|------|----------|-----------|
| 2026-03-06 | PARTY schema only, no legacy queries | Clean break, simplified architecture, forces complete migration |
| 2026-03-05 | Target = OforceMacroServices | Lean on existing GraphQL API architecture |
| 2026-03-05 | Settlements API out of scope | Legacy ICP settlement stays authoritative |
| 2026-03-05 | Contractors → PARTY + bridge (ETL only) | Bridge pattern for data migration, not REST API queries |

---

## Success Criteria

**Data Migration Complete When:**
- ✅ All contractors from TBL_ICS in `party` table
- ✅ All addresses from TBL_ICS in `party_address` table
- ✅ All contacts from TBL_ICS/ICM in `party_contact` table
- ✅ All contracts from TBL_ICS in `contract` table
- ✅ All relationships from TBL_ROLLUPS in `party_relationship` table
- ✅ All legacy IDs in `xwalk_bridge` table
- ✅ All PII from DynamoDB in `party_attributes` (encrypted)
- ✅ Data quality checks pass (row counts, required fields)

**REST API Migration Complete When:**
- ✅ All Contractors API endpoints query PARTY schema only
- ✅ Response parity with legacy API (validated via fixtures)
- ✅ Performance meets or exceeds legacy API (< 500ms p95)
- ✅ All clients migrated to new endpoints
- ✅ Legacy API deprecated and shut down

---

## Next Steps

### Immediate (Blocking)

1. **Validate Data Migration Status**
   - Check if PARTY schema is already populated
   - Run row count comparisons
   - Identify any missing data

2. **Review Field Mapping with Data Team**
   - Confirm all fields are in PARTY schema
   - Identify any gaps (missing fields in party_attributes)
   - Get schema changes approved if needed

3. **Get UAT Access**
   - PARTY schema UAT database (read-only)
   - OforceMacroServices UAT environment
   - Test data availability

### After Data Migration Confirmed

4. **Implement GraphQL Queries**
   - Extend ContractorsQuery to include all fields
   - Add DataLoaders for performance
   - Test with UAT data

5. **Build REST Proxy**
   - Implement REST endpoints
   - Query GraphQL (PARTY schema only)
   - Transform to ContractorOutDto shape

6. **Validate and Deploy**
   - Compare legacy vs new responses
   - Load testing
   - Feature flag rollout

---

**Document Version:** 1.0
**Last Updated:** 2026-03-06
**Status:** APPROVED - This is the official migration approach
