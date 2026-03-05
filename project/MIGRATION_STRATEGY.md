# API Migration Strategy

**UAT Integration Testing → Build → Verify → Ship**

A phased approach to safe, test-driven API migration without production proxy access.

---

## The Problem

Migrating multiple API repositories (Contractors, Settlements, Integrations, Webhooks) to a unified backend with new schemas — **without breaking production**.

### Core Challenges

- No existing test coverage to validate parity
- Multiple services with internal boundary calls (DB, S3, downstream services)
- Clients need to be cut over incrementally
- Risk of subtle regressions in business logic
- **Cannot install proxy in production** to record traffic

### The Revised Strategy

**① UAT Integration Tests** → **② TDD New API** → **③ Shadow Comparison** → **④ Incremental Cutover**

---

## Phase 1 — UAT Integration Testing & Fixture Capture

Since we can't proxy production traffic, we'll **capture fixtures from UAT** by running integration tests against the live UAT APIs.

### Approach

1. **Set up UAT database access** (read-only connection to UAT databases)
2. **Run integration tests against UAT APIs** to capture real request/response patterns
3. **Generate parameterized fixtures** from UAT test results
4. **Cross-reference with production usage logs** to prioritize critical endpoints

### What Gets Captured

- **HTTP layer:** request/response pairs from UAT APIs (headers, body, status)
- **Database queries:** actual queries fired and result sets (from UAT DB observation)
- **Edge cases:** identified from production logs (client-specific behaviors, error cases)
- **Business scenarios:** end-to-end workflows (create contractor → add deposit option → settlement)

### Output

A **fixture library** sourced from UAT that becomes the test suite for building the new API.

```
fixtures/
  contractors/
    01_get_contractor_by_id.json
    02_get_contractor_deposit_options.json
    03_update_contractor_external_id.json
  settlements/
    01_get_settlement_by_id.json
    02_list_disbursements.json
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

### UAT Environment Setup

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

**Test harness** will:
1. Call UAT API endpoints with various scenarios
2. Observe database queries (if possible via logging/profiling)
3. Capture responses
4. Save as parameterized fixtures

### Prioritization

Use production usage analysis (see `project/ENDPOINT_ANALYSIS.md`) to prioritize:

**Top 5 endpoints = 79% of traffic:**
1. `/contractor-guids` — 138K requests/month
2. `/settlements/{settlementId}` — 103K requests/month
3. `/contractors/{contractor_id}` — 57K requests/month
4. `/contractors/{contractor_id}/phones` — 41K requests/month
5. `/contractors/{contractor_id}/deposit-options` — 39K requests/month

Start with these, capture fixtures for all major clients (especially Client A = 60% of traffic).

---

## Phase 2 — TDD Migration to OforceMacroServices

Migrate endpoints into **OforceMacroServices** using **fixture-driven TDD**.

**Target Repository:** `/Users/johndavenport/Documents/github/OforceMacroServices`

### Design Goals

- **Fixture-driven:** inputs and expected outputs from Phase 1 UAT captures
- **Unit-testable:** fast controller tests, mocked dependencies
- **Schema migration:** map old data structures to OforceMacroServices data models
- **Incremental:** implement endpoint by endpoint
- **Follow OMS patterns:** use existing architecture, conventions, and standards

### Development Workflow

```
1. Pick fixture from Phase 1 (e.g., "get contractor by ID")
   │
   ▼
2. Identify target server project in OforceMacroServices
   │
   ▼
3. Write test in OMS test project: GET("/contractors/abc-123") → expect(fixture.response)
   │
   ▼
