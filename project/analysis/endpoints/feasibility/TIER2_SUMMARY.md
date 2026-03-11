# Tier 2 Endpoints Feasibility Summary

**Generated:** 2026-03-05
**Status:** Tier 2 Analysis Complete

---

## Executive Summary

Completed feasibility analysis for **3 high-priority Tier 2 endpoints** handling 1.78M requests/month (39% of migrating traffic).

### Overall Assessment

| Endpoint | Requests/Month | Complexity | Effort | Status | Priority |
|----------|----------------|------------|--------|--------|----------|
| `/clients/{client_id}/contractors/{contractor_id}/documents` | 767K | MEDIUM-HIGH | 6-8 days | GO | HIGH |
| `/contractors/{contractor_id}/contracts` | 396K | LOW | 5-6 days | READY | HIGH |
| `/contractors/{contractor_id}/clients` | 621K | MEDIUM-HIGH | 7 days | GO | MEDIUM |

**Total Effort Estimate:** 18-21 developer days (3.5-4 weeks with 1 FTE)

**Good News:** All three endpoints are **feasible** with manageable complexity. No critical blockers identified.

---

## 1. GET `/clients/{client_id}/contractors/{contractor_id}/documents` (767K requests)

### Current State
- **Source API:** Integrations (Elixir/Phoenix)
- **Clients:** Diakon Logistics (738K), AIT Home Delivery (28K)
- **Response:** 30+ document fields including metadata, approval status, dates
- **Flow:** contractor GUID → ICM user IDs → documents → filter by client

### Target Architecture
- **GraphQL Query:** `IcDocuments()` exists but lacks contractor filtering
- **Entity:** Document with polymorphic ownership (Party/Enrollment)
- **View:** `vw_IcDocumentsAll` available as fallback

### Complexity: MEDIUM-HIGH (7/10)

**Challenges:**
1. Multi-step ID resolution (contractor GUID → party ID → documents)
2. Client association stored in JSONB array (no join table)
3. Heavy JSONB querying for filtering
4. 30+ fields with many in JSONB `document_details`

### Recommended Approach: Pragmatic Hybrid

**Phase 1 (Quick Win):** Query `vw_IcDocumentsAll` view directly
- Lowest risk, fastest implementation
- Proven infrastructure
- Effort: 6-8 days

**Phase 2 (Optimization):** Add materialized view + indexes
- Performance tuning
- Monitoring

**Phase 3 (Future):** Full GraphQL migration
- Complete Document table migration
- Consider schema enhancement (document_client join table)
- New GraphQL query

### Effort Breakdown
- **View Approach:** 6-8 days
  - REST proxy: 2 days
  - ID resolution logic: 1 day
  - Response transformation: 1 day
  - Testing: 2 days
  - Rollout: 1 day

- **GraphQL Approach:** 9-11 days (future enhancement)

### Risks
- 🟡 **MEDIUM:** Performance (JSONB queries at 767K req/month)
  - *Mitigation:* GIN indexes, materialized views, caching
- 🟡 **MEDIUM:** Complex ID resolution chain
  - *Mitigation:* Add ICM IDs to party_attributes
- 🟢 **LOW:** Two clients only (focused testing)

### Priority: HIGH
- 767K requests (second highest in Tier 2)
- Two active clients
- Clear migration path
- Can start with view approach

---

## 2. GET `/contractors/{contractor_id}/contracts` (396K requests)

### Current State
- **Source API:** Integrations (Elixir/Phoenix)
- **Clients:** LaserShip (98%), Ryder Last Mile (1%), American Expediting (1%)
- **Response:** 12 fields (id, contractor_guid, client_id, roles, status, etc.)
- **Flow:** Query contracts by contractor_guid with optional filters

### Target Architecture
- **GraphQL Query:** `GetContracts()` **already exists** ✅
- **Entity:** Contract with ContractResponseModel
- **Authorization:** "ReadContractors" policy
- **Feature Flag:** `OmsENG23047ContractsQueryBe` ready
- **Pagination:** Max 200 per page

### Complexity: LOW ✅ (4/10)

