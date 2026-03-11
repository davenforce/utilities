# Migration Decisions Needed

**Last Updated:** 2026-03-05
**Status:** Ready for Review
**Target:** OforceMacroServices GraphQL API

---

## ✅ Decisions Already Made

1. **Framework:** OforceMacroServices (.NET with HotChocolate GraphQL)
2. **Write Strategy:** PARTY schema only (TBLICS becomes read-only)
3. **Source of Truth:** PARTY wins when conflicts arise
4. **APIs in Scope:** Contractors, Webhooks, Integrations

---

## 🔴 Critical Decisions (Blocking Implementation)

### 1. Contractors API Field Mapping

**Question:** For each REST API field, what is the source in GraphQL/PARTY schema?

**Context:** Old Contractors API returns fields that need to map to:
- PARTY schema entities (party, party_address, party_contact)
- Legacy TBLICS via ICMContext.vw_Contract
- Computed/derived values

**Example - GET /contractors/{contractor_id} Response:**

```json
{
  "id": "abc-123-guid",              // ?
  "of_id": "12345",                  // ?
  "company_name": "Acme Corp",       // ?
  "first_name": "John",              // ?
  "last_name": "Doe",                // ?
  "middle_name": "Q",                // ?
  "email": "john@example.com",       // ?
  "date_of_birth": "1980-01-01",     // ?
  "address1": "123 Main St",         // ?
  "address2": "Apt 4",               // ?
  "city": "Austin",                  // ?
  "state": "TX",                     // ?
  "country": "US",                   // ?
  "postal_code": "78701",            // ?
  "phone": "(512) 555-1234",         // ?
  "ssn": "XXX-XX-1234",              // ?
  "tin": "12-3456789",               // ?
  "insured_id": "def-456-guid",      // ?
  "contractor_numeric_id": 789,      // ?
  "status": 1,                       // ?
  "terminated_date": null,           // ?
  "contracted_on": "2020-01-01"      // ?
}
```

**Need to know for EACH field:**
- [ ] Source: PARTY table?
- [ ] Source: party_address table?
- [ ] Source: party_contact table?
- [ ] Source: contract table?
- [ ] Source: contract_party table?
- [ ] Source: vw_Contract (legacy ICM)?
- [ ] Source: party_external_id bridge?
- [ ] Source: Computed/derived?

**Deliverable:** Excel/CSV mapping table with columns:
- REST API Field Name
- Data Type
- Source Table
- Source Column
- Nullable?
- Default Value
- Notes

---

### 2. Endpoint-to-GraphQL Query Mapping

**Question:** Should each REST endpoint become a GraphQL query, or combine into fewer queries?

**Old REST Endpoints → GraphQL Queries:**

| REST Endpoint | Proposed GraphQL Query | Decision |
|---------------|------------------------|----------|
| `GET /contractor-guids` | `contractorGuid(lastName, dob, governmentId)` | ☐ New query or extend existing? |
| `GET /contractors` | Use existing `contracts` query? | ☐ Reuse or create new? |
| `GET /contractors/{id}` | `contractor(id: ID!)` | ☐ New query or extend existing? |
| `GET /contractors/{id}/phones` | Nested in `contractor` query? | ☐ Separate or nested? |
| `GET /contractors/{id}/deposit-options` | Nested in `contractor` query? | ☐ Separate or nested? |
| `GET /contractors/{id}/clients` | Nested in `contractor` query? | ☐ Separate or nested? |
| `GET /contractors/{id}/ic_ids` | Nested or legacy-only? | ☐ Keep or deprecate? |
| `GET /contractors/{id}/rollup_ids` | Nested or legacy-only? | ☐ Keep or deprecate? |
| `GET /mastersub` | Use existing `subContracts` query? | ☐ Reuse or create new? |
| `GET /mastersub/{id}` | Use existing queries? | ☐ Reuse or create new? |
| `GET /icm/user/{id}` | `user(id: ID!)` or legacy-only? | ☐ Migrate or deprecate? |

