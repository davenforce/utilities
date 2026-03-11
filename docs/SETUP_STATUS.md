# API Factory Setup Status

## ✅ Completed

### Repository & Documentation
- Git repository initialized on `master` branch
- .gitignore configured for secrets, build artifacts, and PII
- Multi-repo context paths configured (`.claude/config.json`)

### Migration Strategy
- **project/MIGRATION_STRATEGY.md**: Complete UAT-based migration plan
  - Phase 1: Capture fixtures from UAT integration tests
  - Phase 2: TDD new unified API with fixtures
  - Phase 3: Shadow testing against UAT
  - Phase 4: Incremental production cutover
  - **Key Change**: No proxy recording (not supported by team)
  - **Approach**: Integration testing against UAT instead

### Endpoint Analysis
- **project/ENDPOINT_ANALYSIS.md**: 478,474 requests analyzed over 29 days
- 37 unique endpoints identified
- Top 5 critical endpoints (79% of traffic) prioritized
- Client traffic breakdown completed:
  - Client A: 59.6% of traffic (concentration risk)
  - Client B: 31.6% of traffic
  - Top 2 clients = 91.2% of all traffic

### OpenAPI Specifications (All Collected ✅)
- **contractors-api.json** (16 KB) ✅ From README.io
- **settlements-api.json** (102 KB) ✅ From README.io
- **integrations-api.json** (75 KB) ✅ From README.io
- **webhooks-api.json** (5.9 KB) ✅ From README.io
- **insurance.json** (3.8 KB) ✅ From README.io
- **Location**: `project/specs/` and `project/resources/openapi_specs/`

### Local Development Environment
- **LOCAL_DEVELOPMENT.md**: Complete Docker setup guide
- Docker Compose configuration with service profiles
- Database containers (MSSQL + PostgreSQL) running successfully
- All development databases created:
  - contractors_dev (MSSQL)
  - settlements_dev (MSSQL + PostgreSQL)
  - integrations_dev (PostgreSQL)
  - webhooks_dev (PostgreSQL)

### Working Local APIs
- ✅ **Settlements API**: Fully functional at http://localhost:5002
  - Environment configured correctly
  - Swagger accessible at `/swagger/Settlements%20API/swagger.json`
  - Tested and validated
- ⏸️ **Contractors API**: Starts but has authentication issues
  - CustomAuthenticationHandler crashes on empty Authorization headers
  - OpenAPI spec available from README.io
- ⏸️ **Integrations/Webhooks APIs**: Docker config ready, not yet tested

### UAT Integration Testing Setup (Documentation)
- **.env.uat.example**: Template for UAT configuration
  - Database connection strings (read-only)
  - API endpoint URLs
  - OAuth configuration
  - Fixture capture settings
- **LOCAL_DEVELOPMENT.md**: UAT testing instructions added

## 🔄 In Progress

### UAT Access Setup
Need to establish connections to UAT environment for integration testing.

**Required:**
- [ ] VPN access to UAT (if required)
- [ ] Database credentials (read-only access)
  - [ ] MSSQL: contractors_uat, settlements_uat
  - [ ] PostgreSQL: integrations_uat, webhooks_uat, settlements_uat
- [ ] OAuth tokens for UAT API authentication
- [ ] AWS credentials for UAT S3 access (settlements)

**Next Steps:**
1. Get UAT credentials from ops/DevOps team
2. Fill in `.env.uat` based on `.env.uat.example`
3. Test connectivity to UAT databases and APIs
4. Validate access to all required services

## ⏸️ Needs Action

### 1. Fixture Capture Tooling (HIGH PRIORITY)
Build the integration test harness for capturing fixtures from UAT.

**Tasks:**
- [ ] Design fixture file format (JSON schema)
- [ ] Build UAT API client (authenticated requests)
- [ ] Implement fixture capture logic:
  - [ ] Request/response recording
  - [ ] Parameterization (extract IDs, dates, etc.)
  - [ ] Database query observation (if possible)
  - [ ] Response validation
- [ ] Create fixture organization structure:
  ```
  tests/fixtures/
    contractors/
      01_get_contractor_by_id.json
      02_contractor_deposit_options.json
      ...
    settlements/
      01_get_settlement_by_id.json
      ...
  ```
- [ ] Build fixture validation tool
- [ ] Document fixture format and usage

