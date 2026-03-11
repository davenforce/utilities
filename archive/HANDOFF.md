# API Factory Project Handoff

**Date**: 2026-03-05
**JIRA**: [ENG-23834](https://ictherightway.atlassian.net/browse/ENG-23834)
**Session**: Initial Setup & Analysis

## What Got Done

### ✅ Repository Setup Complete
- Git repository initialized with proper `.gitignore`
- Multi-repo context paths configured in `.claude/config.json`
- Project structure created with organized documentation

### ✅ Comprehensive Endpoint Analysis
Analyzed **478,474 API requests** over 29 days:
- **37 unique endpoints** identified and prioritized
- **Top 5 critical endpoints** handle 79% of all traffic
- **Client traffic patterns** mapped (Client A: 59.6%, Client B: 31.6%)

**Critical Finding**: `/contractor-guids` endpoint alone handles 28.8% of ALL traffic (138,008 requests)

### ✅ Documentation Created
1. **README.md** - Project overview, migration strategy, source repo links
2. **SCOPE.md** - Goals, success criteria, constraints, risk register
3. **MIGRATION_PLAN.md** - Phased approach with milestones
4. **ENDPOINT_ANALYSIS.md** - Detailed usage analysis with recommendations (318 lines)
5. **SETUP_STATUS.md** - Current status, blockers, action items
6. **init_tech_slides.md** - Technical strategy: Record → Build → Verify

## Key Insights

### Traffic Concentration Risk
- **91.2% of traffic** comes from just 2 clients
- **Single client (Client A)** = 59.6% of all requests
- **Implication**: Migration failure for Client A = major production impact

### Endpoint Patterns
- 61% of top endpoints are contractor-centric
- `/contractor-guids` is critically overused (needs optimization)
- Settlement polling is heavy (Client B: 102k requests/month)

### Migration Strategy Implications
1. Start with **low-risk, low-traffic endpoints** for PoC
2. Heavily coordinate with **Client A** (59.6% impact)
3. Consider optimizing `/contractor-guids` before/during migration
4. Review settlement polling pattern with Client B

## What's Blocked / Needs You

### 🚫 BLOCKING: OpenAPI Specs
**Why**: Tried fetching from `api-guide.oforce.com/branches/1.0/apis/*.json` but got 404s

**Action Needed**:
- Provide OpenAPI/Swagger spec files for: contractors, settlements, integrations, insurance
- Or share correct URLs
- **Where to put them**: `project/specs/contractors-api.json`, etc.

**Why Critical**: Need schemas to validate endpoint structures and generate type-safe clients

### ⏸️ RECOMMENDED: Prime Source Repos
**Issue**: Background agents couldn't access files outside `api_factory` (permission denied)

**Action Needed** (pick one):

**Option A** - Run `/prime` directly in each repo (recommended):
```bash
cd ~/Documents/github/api.contractors && claude /prime
cd ~/Documents/github/api.settlements && claude /prime
cd ~/Documents/github/webhooks && claude /prime
cd ~/Documents/github/integrations && claude /prime
```

**Option B** - Grant access in this session:
```bash
# In api_factory session:
/add-dir ~/Documents/github/api.contractors
/add-dir ~/Documents/github/api.settlements
/add-dir ~/Documents/github/webhooks
/add-dir ~/Documents/github/integrations
```

**Why**: Creates expert skills for each codebase (architecture, patterns, gotchas)

### ❓ CLARIFY: Data Freshness Concern
You mentioned "canary testing may not be possible because of data freshness"

**Questions**:
1. What's the specific constraint? (Stale test data? Production data can't be replicated?)
2. Should we pivot from full canary to simplified approach?
3. Options:
   - **A**: Full canary with recording (original plan)
   - **B**: Schema validation + integration tests (simpler)
   - **C**: Hybrid: Record production, replay with mocked downstream

### ❓ OPTIONAL: JIRA MCP
**Question**: Do you have the JIRA MCP server installed/configured?
- If yes: Share config details
- If no: We'll track sub-tasks in markdown

## Top 20 Endpoints by Priority