**Decision Pattern:**
- **Option A:** One REST endpoint → one GraphQL query (1:1 mapping)
- **Option B:** Nested resolvers (e.g., `contractor { phones, depositOptions, clients }`)
- **Option C:** Flexible queries with optional fields (e.g., `contractor(id: ID!, includePhones: Boolean)`)

**Recommendation:** Option B (nested resolvers) follows GraphQL best practices

---

### 3. Mutation Mapping for Write Operations

**Question:** How should PUT/POST/DELETE operations map to GraphQL mutations?

**Old REST Endpoints → GraphQL Mutations:**

| REST Endpoint | HTTP Method | Proposed GraphQL Mutation | Decision |
|---------------|-------------|---------------------------|----------|
| `PUT /contractors/{id}` | PUT | `updateContractor(id: ID!, input: UpdateContractorInput!)` | ☐ Create new mutation |
| `POST /contractors` | POST | `createContractor(input: CreateContractorInput!)` | ☐ Create new mutation |

**Existing OMS Mutations to Consider:**
- `updateContract` - updates contract type/role
- `updateContractStatus` - changes contract status
- `assignMasterContract` - links sub to master

**Questions:**
- [ ] Should we extend existing mutations or create contractor-specific ones?
- [ ] What fields are mutable? (since PARTY is source of truth)
- [ ] How do updates trigger downstream effects? (EventStore? Webhooks?)

---

### 4. Legacy TBLICS Access Strategy

**Question:** When querying PARTY, when/how do we also fetch TBLICS data?

**Context:**
- OMS has `vw_Contract` (SQL Server view) via `ICMContext`
- PARTY schema is PostgreSQL
- Bridge via `party_external_id.IC_ID`

**Options:**

**Option A: Always Join (Eager)**
```graphql
{
  contractor(id: "abc") {
    legalName           # from PARTY
    ofId                # from vw_Contract via bridge
    settlementHistory   # from TBLICS via bridge
  }
}
```
- **Pro:** Simple, all data available
- **Con:** Performance hit if legacy data not needed

**Option B: Separate Queries (Manual)**
```graphql
{
  contractor(id: "abc") {
    legalName  # from PARTY only
  }

  contractorLegacyData(partyId: "abc") {
    ofId                # from vw_Contract
    settlementHistory   # from TBLICS
  }
}
```
- **Pro:** Performance, explicit opt-in
- **Con:** Requires multiple queries

**Option C: DataLoader Pattern (Smart Batching)**
```graphql
{
  contractor(id: "abc") {
    legalName           # from PARTY
    legacy {            # DataLoader batch-fetches via bridge
      ofId
      settlementHistory
    }
  }
}
```
- **Pro:** Best of both worlds
- **Con:** Implementation complexity

**Recommendation:** Option C (DataLoader) - already used in OMS

**Decision:** ☐ Confirm approach

---

### 5. Webhooks API Integration

**Question:** How should the Webhooks API (Elixir/Phoenix) integrate with OMS GraphQL?

**Current Webhooks Architecture:**
- Elixir/Phoenix application
- EventStore for event sourcing
- Postgres database for webhook subscriptions
- Oban for background jobs

**Integration Options:**

**Option A: Keep Webhooks Standalone, Call GraphQL**
```
Webhooks API (Elixir)
  └─ Calls OMS GraphQL API for contractor data
  └─ Manages subscriptions in own database
  └─ EventStore remains in Elixir
```
- **Pro:** Minimal migration, Elixir stays intact
- **Con:** Separate deployment, cross-service calls

**Option B: Migrate to OMS, Keep EventStore External**
```
OMS GraphQL (C#)
  ├─ New webhookSubscriptions query/mutation
  ├─ Webhook delivery via background jobs (Hangfire/Quartz?)
  └─ Calls external EventStore (Elixir or migrate?)
```
- **Pro:** Unified API surface
- **Con:** Major rewrite, EventStore integration complex

