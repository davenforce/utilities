# API Migration Scope

**Last Updated:** 2026-03-05
**Architecture Decision:** Lean on OforceMacroServices GraphQL API

---

## In Scope

### 1. Contractors API (Full Migration)
**Source:** `api.contractors` (.NET Core 2.1)
**Target:** OforceMacroServices GraphQL / REST endpoints
**Data Strategy:** Use new PostgreSQL PARTY schema + bridge to legacy TBLICS

**Endpoints to Migrate:**
- `/contractor-guids` (28.8% of traffic)
- `/contractors/{contractor_id}` (12.0% of traffic)
- `/contractors/{contractor_id}/phones` (8.6% of traffic)
- `/contractors/{contractor_id}/deposit-options` (8.2% of traffic)
- `/contractors` (list/search)
- `/contractors/{contractor_id}/ic_ids`
- `/contractors/{contractor_id}/rollup_ids`
- `/contractors/{contractor_id}/clients`
- `/icm/user/*` endpoints
- `/mastersub/*` endpoints

**Data Sources:**
```
NEW: PostgreSQL PARTY schema (16 tables)
  - party, party_address, party_contact
  - enrollment, enrollment_event
  - contract, contract_party
  - user_account

LEGACY (via bridge): TBLICS schema
  - TBL_ICS (IC_ID, contractor records)
  - TBL_ROLLUPS (business groupings)
  - ICM USERS (user records)
  - Join via: party_external_id.IC_ID → TBLICS.TBL_ICS.ID
```

**Key Challenge:** Mapping old contractor data model to new PARTY model while maintaining TBLICS joins

---

### 2. Integrations API (Partial Migration?)
**Source:** `integrations` (Elixir/Phoenix)
**Target:** OforceMacroServices
**Status:** TBD - need to determine which endpoints migrate vs. keep as-is

**Considerations:**
- Does integrations depend on settlements data?
- Can it work with PARTY schema alone?
- EventStore dependency - migrate or keep?

---

### 3. Webhooks API (Partial Migration?)
**Source:** `webhooks` (Elixir/Phoenix)
**Target:** OforceMacroServices
**Status:** TBD - need to determine scope

**Considerations:**
- Webhook subscriptions - migrate or keep?
- Event delivery - use OMS patterns?

---

## Out of Scope (Critical!)

### ❌ Settlements API - NOT MIGRATING
**Source:** `api.settlements` (.NET Core 3.1)
**Decision:** Settlements functionality stays in legacy systems

**Why:**
- Settlement tables are NOT being migrated to new schema
- Legacy ICP Settlement system remains authoritative
- Complex settlement business logic stays as-is

**Endpoints NOT Migrating:**
- `/settlements/{settlementId}` (21.4% of traffic) ← stays in legacy
- `/partners/*`
- `/clients/*`
- `/commissions/*`
- `/deductions/*`
- `/disbursements/*`

**Data Remains In:**
```
LEGACY ICP Settlement:
  - TBL_CHECKS (payment records)
  - SETTLEMENTS (settlement batches)
  - TBL_BANKS (bank info)
  - EDW_PROD.RAWDATA (Snowflake)
```

**How Other APIs Access Settlements:**
- **Via bridge table:** Use `party_external_id.IC_ID` to join to TBLICS → settlements
- **Keep legacy API calls:** Call old settlements API directly if needed
- **GraphQL federation:** Potentially federate legacy settlement queries

---

## The Joining Challenge

### Problem
New PARTY schema needs to join with legacy TBLICS for:
- Historical contractor data
- Settlement relationships
- Payment history
- Bank account info
- Master/sub contractor relationships

### Current Bridge Strategy
```sql
-- Example: Get contractor's settlement data
SELECT
    p.id AS party_id,
    p.legal_name,
    ic.CONTRACTOR_GUID,
    ic.COMPANY_NAME,
    s.* -- settlement data
FROM party p
JOIN party_external_id pei ON p.id = pei.party_id AND pei.id_type = 'IC_ID'
JOIN TBLICS.TBL_ICS ic ON ic.ID = CAST(pei.external_id AS INTEGER)
JOIN TBLICS.SETTLEMENTS s ON s.ICID = ic.ID
WHERE p.id = :party_id;
```

### Challenges
1. **Schema Mismatch:**
   - PARTY model is normalized, TBLICS is denormalized
   - Field names don't match (`legal_name` vs `COMPANY_NAME`)
   - Data types differ (UUID vs integer IDs)

2. **Multiple Bridges:**
   - Need IC_ID for settlements
   - Need CONTRACTOR_GUID for insurance
   - Need USER_NUMERIC_ID for direct deposit

3. **Data Completeness:**
   - ICM_ONLY contractors have no TBLICS record
   - Some fields exist in PARTY but not TBLICS (and vice versa)
   - Determining source of truth for each field

4. **Performance:**
   - Cross-database joins (PostgreSQL → Snowflake/SQL Server)
   - Potential N+1 queries
   - Caching strategy needed