**Why Low Complexity:**
1. ✅ GraphQL query already implemented
2. ✅ 11/12 fields map directly (92% coverage)
3. ✅ Same data source
4. ✅ Authorization model in place
5. ✅ Feature flag available

**Minor Challenges:**
1. ID conversion (contractor_guid vs ofId) - needs GraphQL filter extension
2. Roles field transformation (array vs single enum)
3. Pagination behavior change

### Recommended Approach: Direct GraphQL Proxy

**Implementation:**
1. Extend GraphQL query with `contractorGuid` filter (1 day)
2. Create REST proxy controller (1 day)
3. Handle pagination (fetch all pages) (0.5 days)
4. Transform response shape (0.5 days)
5. Testing (2 days)

### Effort: 5-6 days
- GraphQL extension: 1 day
- REST proxy: 1 day
- Response transformation: 0.5 days
- Testing: 2 days
- Rollout: 1 day

### Risks
- 🟡 **MEDIUM:** ID conversion needs GraphQL extension
  - *Mitigation:* Add contractorGuid filter or maintain lookup
- 🟢 **LOW:** Roles field design (verify if still multi-value)
- 🟢 **LOW:** Three stable clients, predictable usage

### Priority: HIGH
- 396K requests
- Excellent starting point (GraphQL exists)
- Quick win after `/phones` pilot
- **Recommended for Phase 2 (Week 3-4)**

---

## 3. GET `/contractors/{contractor_id}/clients` (621K requests)

