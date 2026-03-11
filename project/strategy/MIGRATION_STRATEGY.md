# API Factory Migration Strategy

**Last Updated:** 2026-03-09
**Status:** Ready for Implementation - UAT Fixture Capture & REST→GraphQL Proxy

**Strategy:** UAT Integration Testing → TDD Migration → Shadow Validation → Incremental Cutover

A phased approach to safe, test-driven API migration without production proxy access.

---

## Executive Summary

### Migration Scope

**Total Production Traffic:** 131.5M requests/month across 48 endpoints from 15 clients

**Endpoints to Migrate:** ~15-20 endpoints (3.6M requests, 2.7% of traffic)
- Contractors API: 13 endpoints
- Integrations API: 7 endpoints
- Webhooks API: 1 endpoint

**Endpoints NOT Migrating:** ~26 endpoints (127.9M requests, 97.2% of traffic)
- All Settlements API endpoints remain in api.settlements per requirements

### Architecture Approach

**REST API Proxy → GraphQL → Unified Database Schema**

```
┌─────────────────┐
│  Legacy Clients │
│ (External APIs) │
└────────┬────────┘
         │ REST (same shapes)
         ▼
┌─────────────────────────┐
│   API Factory (NEW)     │
│  REST Controllers       │
│  - Thin proxy layer     │
│  - Shape transformation │
│  - Feature flags        │
│  - Fallback to legacy   │
└───────────┬─────────────┘
            │ GraphQL
            ▼
┌─────────────────────────┐
│  OforceMacroServices    │
│  GraphQL Federation     │
│  - Contractor Server    │
│  - Document Server      │
│  - User Server          │
│  - Integration Server   │
└───────────┬─────────────┘
            │
            ▼
┌─────────────────────────┐
│   PostgreSQL (NEW)      │
│  - Party (unified ID)   │
│  - Contract             │
│  - Enrollment           │
│  - Document             │
└─────────────────────────┘
```

### The Problem

Migrating multiple API repositories (Contractors, Settlements, Integrations, Webhooks) to a unified backend with new schemas — **without breaking production**.

**Core Challenges:**
- No existing test coverage to validate parity
- Multiple services with internal boundary calls (DB, S3, downstream services)
- Clients need to be cut over incrementally
- Risk of subtle regressions in business logic
- **Cannot install proxy in production** to record traffic

### The Solution

**① UAT Fixture Capture** → **② TDD with GraphQL** → **③ Shadow Testing** → **④ Incremental Cutover**

---

## Phase 0: Critical Blockers (MUST RESOLVE FIRST)

### Blocker 1: ICM Data Migration 🔴 CRITICAL PATH

