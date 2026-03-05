# API Factory Setup Status

## ✅ Completed

### Repository Initialization
- Git repository initialized on `master` branch
- Initial commit with project structure
- .gitignore configured for secrets, build artifacts, and PII

### Project Documentation
- **README.md**: Migration strategy overview, source repo links, client analysis
- **project/SCOPE.md**: Goals, success criteria, constraints, risks
- **project/MIGRATION_PLAN.md**: Phased approach, milestones, open questions
- **project/ENDPOINT_ANALYSIS.md**: Usage analysis with prioritization matrix (318 lines)
  - 478,474 requests analyzed over 29 days
  - 37 unique endpoints identified
  - Top 20 prioritized by traffic + client count
  - Client traffic breakdown and recommendations
- **project/init_tech_slides.md**: Record → Build → Verify strategy (211 lines)
- **project/init_ops_slides.md**: Operational slides (1 line, needs content)

### Configuration
- **.claude/config.json**: Multi-repo context paths configured
  - api.contractors
  - api.settlements
  - webhooks
  - integrations
  - oforce
  - OforceMacroServices

### Data Analysis Resources
- **cognitoclientref.csv**: 15+ clients with API keys and contacts
- **powerbi_reports.csv**: 923 PowerBI reports using these APIs
- **log-count-by-cognitoclientid-*.csv**: Usage analytics (analyzed ✅)
- **x-api-key-by-url-path-*.csv**: Endpoint usage timeseries (4,333 entries)
- **Beta Client Analysis HTML**: Strategic recommendations

### Endpoint Analysis Complete
- ✅ 37 unique endpoints identified
- ✅ Top 5 critical endpoints (79% of traffic):
  1. `/contractor-guids` - 138,008 requests (28.8%)
  2. `/settlements/{settlementId}` - 102,599 requests (21.4%)
  3. `/contractors/{contractor_id}` - 57,428 requests (12.0%)
  4. `/contractors/{contractor_id}/phones` - 41,017 requests (8.6%)
  5. `/contractors/{contractor_id}/deposit-options` - 39,113 requests (8.2%)
- ✅ Client distribution mapped (Client A: 59.6%, Client B: 31.6%)

## 🔄 In Progress

None currently - waiting for direction on next priorities.

## ⏸️ Blocked / Needs Action

### OpenAPI Specs
- [x] **integrations-api.json** - 126 KB, Phoenix Swagger (Elixir) ✅
- [x] **webhooks-api.json** - 5.9 KB, Phoenix Swagger (Elixir) ✅
- [ ] **contractors-api.json** - ⏸️ BLOCKED: Build fails due to security vulnerabilities in old packages
  - **OPTIONS**: Runtime extraction (run API locally or fetch from UAT)
  - **URL**: `http://localhost:5000/swagger/v1/swagger.json` (local)
- [ ] **settlements-api.json** - ⏸️ BLOCKED: Build partially succeeds but test project fails
  - **OPTIONS**: Runtime extraction (similar to contractors)
- [ ] **insurance-api.json** - Not yet investigated
- **See**: `project/specs/README.md` for detailed generation instructions

### JIRA Integration
- [ ] **NEED**: JIRA MCP server setup or credentials
  - **ACTION**: User to confirm if JIRA MCP is installed/configured
  - **WHY**: Track migration sub-tasks under ENG-23834

### Expert Skills (Priming)
Background agents for /prime hit permission issues accessing files outside api_factory.

**Options to fix:**
1. **User runs /prime directly in each repo** (recommended):
   ```bash
   cd /Users/johndavenport/Documents/github/api.contractors
   claude /prime

   cd /Users/johndavenport/Documents/github/api.settlements
   claude /prime

   cd /Users/johndavenport/Documents/github/webhooks
   claude /prime

   cd /Users/johndavenport/Documents/github/integrations
   claude /prime
   ```

2. **Or grant multi-dir access in current session:**
   ```bash
   # In this api_factory session:
   /add-dir /Users/johndavenport/Documents/github/api.contractors
   /add-dir /Users/johndavenport/Documents/github/api.settlements
   /add-dir /Users/johndavenport/Documents/github/webhooks
   /add-dir /Users/johndavenport/Documents/github/integrations
   ```