**Technology Choices Needed:**
- Test framework: Jest/Mocha (Node.js), pytest (Python), ExUnit (Elixir)?
- Fixture format: JSON, YAML, custom DSL?
- Database query capture: Application Insights? Custom logging?

### 2. Initial Fixture Capture (HIGH PRIORITY)
Start with top Contractors endpoints (settlements OUT OF SCOPE):

- [ ] `/contractor-guids` (28.8% of traffic)
  - [ ] Multiple parameter combinations
  - [ ] Client A scenarios
  - [ ] Error cases (404, 400)
- [ ] `/contractors/{contractor_id}` (12.0% of traffic)
  - [ ] With/without icmClientId filter
  - [ ] Different contractor states
- [ ] `/contractors/{contractor_id}/phones` (8.6% of traffic)
- [ ] `/contractors/{contractor_id}/deposit-options` (8.2% of traffic)

**NOTE:** `/settlements/{settlementId}` (21.4% of traffic) is OUT OF SCOPE - settlements NOT being migrated

**For Each Endpoint:**
- [ ] Identify test scenarios from production logs
- [ ] Run integration tests against UAT
- [ ] Capture request/response fixtures
- [ ] Document business logic observed
- [ ] Note any edge cases or gotchas

### 3. OforceMacroServices Integration (MEDIUM PRIORITY)
Add migrated API endpoints to the existing OforceMacroServices solution.

**Target:** `/Users/johndavenport/Documents/github/OforceMacroServices`

**Decisions Needed:**
- [ ] Which server project to add endpoints to? (check Servers/ directory)
- [ ] Database strategy: Use existing OMS databases or new schemas?
- [ ] Schema design: Map old API data models to OMS unified model
- [ ] Authentication: Integrate with existing OMS auth?
- [ ] Deployment: Follow existing OMS deployment patterns

**Tasks:**
- [ ] Understand OforceMacroServices architecture (already primed ✅)
- [ ] Identify target server project for migrated endpoints
- [ ] Map old schemas to OforceMacroServices data models
- [ ] Set up fixture-based tests in OMS test structure
- [ ] Add first migrated endpoint to OMS
- [ ] Validate against existing OMS patterns

### 4. Expert Skills (Priming) (NICE TO HAVE)
Run `/prime` in source repositories to generate expert skills.

**Repos Needing Priming:**
- [ ] api.contractors (.NET Core 2.1)
- [ ] api.settlements (.NET Core 3.1)
- [ ] webhooks (Elixir/Phoenix)
- [ ] integrations (Elixir/Phoenix)

**Why:** Claude will understand architecture, patterns, and gotchas in each codebase.

**How:** Run `/prime` in each repo directory (5-10 min per repo)

### 5. Local Development Enhancements (OPTIONAL)
- [ ] Add MinIO for S3-compatible storage (settlements API file uploads)
  ```yaml
  minio:
    image: minio/minio:latest
    ports: ["9000:9000", "9001:9001"]
  ```
- [ ] Fix Contractors API authentication issues
  - Patch CustomAuthenticationHandler to handle missing tokens
  - Add swagger configuration to Startup.cs
- [ ] Start and test Integrations API locally
- [ ] Start and test Webhooks API locally
- [ ] Add EventStore container for integrations testing

## Next Immediate Actions (Priority Order)

### 1. Get UAT Access (BLOCKING)
**Owner:** User + DevOps team
**Blockers:** Everything else depends on this
**Actions:**
- Request UAT database read-only credentials
- Request UAT API OAuth tokens
- Set up VPN if required
- Test connectivity

**Success Criteria:**
- Can connect to UAT databases
- Can make authenticated API calls to UAT
- Can observe query logs (optional)

### 2. Build Fixture Capture Tool (BLOCKING)
**Owner:** Claude (with user decisions on framework)
**Dependencies:** UAT access
**Actions:**
- Choose test framework and language
- Design fixture format
- Build integration test harness
- Implement fixture capture logic

**Success Criteria:**
- Can call UAT API with auth
- Can save request/response as fixture
- Fixtures are parameterized and reusable

### 3. Capture First Fixture (UNBLOCKS PHASE 2)
**Owner:** Claude
**Dependencies:** UAT access + capture tool
**Actions:**
- Start with `/contractor-guids` endpoint
- Run integration test against UAT
- Capture 5-10 scenarios (success, errors, edge cases)
- Validate fixture quality