**Problem:** Professional credentials (DOT, FMCSA, driver's license) from ICM Dynamic3/Dynamic6 fields are not yet migrated to Party JSONB schema.

**Impact:** Blocks `/contractors`, `/contractors/{id}`, and related endpoints representing 4.1M requests/month (90% of migration traffic).

**Required:** Migrate ICM data into `party_attributes.work.*` JSONB block:
```sql
-- Target schema
party_attributes = {
  "work": {
    "dot_number": "...",
    "fmcsa_number": "...",
    "driver_license_number": "...",
    "driver_license_state": "...",
    "driver_license_expiration": "..."
  }
}
```

**Owner:** Data Engineering
**Estimate:** 2-4 weeks
**Priority:** P0 - Blocking entire migration

### Blocker 2: Authorization Mapping 🟡 HIGH PRIORITY

**Problem:** OAuth Client ID → OMS client scoping needs definition for multi-tenant filtering.

**Current:** Legacy APIs use OAuth `client_id` claim to filter contractors by client
**Target:** Need to map OAuth client to `Contract.client_party_id` or similar

**Required:** Define and implement authorization middleware

**Owner:** Backend + Security teams
**Estimate:** 3-5 days
**Priority:** P1 - Blocks `/contractors` list endpoint

### Blocker 3: Phone Extension Handling 🟡 MEDIUM PRIORITY

**Problem:** Architecture decision needed on how to store phone extensions.

**Options:**
1. Concatenate: `"555-123-4567 ext 123"` (simplest)
2. JSON in value: `{"number":"555-123-4567","ext":"123"}`
3. New JSONB field: Add `contact_details` column

**Recommendation:** Option 1 for MVP, Option 3 for long-term extensibility

**Owner:** Tech Lead + Architect
**Estimate:** 1 day decision
**Priority:** P1 - Blocks `/contractors/{id}/phones`

---

## Phase 1: Foundation & UAT Fixture Capture (Weeks 1-2)

### 1.1 Set Up API Factory Project

**Goal:** Create new REST API project that proxies to OforceMacroServices GraphQL

**Tasks:**
- [ ] Initialize ASP.NET Core Web API project (or preferred framework)
- [ ] Add GraphQL client library (e.g., StrawberryShake, GraphQL.Client)
- [ ] Set up dependency injection for GraphQL clients
- [ ] Configure feature flags (Flagsmith or similar)
- [ ] Set up health check endpoints
- [ ] Configure CORS, authentication middleware

**Deliverable:** Running API Factory with health checks

**Owner:** Backend team
**Estimate:** 3-5 days

### 1.2 Set Up UAT Integration Testing & Fixture Capture

**Goal:** Establish fixture capture from UAT APIs for test-driven development

Since we can't proxy production traffic, we'll **capture fixtures from UAT** by running integration tests against the live UAT APIs.

#### UAT Environment Setup

**Local → UAT connections:**
```yaml
# .env.uat
CONTRACTORS_DB_UAT=Server=uat-db.oforce.com;Database=contractors_uat;...
SETTLEMENTS_DB_UAT=Server=uat-db.oforce.com;Database=settlements_uat;...
INTEGRATIONS_DB_UAT=Host=uat-pg.oforce.com;Database=integrations_uat;...

CONTRACTORS_API_UAT=https://contractors-api.uat.oforce.com
SETTLEMENTS_API_UAT=https://settlements-api.uat.oforce.com
INTEGRATIONS_API_UAT=https://integrations-api.uat.oforce.com
WEBHOOKS_API_UAT=https://webhooks-api.uat.oforce.com
```

**Setup Tasks:**
- [ ] Get VPN access to UAT environment
- [ ] Set up read-only UAT database connections
- [ ] Configure UAT API credentials (OAuth tokens)
- [ ] Test connectivity from local development environment
- [ ] Build integration test harness
- [ ] Capture first fixture (choose simple endpoint)

#### What Gets Captured

- **HTTP layer:** request/response pairs from UAT APIs (headers, body, status)
- **Database queries:** actual queries fired and result sets (from UAT DB observation)
- **Edge cases:** identified from production logs (client-specific behaviors, error cases)
- **Business scenarios:** end-to-end workflows (create contractor → add deposit option → settlement)

#### Fixture Output Structure

A **fixture library** sourced from UAT that becomes the test suite for building the new API.

```
fixtures/
  contractors/
    01_get_contractor_by_id.json
    02_get_contractor_by_id_with_icm_filter.json
    03_get_contractor_phones.json
    04_get_contractor_phones_multiple.json
    05_get_contractors_list.json
    06_get_contractors_list_pagination.json
  integrations/
    01_get_contractor_documents.json
    02_get_contractor_contracts.json
  ...
```

Each fixture:
```json
{
  "scenario": "Get contractor by ID with icmClientId filter",
  "request": {
    "method": "GET",
    "path": "/contractors/{contractor_id}",
    "params": { "contractor_id": "abc-123", "icmClientId": 42 },
    "headers": { "Authorization": "Bearer ..." }
  },
  "response": {
    "status": 200,
    "body": { ... },
    "headers": { ... }
  },
  "database_queries": [
    "SELECT * FROM contractors WHERE ...",
    "SELECT * FROM icm_users WHERE ..."
  ],
  "downstream_calls": [
    { "service": "s3", "method": "get", "key": "..." }
  ]
}
```

#### Prioritization

Use production usage analysis to prioritize fixture capture:

**Top 5 endpoints = 79% of migration traffic:**
1. `/contractors/{contractor_id}` — 904K requests/month
2. `/contractors/{contractor_id}/phones` — 824K requests/month
3. `/contractors` — 1.15M requests/month
4. `/contractors/{contractor_id}/clients` — 621K requests/month
5. `/clients/{client_id}/contractors/{contractor_id}/documents` — 767K requests/month

Start with these, capture fixtures for all major clients (especially top clients representing 60%+ of traffic).

**Deliverable:** Working UAT test harness with sample fixtures

**Owner:** QA + Backend
**Estimate:** 3-5 days

### 1.3 GraphQL Schema Extensions

**Goal:** Extend OforceMacroServices GraphQL schema for contractor queries

**Tasks:**
- [ ] Add Party query extensions (filters for external_id, of_id, etc.)
- [ ] Add date filtering (created_at, updated_at)
- [ ] Add pagination support (cursor-based)
- [ ] Add JSONB attribute extraction helpers
- [ ] Add PartyContact/PartyAddress relationship queries

**Deliverable:** Extended GraphQL schema ready for contractor queries

**Owner:** OforceMacroServices team
**Estimate:** 5-8 days

---

## Phase 2: Pilot Migration - `/contractors/{contractor_id}/phones` (Weeks 3-4)

### Why This Endpoint First?

✅ **Lowest complexity** - Simple data mapping (phones → PartyContact)
✅ **No ICM blocker** - Doesn't depend on ICM migration
✅ **High impact** - 824K requests/month
✅ **Establishes patterns** - REST proxy, GraphQL queries, fixture-driven TDD, testing, rollout

### Fixture-Driven TDD Workflow

```
1. Capture UAT fixtures for `/contractors/{id}/phones`
   │ (multiple scenarios: single phone, multiple phones, with extensions, etc.)
   ▼
2. Write test in API Factory: GET("/contractors/abc-123/phones") → expect(fixture.response)
   │
   ▼
3. Test FAILS (endpoint doesn't exist yet)
   │
   ▼
4. Implement GraphQL query in OforceMacroServices
   │
   ▼
5. Implement REST proxy controller in API Factory
   │ - Call GraphQL query
   │ - Transform response to legacy shape
   │ - Add feature flag + fallback
   ▼
6. Test PASSES → endpoint ready for shadow testing
```

### 2.1 Data Migration

**Tasks:**
- [ ] Write migration script (ICM phones → PartyContact)
- [ ] Run migration in UAT
- [ ] Validate data completeness
- [ ] Run reconciliation (compare ICM vs Party counts)

**SQL Script:**
```sql
INSERT INTO party_contact (party_id, contact_type, value, status, is_primary)
SELECT
  p.id,
  CASE ic_phones.phone_type
    WHEN 0 THEN 'PHONE_SUPPORT'
    WHEN 1 THEN 'PHONE_MOBILE'
    WHEN 2 THEN 'PHONE_HOME'
    WHEN 3 THEN 'PHONE_SUPPORT'
  END,
  CASE
    WHEN ic_phones.extension IS NOT NULL
    THEN ic_phones.phone_number || ' ext ' || ic_phones.extension
    ELSE ic_phones.phone_number
  END,
  'ACTIVE',
  (ROW_NUMBER() OVER (PARTITION BY ic.contractor_guid, ic_phones.phone_type ORDER BY ic_phones.phone_id) = 1)
FROM ic_phones
JOIN ic ON ic.ic_id = ic_phones.ic_id
JOIN party p ON p.external_id = ic.contractor_guid::text;
```

**Owner:** Data Engineering
**Estimate:** 2 days

### 2.2 Capture UAT Fixtures

**Tasks:**
- [ ] Run integration tests against UAT Contractors API
- [ ] Capture fixtures for multiple scenarios:
  - Single phone number
  - Multiple phone numbers (home, mobile, business)
  - Phone with extension
  - Phone without extension
  - Primary phone vs non-primary
  - Error cases (404, 401)
- [ ] Validate fixture completeness
- [ ] Store in `fixtures/contractors/` directory

**Owner:** QA + Backend
**Estimate:** 1 day

### 2.3 GraphQL Query Implementation

**Tasks:**
- [ ] Create `GetPartyPhones` query in Contractor GraphQL server
- [ ] Add filtering by contactType (startsWith "PHONE_")
- [ ] Add status filtering (ACTIVE only)
- [ ] Add unit tests
- [ ] Deploy to UAT

**GraphQL Schema:**
```graphql
type Query {
  party(id: UUID!): Party
}

type Party {
  id: UUID!
  contacts(
    where: PartyContactFilterInput
  ): [PartyContact!]!
}

type PartyContact {
  id: UUID!
  contactType: String!
  value: String!
  status: String!
  isPrimary: Boolean!
}
```

**Owner:** OforceMacroServices team
**Estimate:** 1 day

### 2.4 REST Proxy Controller Implementation (TDD)

**Tasks:**
- [ ] Write test using captured fixtures
- [ ] Create `ContractorsController` in API Factory
- [ ] Implement `GET /contractors/{contractor_id}/phones`
- [ ] Call GraphQL `GetPartyPhones` query
- [ ] Transform GraphQL response to legacy shape
- [ ] Add feature flag check
- [ ] Add fallback to legacy API
- [ ] Verify tests pass
- [ ] Add integration tests with all captured fixtures

**Test Structure:**
```csharp
// Tests/Integration/ContractorPhonesTests.cs (in API Factory)

[Fact]
public async Task GetContractorPhones_ReturnsExpectedResponse()
{
    // Arrange
    var fixture = LoadFixture("contractors/03_get_contractor_phones.json");
    var client = _factory.CreateClient();

    // Act
    var response = await client.GetAsync(
        fixture.Request.Path,
        headers: fixture.Request.Headers
    );

    // Assert
    Assert.Equal(fixture.Response.Status, response.StatusCode);
    var content = await response.Content.ReadAsStringAsync();
    AssertJsonEquivalent(fixture.Response.Body, content);
}
```

**Controller Implementation:**
```csharp
[ApiController]
[Route("contractors")]
public class ContractorsController : ControllerBase
{
    private readonly IGraphQLClient _graphqlClient;
    private readonly ILegacyApiClient _legacyClient;
    private readonly IFeatureFlagService _featureFlags;

    [HttpGet("{contractorId}/phones")]
    public async Task<IActionResult> GetPhones(Guid contractorId)
    {
        // Feature flag check
        if (!await _featureFlags.IsEnabledAsync("ContractorPhonesGraphQL"))
        {
            return await _legacyClient.GetPhones(contractorId);
        }

        try
        {
            var response = await _graphqlClient.GetPartyPhones.ExecuteAsync(contractorId);

            var phones = response.Data.Party.Contacts
                .Select(c => new {
                    type = MapContactType(c.ContactType),
                    number = ParseNumber(c.Value),
                    extension = ParseExtension(c.Value)
                });

            return Ok(phones);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "GraphQL query failed, falling back to legacy");
            return await _legacyClient.GetPhones(contractorId);
        }
    }

    private string MapContactType(string contactType) => contactType switch
    {
        "PHONE_MOBILE" => "Mobile",
        "PHONE_HOME" => "Home",
        "PHONE_SUPPORT" => "Business",
        _ => "Unknown"
    };
}
```

**Owner:** Backend team
**Estimate:** 2 days

### 2.5 Shadow Testing Against UAT

**Goal:** Validate response parity between old and new APIs in UAT

Since we can't proxy production, we'll set up a **shadow testing harness in UAT**:

1. **Replay UAT traffic** through both old and new APIs
2. **Compare responses** and flag differences
3. **Feed mismatches back as failing tests**
4. **Iterate until responses match**

**Shadow Test Setup:**
```python
# shadow_test_runner.py

def shadow_test_endpoint(fixture):
    # Call OLD UAT API
    old_response = requests.get(
        f"{UAT_OLD_API}{fixture.request.path}",
        params=fixture.request.params,
        headers=fixture.request.headers
    )

    # Call NEW API Factory (pointing at UAT databases via GraphQL)
    new_response = requests.get(
        f"{API_FACTORY_UAT}{fixture.request.path}",
        params=fixture.request.params,
        headers=fixture.request.headers
    )

    # Diff responses
    diff = compare_responses(old_response, new_response)

    if diff:
        # Generate new failing test
        generate_test_from_diff(fixture, diff)
        return False

    return True
```

**Validation Criteria:**

An endpoint is **ready for production** when:
- ✅ All fixture tests pass
- ✅ Shadow testing shows 100% response parity with UAT
- ✅ No database query regressions (performance, correctness)
- ✅ All edge cases from production logs tested

**Tasks:**
- [ ] Build shadow testing harness
- [ ] Run shadow tests with all captured fixtures
- [ ] Compare old vs new responses
- [ ] Fix any mismatches (iterate back to 2.4)
- [ ] Load testing (target: handle 824K requests/month)
- [ ] Performance testing (p95 < 200ms)

**Owner:** QA + Backend
**Estimate:** 2 days

### 2.6 Production Rollout

**Strategy:** Gradual rollout with feature flags

```
Week 1: Deploy to UAT → Validate correctness
Week 2: Production 10% → Monitor for 48 hours
Week 3: Production 50% → Monitor for 48 hours
Week 4: Production 100% → Monitor for 1 week
Week 5: Deprecate legacy endpoint
```

**Monitoring:**
- Error rate (target: < 0.1%)
- Latency p95 (target: < 200ms)
- Data discrepancies (target: 0)
- Client-specific issues (group by OAuth client ID)

**Alert on:**
- Error rate > 0.5% (old API baseline)
- Latency p95 > 2x old API
- Any client experiencing >10 errors/hour

**Rollback Plan:**

Keep old APIs running for **1-2 months** after full cutover as a safety net.

```
If critical issue detected:
  1. Route affected clients back to old API (feature flag off)
  2. Debug and fix in new API Factory
  3. Re-validate with shadow testing
  4. Re-cutover when fixed
```

**Owner:** DevOps + Backend
**Estimate:** 1 week (hands-off monitoring)

---

## Phase 3: Core Contractor Endpoints (Weeks 5-10)

Apply the same **Fixture-Driven TDD workflow** established in Phase 2 to core endpoints.

### 3.1 GET `/contractors` - List Contractors (Weeks 5-7)

**Prerequisites:**
- ✅ ICM data migration complete
- ✅ Authorization mapping defined
- ✅ `/phones` endpoint validated

**Complexity:** MEDIUM
**Effort:** 13.5-23.5 days
**Priority:** HIGH

**Workflow:**
1. Capture UAT fixtures (multiple filter scenarios, pagination, sorting)
2. Write tests with captured fixtures
3. Extend GraphQL schema (date filters, pagination, client scoping)
4. Implement REST proxy controller
5. Transform responses (35 fields)
6. Shadow testing & validation
7. Gradual rollout

**Tasks:**
- [ ] Capture fixtures (10+ scenarios)
- [ ] Extend GraphQL schema (date filters, pagination)
- [ ] Build REST proxy controller
- [ ] Transform responses (35 fields)
- [ ] Shadow testing & validation
- [ ] Gradual rollout

**Detailed Plan:** See `/project/feasibility_analysis/contractors_endpoint.md`

### 3.2 GET `/contractors/{contractor_id}` - Single Contractor (Weeks 8-10)

**Prerequisites:**
- ✅ ICM data migration complete
- ✅ Authorization mapping defined
- ✅ `/contractors` list endpoint validated

**Complexity:** HIGH
**Effort:** 12-14 days
**Priority:** HIGH

**Workflow:**
1. Capture UAT fixtures (with/without enrollment_id, various clients)
2. Write tests with captured fixtures
3. Build GraphQL query with JSONB extraction
4. Implement REST proxy controller
5. Handle enrollment_id filtering
6. Shadow testing & validation
7. Gradual rollout

**Tasks:**
- [ ] Capture fixtures (8+ scenarios)
- [ ] Build GraphQL query with JSONB extraction
- [ ] Build REST proxy controller
- [ ] Handle enrollment_id filtering
- [ ] Shadow testing & validation
- [ ] Gradual rollout

**Detailed Plan:** See `/project/feasibility_analysis/contractors_by_id_endpoint.md`

---

## Phase 4: Remaining Contractors Endpoints (Weeks 11-14)

### Endpoints in Scope:
- GET `/contractors/search` - 1,772 requests
- GET `/contractors/{contractor_id}/clients` - 621K requests
- GET `/contractors/{contractor_id}/ic_ids` - 5 requests
- GET `/contractors/{contractor_id}/rollup_ids` - 1 request
- GET `/contractors/{contractor_id}/deposit-options` - 2 requests
- GET `/contractors/byclient` - 1 request
- GET `/contractor-guids` - 2 requests
- GET `/mastersub` - 12 requests
- GET `/mastersub/{contractor_id}` - 1 request
- GET `/apicontractors/clients/{client_id}/contractors` - 162 requests

**Approach:** Group by complexity and implement in batches using fixture-driven TDD

**Estimate:** 2-3 weeks for all remaining contractors endpoints

---

## Phase 5: Integrations & Webhooks Endpoints (Weeks 15-18)

### Endpoints in Scope:
- GET `/clients/{client_id}/contractors/{contractor_id}/documents` - 767K requests
- GET `/contractors/{contractor_id}/contracts` - 396K requests
- GET `/enrollments/{enrollment_id}` - 49K requests
- POST `/clients/{client_id}/invitations` - 12K requests
- GET `/clients/{client_id}/webhooks` - 1,130 requests
- Others (7 total)

**Approach:** Similar proxy pattern, different target GraphQL servers (Document, Integration, Enrollment)

**Workflow per endpoint:**
1. Capture UAT fixtures
2. Write tests
3. Extend target GraphQL server
4. Implement REST proxy controller
5. Shadow testing
6. Gradual rollout

**Estimate:** 3-4 weeks

---

## Phase 6: Validation & Deprecation (Weeks 19-20)

### Final Validation

**Tasks:**
- [ ] Full regression testing across all migrated endpoints
- [ ] Performance benchmarking (compare to legacy baselines)
- [ ] Data accuracy audit (sample 1000 requests, verify 100% match)
- [ ] Client-specific testing (top 5 clients)
- [ ] Load testing (simulate peak traffic)

### Legacy Deprecation

**Strategy:** Keep legacy APIs running for 30-60 days after full cutover as safety net

**Tasks:**
- [ ] Communicate deprecation timeline to clients
- [ ] Add deprecation warnings to legacy API responses
- [ ] Monitor for any stragglers using legacy endpoints
- [ ] Final cutoff date

---

## Success Metrics

### Performance
- **Latency:** p95 < 200ms (maintain or improve)
- **Throughput:** Support peak loads (current + 50% headroom)
- **Availability:** 99.9% uptime

### Data Quality
- **Completeness:** 100% of active contractors in Party table
- **Accuracy:** < 0.1% discrepancies vs legacy
- **Consistency:** Real-time sync during transition

### Testing
- **Fixture Coverage:** 100% of prioritized endpoints have fixtures
- **Shadow Testing:** 100% response parity in UAT
- **Edge Cases:** All production error scenarios covered

### Business
- **Zero service disruptions** during cutover
- **No client complaints** about data accuracy
- **Reduced operational complexity** (fewer APIs to maintain)

---

## Risk Mitigation

### Risk: ICM Migration Delay
- **Mitigation:** Start with non-ICM endpoints (`/phones`), parallel-track ICM work
- **Contingency:** Phase ICM-dependent endpoints as separate project

### Risk: Performance Regression
- **Mitigation:** Load testing, caching strategy, database indexing
- **Contingency:** Feature flag rollback, fallback to legacy

### Risk: Data Quality Issues
- **Mitigation:** Shadow testing, reconciliation scripts, staged rollout
- **Contingency:** Immediate rollback if discrepancies > 0.1%

### Risk: Authorization Complexity
- **Mitigation:** Early design review, spike with sample clients
- **Contingency:** Simplified scoping model, gradual complexity increase

### Risk: UAT Data Doesn't Reflect Production Edge Cases
- **Mitigation:** Cross-reference with production logs, synthesize edge case fixtures
- **Contingency:** Capture additional fixtures as issues are discovered in production

---

## Resource Requirements

### Team Composition
- **Backend Developers:** 2 FTE (API Factory + GraphQL extensions)
- **Data Engineers:** 1 FTE (ICM migration, reconciliation)
- **QA Engineers:** 1 FTE (testing, validation, fixture capture)
- **DevOps:** 0.5 FTE (deployment, monitoring)
- **Tech Lead:** 0.25 FTE (architecture, code review)

### Timeline
- **Total Duration:** 20 weeks (5 months)
- **Phases:**
  - Weeks 1-2: Foundation & UAT fixture capture
  - Weeks 3-4: Pilot (`/phones`)
  - Weeks 5-10: Core endpoints
  - Weeks 11-14: Remaining contractors
  - Weeks 15-18: Integrations/webhooks
  - Weeks 19-20: Validation & deprecation

### Infrastructure
- **API Factory:** New REST API service (ASP.NET Core or similar)
- **OforceMacroServices:** GraphQL schema extensions
- **PostgreSQL:** Unified database (already exists)
- **Feature Flags:** Flagsmith or similar
- **Monitoring:** Datadog, CloudWatch, or similar
- **UAT Environment:** VPN access, database connections, API credentials

---

## Key Trade-offs

### Pros
- **No production risk:** All testing happens in UAT
- **Full control over test scenarios:** Manual fixture creation allows edge case coverage
- **Incremental validation:** Each endpoint tested before production
- **Fallback safety net:** Feature flags + legacy API fallback
- **Production log analysis:** Guides which scenarios to test

### Cons
- **More manual work:** Creating fixtures requires test scenario design
- **UAT data limitations:** May not reflect all production edge cases
- **Need to synthesize patterns:** Production logs → UAT test scenarios
- **Longer setup time:** UAT environment access, fixture tooling

---

## Next Steps

### Week 1: Resolve Blockers & Foundation
1. **Kick off ICM data migration** (Data Engineering)
2. **Make architecture decisions** (phone extensions, authorization)
3. **Get stakeholder buy-in**
4. **Set up UAT environment access** (VPN, database connections, API credentials)
5. **Initialize API Factory project**

### Week 1-2: Build Tooling & Capture First Fixtures
1. **Build fixture capture tooling** (integration test harness)
2. **Extend GraphQL schema** (Party queries, PartyContact)
3. **Capture first fixtures** for `/contractors/{id}/phones`
4. **Write first test** with captured fixture
5. **Implement first GraphQL query** in OforceMacroServices

### Week 3: Start Pilot Migration
1. **Implement REST proxy controller** for `/phones`
2. **Run shadow testing** in UAT
3. **Fix any mismatches**
4. **Deploy to production** (10% rollout)
5. **Monitor and validate**

### Week 4-20: Iterate & Scale
1. **Follow phased plan** (Phases 3-6)
2. **Repeat fixture-driven TDD workflow** for each endpoint
3. **Monitor, learn, adjust**
4. **Gradually increase scope**

---

## Appendices

### A. Detailed Feasibility Analyses
- `/project/feasibility_analysis/FEASIBILITY_SUMMARY.md` - Executive summary
- `/project/feasibility_analysis/contractors_endpoint.md` - GET /contractors
- `/project/feasibility_analysis/contractors_by_id_endpoint.md` - GET /contractors/{id}
- `/project/feasibility_analysis/contractor_phones_endpoint.md` - GET /contractors/{id}/phones

### B. Schema References
- `/project/feasibility_analysis/TARGET_SCHEMA_REFERENCE.md` - OforceMacroServices schema
- `/project/feasibility_analysis/ENDPOINT_CATEGORIZATION.md` - Endpoint mapping by source API
- `/project/PARTY_SCHEMA_FINDINGS.md` - Party schema analysis
- `/project/CONTRACTORS_API_FIELD_MAPPING.md` - Field mapping reference

### C. Migration Endpoints
- `/project/MIGRATION_ENDPOINTS.md` - Full production usage analysis

### D. Meeting Notes
- `/project/meetings/Michael DOyle and Aaron Mathis on high level architecture.vtt` - Architecture discussion transcript

### E. Migration Decisions
- `/project/MIGRATION_APPROACH.md` - Key architectural decisions