| Rank | Endpoint | Requests | Clients | Daily Avg | Score |
|------|----------|----------|---------|-----------|-------|
| 1 | `/contractor-guids` | 138,008 | 1 | 4,759 | 76.0 |
| 2 | `/settlements/{settlementId}` | 102,599 | 2 | 3,538 | 64.0 |
| 3 | `/contractors/{contractor_id}` | 57,428 | 1 | 1,980 | 35.1 |
| 4 | `/contractors/{contractor_id}/phones` | 41,017 | 2 | 1,414 | 32.8 |
| 5 | `/contractors/{contractor_id}/deposit-options` | 39,113 | 1 | 1,349 | 25.8 |
| 6 | `/clients/{client_id}/contractors/{contractor_id}/documents` | 31,478 | 3 | 1,085 | 34.0 |
| 7 | `/contractors/{contractor_id}/deductions` | 26,540 | 1 | 915 | 19.5 |
| 8 | `/contractors` | 16,206 | 5 | 559 | 38.2 |
| 9 | `/reconciliations` | 7,021 | 1 | 242 | 9.6 |
| 10 | `/enrollments/master_contracts` | 5,559 | 1 | 192 | 8.8 |

*(Full 20 in ENDPOINT_ANALYSIS.md)*

## Client Breakdown

| Client ID | Requests | % of Traffic | Likely Name |
|-----------|----------|--------------|-------------|
| 76eoun5sgc9oja997hiag15fu4 | 283,967 | 59.6% | *(check cognitoclientref.csv)* |
| 67ubptks9h1nk03i29pv5tit4s | 150,809 | 31.6% | *(check cognitoclientref.csv)* |
| 6lau8sial1sfp82u372shotnee | 18,280 | 3.8% | - |
| Unknown (-) | 6,480 | 1.4% | Unauthenticated |
| Others (7 clients) | 18,938 | 4.0% | Long tail |

**Note**: UAT Cognito Client IDs don't match `cognitoclientref.csv` - those appear to be production keys. Need to map UAT IDs to actual client names.

## Next Steps (Your Call)

### Immediate (Do First)
1. **Provide OpenAPI specs** → Saves to `project/specs/`
2. **Clarify data freshness constraint** → Adjusts migration strategy
3. **Review ENDPOINT_ANALYSIS.md** → Validate findings

### Soon After
4. **Prime source repositories** → Creates expert skills
5. **Map UAT Client IDs** → Who is Client A (59.6% of traffic)?
6. **Decide recording proxy tech** → mitmproxy? Envoy? Custom .NET middleware?

### When Ready to Build
7. Design recording proxy PoC
8. Create JIRA sub-tasks for top 5-10 endpoints
9. Implement first endpoint end-to-end (PoC)

## Files to Review

**Must Read:**
- `SETUP_STATUS.md` - Full status, blockers, action items
- `project/ENDPOINT_ANALYSIS.md` - Detailed usage analysis

**Good to Know:**
- `README.md` - Project overview
- `project/SCOPE.md` - Goals and constraints
- `project/MIGRATION_PLAN.md` - Phased approach

**Resources:**
- `project/resources/cognitoclientref.csv` - Client API keys (production)
- `project/resources/log-count-by-cognitoclientid-*.csv` - Raw usage data
- `project/resources/powerbi_reports.csv` - 923 PowerBI reports to protect

## Questions for You

1. **OpenAPI Specs**: Where can I get them? (URLs or files)
2. **Client A**: Who is CognitoClientId `76eoun5sgc9oja997hiag15fu4`? (59.6% of traffic)
3. **Data Freshness**: What's the specific constraint that blocks canary testing?
4. **Migration Order**: Start with high-traffic (`/contractor-guids`) or low-risk PoC?
5. **JIRA MCP**: Installed? Need help setting it up?

## Commits Made

```
8c4c9ad - Add endpoint usage analysis and updated setup status
346d912 - Add setup status tracking document
dbd0efb - Initial API Factory migration hub setup (14 files)
```

## How to Continue

### When You Come Back:
1. Read `SETUP_STATUS.md` for current state
2. Address the blockers (OpenAPI specs, priming, data freshness)
3. Review `ENDPOINT_ANALYSIS.md` findings
4. Decide on migration priorities

### When You Have OpenAPI Specs:
```bash
# Copy them to:
project/specs/contractors-api.json
project/specs/settlements-api.json
project/specs/integrations-api.json
project/specs/insurance-api.json

# Then I can:
# - Validate schemas against usage logs
# - Generate type-safe clients
# - Design fixture format
```

### When You Want to Prime Repos:
```bash
cd ~/Documents/github/api.contractors
claude /prime

# Repeat for: api.settlements, webhooks, integrations
```

---

**Bottom Line**: Project is scaffolded and analyzed. Ready to move forward once we have OpenAPI specs and clarity on data freshness constraints. The endpoint analysis is solid - `/contractor-guids` and settlements endpoints are where the action is.