**Option C: Hybrid (Federation)**
```
OMS GraphQL (C#)
  └─ Federates to Webhooks GraphQL (Elixir via Absinthe?)
  └─ Webhooks exposes GraphQL schema
  └─ OMS stitches it in
```
- **Pro:** Best of both worlds
- **Con:** GraphQL federation complexity

**Questions:**
- [ ] Does Webhooks need to remain in Elixir? (EventStore, Oban, existing logic)
- [ ] Should EventStore be migrated to OMS or stay external?
- [ ] Are webhook subscriptions moving to PARTY schema?

**Recommendation:** Need more context on EventStore dependency

---

### 6. Integrations API Integration

**Question:** How should Integrations API (Elixir/Phoenix) integrate with OMS?

**Current Integrations Architecture:**
- Elixir/Phoenix application
- EventStore for event sourcing
- Postgres database for integration state
- Complex event processing logic

**Same Options as Webhooks (A/B/C above)**

**Additional Questions:**
- [ ] What events does Integrations publish/consume?
- [ ] Do integrations depend on settlements data?
- [ ] Is EventStore shared with Webhooks?
- [ ] Migration timeline vs. Webhooks (same time, separate?)

**Considerations:**
- If Webhooks stays in Elixir, Integrations probably should too
- If both migrate to OMS, EventStore strategy is critical
- Event sourcing in C# requires NEventStore or similar

---

### 7. Authentication Strategy

**Question:** How do migrated APIs handle auth?

**Current State:**
- **Old APIs:** AWS Cognito JWT tokens
- **OMS:** Auth0 JWT with policy-based authorization

**Options:**

**Option A: Dual Auth (Transition Period)**
```csharp
builder.Services.AddAuthentication()
    .AddJwtBearer("Auth0", options => { /* Auth0 config */ })
    .AddJwtBearer("Cognito", options => { /* Cognito config */ });
```
- Accept both Auth0 and Cognito during migration
- Gradually migrate clients to Auth0

**Option B: Auth0 Only (Clean Break)**
- All clients must switch to Auth0 tokens
- No backward compatibility

**Option C: API Gateway Translation**
- API Gateway accepts Cognito, translates to Auth0 for OMS

**Questions:**
- [ ] Can existing clients switch to Auth0 tokens?
- [ ] Is there a migration path for Cognito → Auth0?
- [ ] Timeline for auth cutover?

**Recommendation:** Option A (dual auth during transition)

---

### 8. Feature Flag Strategy

**Question:** How to gate migrated endpoints?

**OMS Pattern:**
- All new queries/mutations behind feature flags (Flagsmith)
- Example: `OmsENG23047ContractsQueryBe`

**For Migrated Endpoints:**

**Option A: Per-Endpoint Flags**
```
OmsENG24001ContractorGuidsQuery
OmsENG24002GetContractorQuery
OmsENG24003UpdateContractorMutation
...
```
- **Pro:** Granular control
- **Con:** Many flags to manage

**Option B: Per-API Flags**
```
OmsContractorsApiMigration
OmsWebhooksApiMigration
OmsIntegrationsApiMigration
```
- **Pro:** Simple, controls entire API
- **Con:** All-or-nothing

**Option C: Per-Client Flags**
```
EnableNewContractorsApiForClientA
EnableNewContractorsApiForClientB
```
- **Pro:** Gradual client rollout
- **Con:** Flag proliferation

**Recommendation:** Combination of B (API-level) + C (client-level)

**Decision:** ☐ Confirm flag strategy

---

### 9. Error Handling & Response Compatibility

**Question:** How to maintain REST API response format compatibility?

**Challenge:**
- Old APIs return HTTP status codes + JSON
- GraphQL returns HTTP 200 + errors in response body

**Options:**