### Current State
- **Source API:** api.contractors (C#)
- **Clients:** Zayzoon ONLY (621K requests)
- **Authorization:** OAuth whitelisted to 11 specific client IDs
- **Response:** Client list with payroll, contract dates, status
- **Flow:** Query Settlement tbl_ICS + tbl_CLIENTS

### Target Architecture
- **GraphQL Query:** `GetContracts()` can be leveraged
- **Database View:** Requires `vw_Contract` extension with 5 new fields
- **New Fields Needed:**
  - StmClientId (Settlement client ID)
  - PayrollFrequency (Weekly/Biweekly/etc.)
  - TerminationDate
  - ExpectedTerminationDate
  - IcmClientId

### Complexity: MEDIUM-HIGH (6/10)

**Challenges:**
1. Database view extension (requires DBA review)
2. Settlement + ICM data JOINs
3. OAuth whitelisting implementation
4. Single client dependency (Zayzoon)
5. Enum mapping (PayrollFrequency, IcStatus)

### Recommended Approach: View Extension

**Implementation:**
1. Extend `vw_Contract` with 5 Settlement-specific fields
2. Update GraphQL query to include new fields
3. Create REST proxy with OAuth validation
4. Implement transformation logic

**Alternative:** Direct Settlement query (faster but maintains tech debt)

### Effort: 7 days (2-3 weeks with testing)
- View extension: 1 day
- EF Core updates: 0.5 days
- GraphQL updates: 0.5 days
- REST proxy: 0.5 days
- OAuth implementation: 0.5 days
- Transformation: 0.5 days
- Testing: 2 days
- Performance testing: 0.5 days
- Zayzoon coordination: 1 day

### Risks
- 🔴 **HIGH:** View performance (additional JOINs)
  - *Mitigation:* Index optimization, query tuning
  - *Fallback:* Direct Settlement query approach
- 🟡 **MEDIUM:** Single client dependency (high coordination)
  - *Mitigation:* Early Zayzoon engagement, dedicated UAT
- 🟡 **MEDIUM:** OAuth whitelist management
  - *Mitigation:* Configuration-based approach

### Priority: MEDIUM
- 621K requests (high volume)
- Single client simplifies coordination
- More complex than contracts endpoint
- **Recommended for Phase 3 (after core endpoints validated)**

---

## Comparative Analysis

### Easiest to Hardest
1. **`/contractors/{id}/contracts`** (LOW) - GraphQL exists, 5-6 days ✅
2. **`/clients/{client_id}/contractors/{contractor_id}/documents`** (MED-HIGH) - View fallback, 6-8 days
3. **`/contractors/{id}/clients`** (MED-HIGH) - View extension, 7 days

### Highest to Lowest Traffic
1. **Documents** - 767K requests
2. **Clients** - 621K requests
3. **Contracts** - 396K requests

### Recommended Migration Order
1. **Start with `/contracts`** (LOW complexity, quick win)
2. **Then `/documents`** (HIGH traffic, proven approach)
3. **Finally `/clients`** (requires view changes, single client)

---

## Combined Effort Summary

### Total Development Time
- **Best Case:** 18 days (3.6 weeks with 1 FTE)
- **Realistic:** 21 days (4.2 weeks with 1 FTE)
- **With Testing:** 25-27 days (5-5.5 weeks with 1 FTE)

### Phased Rollout Timeline

**Phase 2: Contracts Endpoint (Week 5-6)**
- 5-6 days development
- Leverage existing GraphQL
- Quick validation

**Phase 3: Documents Endpoint (Week 7-8)**
- 6-8 days development
- View-based approach
- High traffic validation

**Phase 4: Clients Endpoint (Week 9-10)**
- 7 days development
- View extension + OAuth
- Zayzoon-specific testing

---

## Key Insights

### Positive Findings
1. ✅ **No critical blockers** identified (unlike Tier 1's ICM dependency)
2. ✅ **Existing GraphQL infrastructure** covers 2/3 endpoints
3. ✅ **Pragmatic view-based approaches** available as fallbacks
4. ✅ **Limited client base** (2-3 clients per endpoint) simplifies testing

### Challenges
1. ⚠️ **View extensions needed** for some endpoints (DBA coordination)
2. ⚠️ **OAuth whitelisting** adds auth complexity
3. ⚠️ **JSONB querying performance** needs monitoring
4. ⚠️ **ID resolution chains** require careful mapping

### Strategic Recommendations
1. **Start with LOW complexity** (`/contracts`) to build momentum
2. **Use view queries pragmatically** when GraphQL gaps exist
3. **Monitor performance closely** for JSONB-heavy queries
4. **Engage client early** (especially Zayzoon for `/clients`)
5. **Plan view optimizations** after initial migrations

---

## Success Metrics

### Performance
- **Latency:** p95 < 300ms (slightly higher tolerance than Tier 1)
- **Throughput:** Support 1.78M requests/month combined
- **Database:** Query time < 500ms p95

### Data Quality
- **Accuracy:** <0.1% discrepancies vs legacy
- **Completeness:** 100% field coverage
- **Client satisfaction:** Zero complaints

### Business
- **Smooth rollout:** No service disruptions
- **Client approval:** Zayzoon, Diakon, LaserShip sign-off
- **Timeline:** On schedule with phased plan

---

## Risk Matrix

| Risk Category | Likelihood | Impact | Mitigation |
|---------------|-----------|--------|------------|
| View performance | Medium | High | Index optimization, caching |
| OAuth implementation | Low | Medium | Config-based, early testing |
| JSONB query performance | Medium | Medium | GIN indexes, monitoring |
| ID resolution errors | Low | High | Comprehensive mapping validation |
| Client coordination | Low | Medium | Early engagement, dedicated UAT |
| Pagination behavior | Low | Low | Clear documentation, testing |

---

## Next Steps

1. **Review and prioritize** these findings with team
2. **Start with `/contracts`** endpoint (lowest complexity)
3. **Plan view extensions** with DBA for `/clients`
4. **Design ID resolution strategy** for `/documents`
5. **Set up OAuth infrastructure** for whitelisted endpoints
6. **Create test fixtures** for all three endpoints
7. **Coordinate with clients** (Zayzoon, Diakon, LaserShip)

---

## Detailed Documents

Full feasibility analyses available at:
- `/clients/{client_id}/contractors/{contractor_id}/documents` - `project/feasibility_analysis/client_contractor_documents_endpoint.md`
- `/contractors/{contractor_id}/contracts` - `project/feasibility_analysis/contractor_contracts_endpoint.md`
- `/contractors/{contractor_id}/clients` - `project/feasibility_analysis/contractor_clients_endpoint.md`