**Repos needing priming:**
- [ ] api.contractors (C# .NET)
- [ ] api.settlements (C# .NET)
- [ ] webhooks (Elixir)
- [ ] integrations (Elixir)
- [ ] oforce (large monorepo - may need selective priming)
- [ ] OforceMacroServices

### Recording Proxy Design
- [ ] **NEED**: Decision on proxy technology
  - Options: mitmproxy, Envoy, custom .NET middleware, YARP
  - **ACTION**: User preference or constraints?
  - Considerations:
    - HTTP request/response capture ✓ (all options)
    - Database query logging (needs custom instrumentation)
    - Downstream service recording (needs custom instrumentation)
    - PII sanitization (needs custom logic)

### Test Infrastructure
- [ ] Fixture-driven test harness design
- [ ] Controller test template
- [ ] Dual-mode test runner (old vs new implementation)

### Canary Framework
- [ ] Shadow traffic duplication design
- [ ] Response diff engine
- [ ] Mismatch dashboard/reporting
- [ ] **DATA FRESHNESS CONCERN**: User noted canary/mocking may not be possible due to data freshness
  - **ACTION**: Clarify constraints and adjust strategy if needed

## Next Immediate Actions

### 1. Get Remaining OpenAPI Specs (PARTIALLY DONE)
- **COMPLETED**: ✅ Integrations (126 KB), ✅ Webhooks (5.9 KB)
- **REMAINING**: Contractors, Settlements, Insurance
- **USER ACTION**: Get .NET specs via runtime extraction:
  ```bash
  # Option A: From running local API
  curl http://localhost:5000/swagger/v1/swagger.json > contractors-api.json

  # Option B: From UAT (if accessible)
  curl https://contractors-api.uat.oforce.com/swagger/v1/swagger.json > contractors-api.json
  curl https://settlements-api.uat.oforce.com/swagger/v1/swagger.json > settlements-api.json
  ```
- **WHY**: Build-time generation blocked by old package vulnerabilities
- **See**: `project/specs/README.md` for details

### 2. JIRA MCP Setup (NICE TO HAVE)
- **USER ACTION**: Confirm JIRA MCP availability
- If available: share config or connection details
- If not: we'll track sub-tasks manually in markdown

### 3. Prime Source Repositories (RECOMMENDED)
- **USER ACTION**: Run `/prime` in each of the 4-6 source repos
- **TIME ESTIMATE**: 5-10 min per repo
- **OUTPUT**: Expert skills for each codebase
- **BENEFIT**: Claude will understand architecture, patterns, gotchas

### 4. Review Endpoint Analysis
- **USER ACTION**: Review `project/ENDPOINT_ANALYSIS.md`
- **QUESTIONS TO ANSWER**:
  - Do the top 5 endpoints match expectations?
  - Any surprise clients in the traffic breakdown?
  - Should we prioritize by client impact vs traffic volume?
  - What's the story with Client A (59.6% of traffic)?

### 5. Recording Proxy Strategy Decision
- **USER ACTION**: Choose approach based on data freshness constraints
- **OPTIONS**:
  - **A. Full canary with recording** (your original plan)
  - **B. Simplified: Schema validation + integration tests** (if data freshness is an issue)
  - **C. Hybrid: Record production, replay in test with mocked downstream services**

## Open Questions

1. **OpenAPI Specs**: Where can we get the current OpenAPI/Swagger specs?
2. **JIRA MCP**: Installed? Need setup help?
3. **Data Freshness**: User mentioned "data freshness" might block canary/mocking - what's the specific constraint?
4. **Proxy Technology**: Any preferences or constraints (performance, language, existing infra)?
5. **Client A Identity**: Who is the client with 59.6% of traffic? (CognitoClientId: 76eoun5sgc9oja997hiag15fu4)
6. **Migration Order**: Should we prioritize by:
   - Traffic volume (start with `/contractor-guids`)?
   - Client impact (start with Client A's critical paths)?
   - Risk (start with low-traffic endpoints as PoC)?

## Files Created This Session

```
api_factory/
├── .claude/
│   └── config.json                                  # Multi-repo context paths
├── .gitignore                                       # Secrets, build artifacts
├── README.md                                        # Project overview
├── SETUP_STATUS.md                                  # This file
├── project/
│   ├── SCOPE.md                                     # Goals, constraints, risks
│   ├── MIGRATION_PLAN.md                            # Phased approach, milestones
│   ├── ENDPOINT_ANALYSIS.md                         # ⭐ NEW: Usage analysis (318 lines)
│   ├── init_ops_slides.md                           # Ops strategy (needs content)
│   ├── init_tech_slides.md                          # Technical strategy (complete)
│   └── resources/
│       ├── cognitoclientref.csv                     # Client API keys
│       ├── powerbi_reports.csv                      # 923 reports
│       ├── log-count-by-cognitoclientid-*.csv       # Usage data (analyzed ✅)
│       ├── x-api-key-by-url-path-*.csv              # Timeseries
│       └── Beta+Client+Analysis+...html             # Strategic analysis
├── project/specs/                                   # ⭐ TODO: OpenAPI specs go here
└── [future]
    ├── fixtures/                                    # Recorded traffic
    ├── tests/                                       # Test suite
    ├── proxy/                                       # Recording proxy
    └── docs/                                        # Additional docs
```

## Commit History

- **346d912** - Add setup status tracking document
- **dbd0efb** - Initial API Factory migration hub setup (14 files)

## Dependencies & Prerequisites

### To Continue Setup
1. OpenAPI specs (blocking endpoint schema validation)
2. JIRA MCP config (optional but helpful)
3. Primed source repositories (recommended for informed decisions)

### For Recording Proxy Implementation
1. UAT environment access
2. VPN to database servers
3. AWS permissions (RDS, Cognito, S3)
4. Proxy technology decision

### For Testing Phase
1. .NET 3.1+ SDK
2. Elixir 1.12+ (for Elixir services)
3. Docker & Docker Compose
4. Test database(s)

## Key Insights from Endpoint Analysis

**Traffic Concentration Risk:**
- Top 2 clients = 91.2% of all traffic
- Single client (Client A) = 59.6% of traffic
- **Implication**: Migration failure for Client A = major production impact

**Endpoint Patterns:**
- 61% of top endpoints are contractor-centric
- Settlement polling is heavy (Client B: 102k requests in 29 days)
- `/contractor-guids` is critically overused (28.8% of ALL traffic)

**Migration Strategy Implications:**
1. **Start with low-risk, low-traffic endpoints** for PoC
2. **Optimize `/contractor-guids` before migration** (or during, if it's a simple passthrough)
3. **Coordinate heavily with Client A** (59.6% impact)
4. **Review settlement polling pattern** with Client B (reduce load?)

## Recommended Next Session Plan

1. **User provides OpenAPI specs** → Save to `project/specs/`
2. **User runs `/prime` in 4 source repos** → Expert skills created
3. **Review endpoint analysis together** → Adjust priorities
4. **Decide on recording strategy** → Given data freshness constraints
5. **Create first JIRA sub-tasks** → For top 3-5 endpoints
6. **Design recording proxy PoC** → Based on chosen technology