**Option A: GraphQL Only (Breaking Change)**
```graphql
{
  contractor(id: "abc") {
    legalName
  }
  errors {
    message
    path
  }
}
```
- Clients must adapt to GraphQL error format

**Option B: REST Wrapper (Backward Compatible)**
```
GET /api/contractors/{id}
  └─ Internally calls GraphQL
  └─ Translates GraphQL response to REST JSON + HTTP status codes
```
- **Pro:** Zero client changes
- **Con:** Maintains REST layer

**Option C: Hybrid (Versioned)**
```
GET /v1/contractors/{id}  → Old REST API
GET /v2/contractors/{id}  → REST wrapper over GraphQL
/graphql                  → Direct GraphQL access
```
- **Pro:** Gradual migration
- **Con:** Three API surfaces to maintain

**Recommendation:** Option B (REST wrapper) during transition, then deprecate

---

### 10. Database Migration Strategy

**Question:** How do we populate PARTY schema from existing contractor data?

**Context:**
- TBLICS has historical contractor data
- PARTY schema is already populated (from enrollment migration?)
- Need to ensure all contractors in TBLICS are also in PARTY

**Questions:**
- [ ] Is PARTY already fully populated from TBLICS?
- [ ] Do we need a one-time data migration?
- [ ] Do we need ongoing sync (dual-write) during transition?
- [ ] How do we handle missing contractors in PARTY?

**Options:**

**Option A: PARTY Already Complete**
- Assume all contractors already migrated
- Use bridges for everything
- No additional migration needed

**Option B: One-Time Backfill**
```sql
INSERT INTO party (...)
SELECT ... FROM TBLICS.TBL_ICS
WHERE NOT EXISTS (
    SELECT 1 FROM party_external_id
    WHERE id_type = 'IC_ID' AND external_id = TBL_ICS.ID
);
```

**Option C: Lazy Migration**
- On first access, if contractor not in PARTY, migrate it
- Background job catches up over time

**Decision:** ☐ Confirm PARTY population status

---

### 11. Performance & Caching

**Question:** What caching strategy for frequently accessed data?

**High-Traffic Endpoints:**
- `/contractor-guids` (28.8% of traffic)
- `/contractors/{id}` (12% of traffic)

**OMS Caching:**
- Uses `Caching.Extensions` library (Redis?)
- DataLoaders for N+1 prevention (already implemented)

**Questions:**
- [ ] Should we cache entire contractor objects?
- [ ] Cache by party_id or by IC_ID?
- [ ] TTL strategy?
- [ ] Cache invalidation on updates?

**Recommendation:** Start with DataLoaders (already working), add Redis later if needed

---

### 12. Testing Strategy

**Question:** How do we validate parity with old APIs?

**Approaches:**

**Option A: Fixture-Based Tests (Planned)**
- Capture UAT requests/responses as fixtures
- Run fixtures against new GraphQL endpoints
- Assert responses match

**Option B: Shadow Testing (Planned)**
- Dual-call: old REST + new GraphQL
- Compare responses, log differences
- Gradual rollout based on parity

**Option C: Contract Testing**
- Define expected schemas (Pact, Spring Cloud Contract)
- Validate both old and new APIs meet contract

**Questions:**
- [ ] Do we test REST wrapper or GraphQL directly?
- [ ] How do we handle GraphQL's flexible response shapes?
- [ ] Who reviews parity test failures?

**Recommendation:** A + B (fixtures + shadow testing)

---

## 🟡 Medium Priority Decisions (Can Defer)

### 13. Versioning Strategy

**Question:** How do we version the GraphQL schema?

**Options:**
- Field deprecation (@deprecated directive)
- Separate schemas (v1, v2)
- No versioning (only additive changes)

**OMS Current Practice:** Additive only (no breaking changes)

### 14. Rate Limiting

**Question:** Same rate limits as old APIs?

**Old API:** (unknown - need to check)
**OMS:** (unknown - need to check)