**Success Criteria:**
- Have working fixtures for one endpoint
- Fixtures include all necessary context
- Can replay fixtures in tests

### 4. Map to OforceMacroServices Architecture (PARALLEL WORK)
**Owner:** Claude (with OforceMacroServices expert skills)
**Dependencies:** None (can start now)
**Actions:**
- Explore OforceMacroServices structure (Servers/, Clients/, Shared/)
- Identify where migrated endpoints should live
- Map old API schemas to OMS data models
- Document integration points and transformations
- Review OMS authentication/authorization patterns

**Success Criteria:**
- Clear understanding of OMS architecture
- Target server project identified
- Schema mapping documented
- Integration strategy defined

### 5. Build First Endpoint in OMS (TDD) (PHASE 2 STARTS)
**Owner:** Claude
**Dependencies:** Fixtures captured + OMS architecture mapped
**Actions:**
- Write fixture-based test in OMS test project
- Implement `/contractor-guids` endpoint in OMS
- Map old contractor schema to OMS data models
- Run test until it passes
- Follow OMS patterns and conventions

**Success Criteria:**
- Test passes in OMS test suite
- Response matches UAT fixture
- Follows OMS architecture patterns
- Code review ready

## Open Questions

### Technical Decisions
1. ✅ **Framework for unified API:** .NET (OforceMacroServices)
   - Target: `/Users/johndavenport/Documents/github/OforceMacroServices`
   - Already primed with expert skills

2. **Which OMS server project for migrated endpoints?**
   - Need to explore Servers/ directory in OforceMacroServices
   - Understand existing server boundaries and responsibilities

3. **Database strategy?**
   - Use existing OMS databases?
   - Create new schemas in OMS database?
   - Keep separate databases and federate?

4. **Schema migration approach?**
   - Big bang (migrate all data at once)
   - Lazy migration (migrate on access)
   - Dual-write (write to both old and new)

### Operational Questions
4. **UAT access timeline?**
   - How long to get credentials?
   - Any compliance/security approvals needed?

5. **Testing scope?**
   - How many fixtures per endpoint?
   - Which clients to prioritize for fixture capture?
   - How to handle PII in fixtures?

6. **Deployment strategy?**
   - Where will new API be deployed?
   - How to handle gradual cutover?
   - Rollback plan if issues detected?

### Strategic Questions
7. **Client A coordination?** (59.6% of traffic)
   - Who is this client?
   - Need to coordinate migration with them?
   - Pilot client or last to migrate?

8. **Timeline expectations?**
   - Hard deadline or flexible?
   - Resource allocation (developers, QA, ops)?

9. **Success metrics?**
   - How to measure migration success?
   - Acceptable downtime?
   - Performance requirements?

## Resources & References

### Documentation
- **⚠️ MIGRATION_APPROACH.md**: **CRITICAL** - PARTY schema only, no legacy queries
- **⭐ CONTRACTORS_API_PARTY_FIELD_MAP.md**: **PRACTICAL** - Quick reference for where each REST API field lives in PARTY schema
- **MIGRATION_STRATEGY.md**: Complete migration plan with phases
- **MIGRATION_SCOPE.md**: In/out of scope definition (settlements OUT)
- **MIGRATION_DECISIONS_NEEDED.md**: Comprehensive decision checklist (16 categories)
- **CONTRACTORS_API_FIELD_MAPPING.md**: Detailed field mapping with ETL context (reference)
- **ENDPOINT_ANALYSIS.md**: Traffic analysis and prioritization
- **LOCAL_DEVELOPMENT.md**: Docker environment setup
- **project/specs/README.md**: OpenAPI spec status and usage