4. Test FAILS (endpoint doesn't exist yet)
   │
   ▼
5. Implement controller/handler in OMS following existing patterns
   │
   ▼
6. Map old schema to OMS data models
   │
   ▼
7. Test PASSES → endpoint ready for Phase 3
```

### Test Structure

```csharp
// Tests/Integration/ContractorsTests.cs (in OforceMacroServices)

[Fact]
public async Task GetContractorById_ReturnsExpectedResponse()
{
    // Arrange
    var fixture = LoadFixture("contractors/01_get_contractor_by_id.json");
    var client = _factory.CreateClient();

    // Act
    var response = await client.GetAsync(
        fixture.Request.Path,
        headers: fixture.Request.Headers
    );

    // Assert
    Assert.Equal(fixture.Response.Status, response.StatusCode);
    var content = await response.Content.ReadAsStringAsync();
    Assert.Equal(fixture.Response.Body, content);
}
```

### Schema Mapping

Document how old schemas map to OforceMacroServices data models:

```
OLD (Contractors API):
  contractors.of_id           → OMS.Contractors.LegacyOfId
  contractors.company_name    → OMS.Contractors.BusinessName
  contractors.insured_id      → OMS.Insurance.InsuredId

OLD (Settlements API):
  settlements.contractor_id   → OMS.Contractors.Id
  settlements.client_id       → OMS.Clients.Id

OLD (Integrations API):
  integrations.event_id       → OMS.Events.Id
  integrations.subscription   → OMS.Webhooks.Subscription
```

**Key Considerations:**
- Follow existing OMS naming conventions
- Use OMS data access patterns (repositories, queries)
- Leverage OMS shared components where possible
- Maintain compatibility with existing OMS clients

Keep migration notes for each endpoint explaining business logic preserved.

---

## Phase 3 — Shadow Testing Against UAT

Once an endpoint passes tests, **shadow-run it against live UAT traffic** to validate parity.

### How It Works

Since we can't proxy production, we'll set up a **shadow testing harness in UAT**:

1. **Replay UAT traffic** through both old and new APIs
2. **Compare responses** and flag differences
3. **Feed mismatches back as failing tests** in Phase 2
4. **Iterate until responses match**

### Shadow Test Setup

```python
# shadow_test_runner.py

def shadow_test_endpoint(fixture):
    # Call OLD UAT API
    old_response = requests.get(
        f"{UAT_OLD_API}{fixture.request.path}",
        params=fixture.request.params,
        headers=fixture.request.headers
    )

    # Call NEW API (pointing at UAT databases)
    new_response = new_api.get(
        fixture.request.path,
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

### Validation Criteria

An endpoint is **ready for production** when:
- ✅ All fixture tests pass
- ✅ Shadow testing shows 100% response parity with UAT
- ✅ No database query regressions (performance, correctness)
- ✅ All edge cases from production logs tested

---

## Phase 4 — Incremental Production Cutover

Roll out the new API incrementally, client by client.

### Cutover Strategy

**Option A: API Gateway Routing (if available)**
```
API Gateway:
  - Route Client A → new unified API
  - Route Client B → old APIs
  - Route Client C → old APIs
  ...
```

**Option B: DNS/Load Balancer**
```
Split traffic at DNS level:
  contractors-api.oforce.com → new unified API (10% of clients)
  contractors-api.oforce.com → old contractors API (90% of clients)
```

**Option C: Client-by-Client Migration**
```
1. Migrate Client A (lowest risk) to new API endpoints
2. Monitor for 1 week
3. If stable, migrate Client B
4. Repeat until all clients migrated
```

### Rollback Plan

Keep old APIs running for **1-2 months** after full cutover as a safety net.

```
If critical issue detected:
  1. Route affected clients back to old API
  2. Debug and fix in new API
  3. Re-validate with shadow testing
  4. Re-cutover when fixed
```

### Monitoring

Track these metrics during cutover:
- **Error rate** (old API vs new API)
- **Latency** (p50, p95, p99)
- **Client-specific issues** (Group by Cognito client ID)
- **Database query performance**

Alert on:
- Error rate > 0.5% (old API baseline)
- Latency p95 > 2x old API
- Any client experiencing >10 errors/hour

---

## Implementation Plan

### Setup (Week 1-2)

1. **Set up UAT access**
   - [ ] Get VPN access to UAT environment
   - [ ] Set up read-only database connections to UAT databases
   - [ ] Configure UAT API credentials (OAuth tokens)
   - [ ] Test connectivity from local development environment

2. **Build fixture capture tooling**
   - [ ] Integration test harness for calling UAT APIs
   - [ ] Response capture and parameterization logic
   - [ ] Fixture file format and organization
   - [ ] Cross-reference with production usage logs

3. **Understand OforceMacroServices architecture**
   - [x] Target identified: OforceMacroServices (already primed ✅)
   - [ ] Map OMS server project structure (Servers/, Clients/, Shared/)
   - [ ] Identify target server for migrated endpoints
   - [ ] Understand OMS data access patterns
   - [ ] Review OMS test framework and fixture support
   - [ ] Document OMS authentication/authorization approach

### Phase 1: Fixture Capture (Week 3-4)

1. **Capture top 5 critical endpoints** (79% of traffic)
   - [ ] `/contractor-guids` fixtures (multiple scenarios)
   - [ ] `/settlements/{id}` fixtures
   - [ ] `/contractors/{id}` fixtures
   - [ ] `/contractors/{id}/phones` fixtures
   - [ ] `/contractors/{id}/deposit-options` fixtures

2. **Capture edge cases from production logs**
   - [ ] Client A specific behaviors (60% of traffic)
   - [ ] Error cases (400, 404, 500 responses)
   - [ ] Query parameter combinations
   - [ ] Authentication edge cases

3. **Document business logic**
   - [ ] Database query patterns
   - [ ] S3 interactions
   - [ ] Downstream service calls
   - [ ] Data transformation rules

### Phase 2: Migrate to OforceMacroServices (Week 5-12)

1. **Map OMS architecture** (identify target server project)
2. **Implement top 5 endpoints in OMS** (TDD with fixtures)
   - Map old schemas to OMS data models
   - Follow OMS patterns and conventions
3. **Implement remaining Contractors endpoints** (11 total)
4. **Implement Settlements endpoints in OMS**
5. **Implement Integrations/Webhooks endpoints in OMS**
6. **Database migration scripts** (old schemas → OMS schemas)

### Phase 3: Shadow Testing (Week 13-16)

1. **Shadow test top 5 endpoints** against UAT
2. **Fix any mismatches** (iterate back to Phase 2)
3. **Validate performance** (database queries, latency)
4. **Security audit** (authentication, authorization, PII handling)

### Phase 4: Production Cutover (Week 17+)

1. **Deploy new API to staging**
2. **Cutover test client** (internal testing)
3. **Cutover Client with lowest risk**
4. **Monitor for 1 week**
5. **Cutover remaining clients** (one per week)

---

## Key Differences from Original Plan

| Original Plan | Revised Plan |
|---------------|--------------|
| Proxy recording in production | Integration tests against UAT |
| Real-time traffic capture | Fixture capture from UAT API calls |
| Canary with live proxy | Shadow testing with UAT replay |
| Automatic fixture generation | Manual test scenario creation |

### Why This Works

- **No production risk:** All testing happens in UAT
- **Comprehensive fixtures:** Can test edge cases manually
- **Production log analysis:** Guides which scenarios to test
- **Same validation approach:** Shadow testing ensures parity

### Trade-offs

**Pros:**
- No production infrastructure changes needed
- Full control over test scenarios
- Can iterate quickly in UAT

**Cons:**
- More manual work to create fixtures
- UAT data may not reflect all production edge cases
- Need to synthesize production log patterns into UAT tests

---

## Success Criteria

The migration is **complete** when:

✅ All fixtures pass (100% test coverage of prioritized endpoints)
✅ Shadow testing shows response parity with UAT
✅ Performance equals or exceeds old APIs
✅ All clients migrated to new API
✅ Old APIs deprecated and shut down
✅ Documentation complete (API guide, migration notes, runbooks)

---

## Next Steps

1. **Set up UAT environment access** (VPN, database connections, API credentials)
2. **Build fixture capture tooling** (integration test harness)
3. **Capture first fixture** for `/contractor-guids` endpoint
4. **Write first test** for new unified API
5. **Implement first endpoint** (TDD)
6. **Validate with shadow testing**
7. **Repeat for remaining endpoints**
