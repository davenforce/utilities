# API Factory Migration Plan

**JIRA Epic**: [ENG-23834](https://ictherightway.atlassian.net/browse/ENG-23834)
**Status**: Phase 0 - Setup & Analysis
**Last Updated**: 2026-03-05

## Current Status

### Completed
- ✅ Repository initialized
- ✅ Project structure defined
- ✅ Source repositories linked
- ✅ Client/endpoint analysis data collected
- ✅ Migration strategy documented

### In Progress
- 🔄 Priming api.contractors with expert skills
- 🔄 Analyzing endpoint usage patterns
- 🔄 JIRA integration setup

### Blocked
- ⏸️ Recording proxy implementation (waiting for endpoint prioritization)
- ⏸️ Fixture capture design (waiting for architecture analysis)

## Phase 0: Setup & Analysis (Current)

### Goals
- Understand current API architecture and patterns
- Identify highest-traffic endpoints for prioritization
- Set up expert skills for each source repository
- Design recording proxy architecture
- Create JIRA ticket structure

### Tasks
- [ ] Prime all source repositories with expert skills
  - [x] api.contractors (in progress)
  - [ ] api.settlements
  - [ ] webhooks (Elixir)
  - [ ] integrations (Elixir)
- [ ] Analyze usage data
  - [ ] Parse `log-count-by-cognitoclientid-*.csv` for traffic patterns
  - [ ] Identify top 10 highest-traffic endpoints
  - [ ] Map PowerBI report dependencies
- [ ] Design recording proxy
  - [ ] HTTP layer capture mechanism
  - [ ] Database query interception strategy
  - [ ] Downstream service call recording
  - [ ] Fixture parameterization approach
- [ ] JIRA structure
  - [ ] Create sub-task template
  - [ ] Define epic breakdown by endpoint
  - [ ] Set up automation rules

## Phase 1: Record (Not Started)

### Target Endpoints (TBD after analysis)
Priority will be based on:
1. Traffic volume
2. Client count
3. Complexity score
4. PowerBI report dependencies

### Recording Infrastructure
- [ ] Deploy recording proxy to UAT
- [ ] Configure database query logging
- [ ] Set up S3 storage for fixtures
- [ ] Implement PII sanitization
- [ ] Run 1-week capture

## Phase 2: Build (Not Started)

### Per-Endpoint Process
For each endpoint:
1. Generate test fixtures from recordings
2. Create controller test suite
3. Implement new controller against new schema
4. Iterate until all tests pass
5. Move to Phase 3 canary

## Phase 3: Canary (Not Started)

### Canary Framework
- [ ] Shadow traffic duplication
- [ ] Response diff engine
- [ ] Mismatch analysis dashboard
- [ ] Feedback loop to Phase 2

## Phase 4: Promote (Not Started)

### Cutover Strategy
- Per-client rollout plan
- Rollback procedures
- Monitoring thresholds

## Risk Register

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| **PII leak in fixtures** | Medium | Critical | Automated sanitization + access controls |
| **Undiscovered API consumers** | High | High | 2-week canary period before cutover |
| **PowerBI breaks** | Medium | High | Schema parity validation + canary testing |
| **Performance regression** | Low | Medium | Load testing + monitoring |
| **Multi-DB orchestration bugs** | Medium | High | Transaction testing in canary |

## Dependencies

### External
- [ ] VPN/network access to UAT
- [ ] AWS permissions for RDS/Cognito/S3
- [ ] JIRA project access configured
- [ ] Client communication plan approved

### Internal
- [ ] All source repos remain stable during migration
- [ ] UAT environment availability
- [ ] Production traffic logs accessible

## Milestones

| Milestone | Target | Status |
|-----------|--------|--------|
| **M0: Setup Complete** | Week 1 | In Progress |
| **M1: Recording Infrastructure** | Week 2-3 | Not Started |
| **M2: First Endpoint PoC** | Week 4-5 | Not Started |
| **M3: Top 5 Endpoints Migrated** | Week 8 | Not Started |
| **M4: All Endpoints in Canary** | Week 12 | Not Started |
| **M5: Full Cutover** | Week 16 | Not Started |

## Open Questions

1. What's the acceptable canary diff threshold? (< 0.1%?)
2. How do we handle endpoints with no test traffic?
3. What's the rollback SLA per client?
4. Do we need a dedicated canary environment or use UAT?
5. How do we coordinate PowerBI report testing?

## Next Actions

1. Wait for contractors expert skills to complete
2. Prime remaining source repositories
3. Analyze usage CSVs to prioritize endpoints
4. Design recording proxy architecture
5. Create JIRA ticket breakdown
6. Schedule kickoff with stakeholders
