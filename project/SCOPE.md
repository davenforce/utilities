# API Factory Migration - Project Scope

**Epic**: [ENG-23834](https://ictherightway.atlassian.net/browse/ENG-23834)
**Status**: Planning Phase
**Owner**: Engineering Team

## Executive Summary

Consolidate multiple API repositories (Contractors, Settlements, Webhooks, Integrations) into a unified API gateway while maintaining 100% backward compatibility with existing clients and PowerBI reports.

## Goals

1. **Zero Production Breaks**: No client should experience downtime or errors during migration
2. **Test Coverage**: Build comprehensive fixture-based test suite from real traffic
3. **Incremental Migration**: Migrate one endpoint at a time, one client at a time
4. **Observability**: Full canary comparison showing parity between old/new implementations
5. **Documentation**: Self-documenting fixture library serves as living API docs

## In Scope

### APIs to Migrate
- ✅ **Contractors API** (C# .NET) - `../api.contractors/`
- ✅ **Settlements API** (C# .NET) - `../api.settlements/`
- ✅ **Webhooks** (Elixir) - `../webhooks/`
- ✅ **Integrations** (Elixir) - `../integrations/`

### Client Impact
- 15+ external clients (see `cognitoclientref.csv`)
- 923 PowerBI reports (see `powerbi_reports.csv`)
- Unknown number of internal service consumers

### Migration Phases
1. **Phase 1: Record** - Proxy recording of live traffic
2. **Phase 2: Build** - TDD implementation against new schema
3. **Phase 3: Canary** - Shadow testing with diff analysis
4. **Phase 4: Promote** - Incremental client cutover

## Out of Scope (for now)

- Schema changes or data model refactoring
- New feature development
- Performance optimization (unless parity-breaking)
- Client-side changes (unless backward compatibility impossible)

## Success Criteria

### Phase 1 Complete When:
- [ ] Recording proxy captures HTTP, DB, and downstream calls
- [ ] Fixture library has 90%+ coverage of production traffic patterns
- [ ] Fixtures are parameterized and replayable

### Phase 2 Complete When:
- [ ] New controllers pass all fixture-driven tests
- [ ] Test suite runs in <5 minutes
- [ ] 100% parity with old implementation

### Phase 3 Complete When:
- [ ] Canary comparison shows <0.1% diff rate
- [ ] All mismatches are either:
  - Fixed in new implementation, OR
  - Confirmed as acceptable differences (timestamps, UUIDs, etc.)
- [ ] No P0/P1 bugs found in shadow testing

### Phase 4 Complete When:
- [ ] All clients cutover to new API
- [ ] Old API services decommissioned
- [ ] Monitoring confirms no regression

## Constraints

### Technical
- Must use existing auth (Cognito JWT + X-API-KEY)
- Must maintain exact response schemas (PowerBI reports depend on them)
- Must preserve PII encryption/masking
- Must handle multi-database orchestration (SQL Server + PostgreSQL)

### Operational
- Cannot take downtime for migration
- Must be reversible at any point
- Must not impact client SLAs

### Timeline
- TBD (depends on traffic analysis and endpoint prioritization)

## Risks & Mitigation

| Risk | Impact | Mitigation |
|------|--------|-----------|
| **Subtle logic bugs** | High - client breaks | Phase 1 recording + Phase 3 canary comparison |
| **PII exposure in fixtures** | Critical | Fixture sanitization + access controls |
| **PowerBI report breaks** | High - client visibility | Exact schema parity + canary testing |
| **Performance regression** | Medium | Load testing + monitoring |
| **Auth flow changes** | High - client lockout | Keep existing auth unchanged |

## Dependencies

### External
- VPN access to UAT databases
- AWS access for RDS/Cognito
- JIRA access for ticket tracking

### Internal
- Existing API codebases remain stable during migration
- UAT environment available for testing
- Production traffic logs accessible for analysis

## Stakeholders

- **Engineering**: Implementation & testing
- **Client Success**: Coordination with external clients
- **Data/BI**: PowerBI report impact assessment
- **SRE**: Infrastructure & monitoring

## Resource Requirements

### Development
- Phase 1: Proxy infrastructure + fixture capture (2-3 weeks)
- Phase 2: TDD implementation (varies per endpoint)
- Phase 3: Canary framework + analysis (1-2 weeks)
- Phase 4: Client cutover coordination (ongoing)

### Infrastructure
- Recording proxy (low-overhead sidecar)
- Fixture storage (S3 or similar)
- Canary comparison service
- Monitoring/alerting

## Deliverables

1. **Fixture Library**: Parameterized traffic snapshots
2. **Test Suite**: Fixture-driven controller tests
3. **Canary Framework**: Automated diff analysis
4. **Migration Runbook**: Per-endpoint cutover procedures
5. **Documentation**: API behavior captured in fixtures

## Open Questions

- [ ] Which endpoints have highest traffic? (need log analysis)
- [ ] What's the full dependency graph? (need service mapping)
- [ ] Are there undocumented API consumers? (need traffic analysis)
- [ ] What's acceptable diff threshold for canary? (need stakeholder input)

## Next Actions

1. Analyze `log-count-by-cognitoclientid-*.csv` to prioritize endpoints
2. Set up recording proxy in UAT
3. Capture 1 week of traffic for fixture generation
4. Build proof-of-concept: 1 endpoint end-to-end migration
5. Refine process based on PoC learnings