### Data
- **project/resources/api_endpoint_usage.csv**: Production usage data
- **project/resources/powerbi_reports_by_client.csv**: Client dependencies
- **project/resources/extraction_patterns_guide 1.md**: ICM/ICP to PARTY transformation patterns
- **project/resources/DEV-Data_Model_Explanation.md**: 17-table PARTY schema design philosophy
- **project/resources/portal_integration_guide.md**: Legacy bridge patterns (party_external_id)
- **project/specs/*.json**: OpenAPI specifications for all APIs

### Environment
- **.env.uat.example**: Template for UAT configuration
- **docker-compose.yml**: Local development services

## Commit History (Recent)

- **3b20895** - Update migration strategy: UAT integration testing instead of proxy recording
- **6e099d6** - Set up local development environment and collect OpenAPI specs
- *(Previous commits omitted for brevity)*

## Key Insights & Risks

### Traffic Concentration Risk ⚠️
- Single client (Client A) = 59.6% of traffic
- Top 2 clients = 91.2% of traffic
- **Risk:** Migration failure for Client A = major production impact
- **Mitigation:** Extensive testing, pilot with lower-risk client first

### Critical Endpoints 🎯
- `/contractor-guids` is heavily overused (28.8% of ALL traffic)
- May indicate inefficient client integration
- **Opportunity:** Optimize during migration (caching, bulk endpoint?)

### Schema Complexity 📊
- 4 different databases (MSSQL x2, PostgreSQL x3)
- Multiple data models to unify
- S3 dependencies in settlements
- **Challenge:** Schema mapping will be non-trivial

### Testing Gap 🧪
- No existing test coverage in old APIs
- Fixtures are our only source of truth
- **Risk:** May miss edge cases not captured in fixtures
- **Mitigation:** Cross-reference with production logs extensively

## Summary

**Where We Are:**
- ✅ Local dev environment working
- ✅ All OpenAPI specs collected
- ✅ Migration strategy updated (UAT-based)
- ✅ Target identified: OforceMacroServices (GraphQL API)
- ✅ Architecture understood: PARTY schema (NO legacy queries)
- ✅ **SCOPE DEFINED:** Contractors API only (settlements OUT OF SCOPE)
- ✅ **FIELD MAPPING COMPLETE:** Confirmed structure from actual OMS codebase
- ✅ **OMS CODEBASE EXPLORED:** Entity definitions, party_relationship patterns confirmed
- ✅ **DATA TEAM FEEDBACK:** Rollup gone, party_relationship authoritative, NO SSN joins
- ⏸️ Waiting for UAT access + party_attributes typed interfaces

**What's Blocking:**
1. 🔴 **DATA MIGRATION STATUS (CRITICAL):** Is PARTY schema fully populated?
   - Are all contractors from TBL_ICS migrated to `party` table?
   - Are all addresses, contacts, contracts, relationships migrated?
   - Are all legacy IDs mapped in `xwalk_bridge`?
   - Are master/sub relationships in `party_relationship` table?
   - **REST API CANNOT be implemented until data migration is 100% complete**
   - **NO fallback to legacy databases - PARTY schema is the only source**
2. ✅ **Field mapping:** ✅ COMPLETE with confirmed structure from OMS codebase
3. ✅ **Query strategy:** ✅ PARTY schema only, party_relationship authoritative, NO SSN joins
4. ⚠️ **party_attributes typed interfaces:** Need C# classes that define JSONB structure
   - Where are the typed interfaces for party_attributes JSON?
   - Exact JSON paths for `master_info` and `sub_info` blocks?
5. ⚠️ **contract_details JSONB:** What goes in this field?
   - insured_id? payroll_frequency? Other fields?
   - Data team confirmed locations NOT in contract_details
6. 🔴 **PII (SSN):** Confirm it's last 4 only (blocks `/contractor-guids` endpoint)
7. UAT database credentials (PARTY schema access)
8. UAT API OAuth tokens

**Next Critical Path:**
1. ✅ Create field mapping draft → 2. **User reviews with data team** → 3. Get UAT access → 4. Capture fixtures → 5. Build first endpoint with bridge

**Estimated Timeline:**
- UAT access: 1-2 weeks (depends on ops/security)
- Capture tooling: 1-2 weeks
- First endpoint fixtures: 3-5 days
- First endpoint TDD: 1 week
- Full Phase 1 (all endpoints): 4-8 weeks
- Full Phase 2 (build new API): 8-16 weeks
- Full Phase 3 (shadow testing): 4-8 weeks
- Full Phase 4 (cutover): 4-8 weeks

**Total:** 5-9 months from UAT access to full cutover

**Risks:**
- UAT access delays
- Schema migration complexity
- Client coordination (especially Client A)
- Performance issues in new API
- Edge cases not captured in fixtures