5. **Transaction Boundaries:**
   - Can't update PARTY + TBLICS atomically
   - Eventual consistency issues
   - Rollback complexity

---

## Migration Strategy Per API

### Contractors API → PARTY + TBLICS Bridge

**Approach:**
1. **Read-heavy endpoints:** Favor new PARTY schema, bridge to TBLICS only when needed
   - `/contractors/{id}` → query PARTY first, augment with TBLICS fields via bridge
   - `/contractor-guids` → query PARTY, return CONTRACTOR_GUID from bridge table

2. **Write endpoints:** Write to PARTY, sync to TBLICS if needed (or deprecate TBLICS writes)
   - `PUT /contractors/{id}` → update PARTY, mark TBLICS as stale?

3. **Legacy-only data:** Query TBLICS directly via bridge
   - Settlement history: always from TBLICS
   - Payment methods: might be in both (reconcile)

**Data Source Decision Tree:**
```
Endpoint needs:
├─ Basic contractor info (name, email, address)
│  └─ Use PARTY schema (authoritative)
│
├─ Settlement history
│  └─ Bridge to TBLICS → settlements tables
│
├─ Master/sub relationships
│  └─ Check PARTY first, fallback to TBLICS if missing
│
├─ Bank/payment info
│  └─ Check both PARTY and TBLICS, reconcile (how?)
│
└─ Historical data (pre-migration)
   └─ TBLICS only
```

### Integrations API → TBD

**Questions:**
- Does it need settlement data? If yes, keep calling legacy API
- Does it need contractor data? If yes, use PARTY + bridge
- EventStore migration strategy?

### Webhooks API → TBD

**Questions:**
- Webhook subscriptions: where do they live?
- Event delivery: OMS patterns or keep as-is?

---

## Decision Log

| Date | Decision | Rationale |
|------|----------|-----------|
| 2026-03-05 | Target = OforceMacroServices | Lean on GraphQL API architecture |
| 2026-03-05 | Settlements API out of scope | Legacy ICP settlement stays authoritative |
| 2026-03-05 | Contractors → PARTY + TBLICS bridge | Use new schema, join to legacy when needed |

---

## Open Questions

### Critical Path Blockers
1. **Which fields come from PARTY vs. TBLICS?**
   - Need detailed field mapping document
   - Determine source of truth for each contractor field
   - Handle conflicts (if PARTY and TBLICS disagree, which wins?)

2. **Write strategy for contractors:**
   - Do we write to both PARTY and TBLICS?
   - Is TBLICS becoming read-only?
   - What's the long-term plan for TBLICS data?

3. **Performance of cross-database joins:**
   - PostgreSQL PARTY → Snowflake TBLICS joins
   - Should we denormalize/cache in PARTY?
   - GraphQL DataLoader strategy?

4. **Settlement endpoint access:**
   - Do migrated APIs call legacy settlements API directly?
   - Or do we expose settlements via GraphQL (federated)?
   - Authentication/authorization for cross-API calls?

### Nice to Have Clarity
5. **Integrations API scope:**
   - Full migration, partial, or stay as-is?
   - EventStore migration strategy?

6. **Webhooks API scope:**
   - Full migration, partial, or stay as-is?

7. **UAT data for PARTY schema:**
   - Does UAT have the new PARTY schema?
   - Or only legacy TBLICS?
   - How do we test bridges in UAT?

---

## Next Steps

### Immediate (Blocking)
1. **Create detailed field mapping:** Contractors API fields → PARTY schema + TBLICS bridge
2. **Document source of truth rules:** Which system wins for each field
3. **Define write strategy:** PARTY-only, dual-write, or TBLICS read-only?

### Once Mapping Complete
4. **Get UAT access** (database + APIs)
5. **Capture fixtures** for contractors endpoints
6. **Build first endpoint** with PARTY + TBLICS bridge
7. **Validate bridge performance** and optimize

### After First Endpoint Proven
8. **Determine Integrations/Webhooks scope**
9. **Expand to remaining contractors endpoints**
10. **Shadow test against UAT**
11. **Incremental cutover**

---

## Success Criteria

**Contractors API Migration is Complete When:**
- ✅ All contractors endpoints use PARTY schema as primary source
- ✅ Legacy TBLICS data accessible via bridge (when needed)
- ✅ Settlement relationships work (via IC_ID bridge)
- ✅ Response parity with old API (via fixtures)
- ✅ Performance meets or exceeds old API
- ✅ All clients migrated to new endpoints

**Settlements API Success:**
- ✅ Left as-is (or minimal wrapper in OMS)
- ✅ Other APIs can still access via bridge/federation

**Overall Migration Success:**
- ✅ Contractors API fully in OforceMacroServices
- ✅ Integrations/Webhooks migrated (scope TBD)
- ✅ Bridge tables working reliably
- ✅ Cross-system joins performant
- ✅ Old APIs deprecated and shut down