### 15. Observability

**Question:** How to maintain monitoring/alerting parity?

**Old APIs:** CloudWatch? DataDog?
**OMS:** (likely DataDog based on Webhooks deployment expert skill)

### 16. Documentation

**Question:** How to maintain API documentation?

**Old APIs:** README.io (https://api-guide.oforce.com)
**OMS GraphQL:** Introspection + GraphQL Playground?

---

## 📋 Decision Summary Checklist

### Contractors API
- [ ] **Field mapping complete** (PARTY vs TBLICS for each field)
- [ ] **Endpoint-to-query mapping approved**
- [ ] **Mutation mapping approved**
- [ ] **Legacy TBLICS access strategy confirmed** (DataLoader recommended)
- [ ] **REST wrapper vs. GraphQL-only decision**
- [ ] **Feature flag strategy** (API-level + client-level recommended)
- [ ] **Auth strategy** (dual auth recommended)
- [ ] **PARTY population status** (already complete? backfill needed?)

### Webhooks API
- [ ] **Integration approach** (standalone/migrate/hybrid)
- [ ] **EventStore strategy** (keep in Elixir? migrate to OMS?)
- [ ] **Subscription data migration** (to PARTY schema?)
- [ ] **Background job framework** (keep Oban? use Hangfire?)

### Integrations API
- [ ] **Integration approach** (standalone/migrate/hybrid)
- [ ] **EventStore strategy** (shared with webhooks? migrate?)
- [ ] **Event processing migration** (keep Elixir? port to C#?)
- [ ] **Timeline** (same as webhooks? separate?)

### Cross-Cutting
- [ ] **Testing strategy approved** (fixtures + shadow testing)
- [ ] **Performance targets** (match old APIs? improve?)
- [ ] **Caching strategy** (DataLoaders + Redis if needed)

---

## 🚀 Next Steps

**Immediate (to unblock implementation):**

1. **Complete Contractors field mapping** (Excel/CSV deliverable)
2. **Confirm PARTY population status** (data already migrated?)
3. **Decide on Webhooks/Integrations approach** (standalone vs migrate)
4. **Create first GraphQL query** (e.g., contractorGuid) as proof-of-concept

**Short-term (within 1-2 weeks):**

5. **Implement REST wrapper pattern** (if going that route)
6. **Set up fixture capture from UAT**
7. **Configure dual auth** (Auth0 + Cognito)
8. **Create feature flags** for migrated endpoints

**Medium-term (within 1 month):**

9. **Migrate top 5 contractor endpoints**
10. **Shadow test against UAT**
11. **Pilot with low-risk client**
12. **Iterate based on feedback**

---

## 📞 Who Needs to Approve?

| Decision Category | Approver | Status |
|-------------------|----------|--------|
| Field mapping (PARTY vs TBLICS) | Tech lead / Architect | ☐ Pending |
| GraphQL schema design | Tech lead / API team | ☐ Pending |
| Webhooks/Integrations approach | Architect / Team | ☐ Pending |
| Auth strategy (dual auth) | Security / Architect | ☐ Pending |
| Feature flag strategy | Product / Engineering | ☐ Pending |
| Testing strategy | QA / Engineering | ☐ Pending |
| Timeline & priorities | Product / Management | ☐ Pending |

---

## 📝 Notes

- Write strategy already decided: **PARTY only, TBLICS read-only**
- Source of truth already decided: **PARTY wins**
- Target already decided: **OforceMacroServices GraphQL**
- Explored OMS GraphQL schema (see exploration report for details)
- OMS uses HotChocolate, code-first schema, feature flags, Auth0 JWT

**Key OMS Patterns to Follow:**
- Service-based data access (IContractorService, IContractsService)
- DataLoaders for N+1 prevention
- Policy-based authorization
- Feature flags on all new endpoints
- `IQueryable` returns for GraphQL projection
- Records for DTOs and filters
