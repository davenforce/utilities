# API Factory Migration Strategy - Updated

**Last Updated:** 2026-03-05
**Status:** Feasibility Analysis Complete - Ready for Implementation Planning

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

### Key Changes from Original Strategy

| Original Plan | Updated Plan |
|---------------|--------------|
| UAT fixture capture | ✅ Keep - still valid approach |
| TDD with fixtures | ✅ Keep - still valid |
| Shadow testing in UAT | ✅ Keep - still valid |
| Incremental production cutover | ✅ Keep - with feature flags |
| **NEW:** REST → GraphQL proxy pattern | ✅ Added based on architecture meeting |
| **NEW:** ICM data migration blocker | ✅ Critical path identified |
| **NEW:** Party-centric unified schema | ✅ Detailed schema mapping complete |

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

## Phase 1: Foundation (Weeks 1-2)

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

### 1.2 Set Up UAT Integration Testing

**Goal:** Establish fixture capture from UAT APIs

**Tasks:**
- [ ] Get VPN access to UAT environment
- [ ] Set up read-only UAT database connections
- [ ] Configure UAT API credentials (OAuth tokens)
- [ ] Build integration test harness
- [ ] Capture first fixture (choose simple endpoint)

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
✅ **Establishes patterns** - REST proxy, GraphQL queries, testing, rollout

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

### 2.2 GraphQL Query Implementation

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

### 2.3 REST Proxy Controller Implementation

**Tasks:**
- [ ] Create `ContractorsController` in API Factory
- [ ] Implement `GET /contractors/{contractor_id}/phones`
- [ ] Call GraphQL `GetPartyPhones` query
- [ ] Transform GraphQL response to legacy shape
- [ ] Add feature flag check
- [ ] Add fallback to legacy API
- [ ] Add unit tests
- [ ] Add integration tests with fixtures

**C# Example:**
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

### 2.4 Testing & Validation

**Tasks:**
- [ ] Unit tests for transformation logic
- [ ] Integration tests with UAT fixtures
- [ ] Load testing (target: handle 824K requests/month)
- [ ] Shadow testing (compare new vs old responses)
- [ ] Performance testing (p95 < 200ms)

**Owner:** QA + Backend
**Estimate:** 2 days

### 2.5 Rollout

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

**Owner:** DevOps + Backend
**Estimate:** 1 week (hands-off monitoring)

---

## Phase 3: Core Contractor Endpoints (Weeks 5-10)

### 3.1 GET `/contractors` - List Contractors (Weeks 5-7)

**Prerequisites:**
- ✅ ICM data migration complete
- ✅ Authorization mapping defined
- ✅ `/phones` endpoint validated

**Complexity:** MEDIUM
**Effort:** 13.5-23.5 days
**Priority:** HIGH

**Tasks:**
- [ ] Extend GraphQL schema (date filters, pagination)
- [ ] Build REST proxy controller
- [ ] Transform responses (35 fields)
- [ ] Testing & validation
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

**Tasks:**
- [ ] Build GraphQL query with JSONB extraction
- [ ] Build REST proxy controller
- [ ] Handle enrollment_id filtering
- [ ] Testing & validation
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

**Approach:** Group by complexity and implement in batches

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

---

## Resource Requirements

### Team Composition
- **Backend Developers:** 2 FTE (API Factory + GraphQL extensions)
- **Data Engineers:** 1 FTE (ICM migration, reconciliation)
- **QA Engineers:** 1 FTE (testing, validation)
- **DevOps:** 0.5 FTE (deployment, monitoring)
- **Tech Lead:** 0.25 FTE (architecture, code review)

### Timeline
- **Total Duration:** 20 weeks (5 months)
- **Phases:**
  - Weeks 1-2: Foundation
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

---

## Next Steps

1. **Resolve Blockers (Week 1)**
   - Kick off ICM data migration (Data Engineering)
   - Make architecture decisions (extensions, authorization)
   - Get stakeholder buy-in

2. **Set Up Foundation (Week 1-2)**
   - Create API Factory project
   - Set up UAT testing harness
   - Extend GraphQL schema

3. **Start Pilot Migration (Week 3)**
   - Begin `/contractors/{id}/phones` implementation
   - First end-to-end validation

4. **Iterate & Scale (Weeks 4-20)**
   - Follow phased plan
   - Monitor, learn, adjust
   - Gradually increase scope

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

### C. Migration Endpoints
- `/project/MIGRATION_ENDPOINTS.md` - Full production usage analysis

### D. Meeting Notes
- `/project/meetings/Michael DOyle and Aaron Mathis on high level architecture.vtt` - Architecture discussion transcript
