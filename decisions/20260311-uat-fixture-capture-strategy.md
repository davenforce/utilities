# UAT Integration Testing Instead of Proxy Recording

**Date:** 2026-03-11
**Status:** Accepted
**Decider:** John Davenport

## Context

The migration strategy requires capturing production-like request/response patterns to:
1. Build test fixtures for TDD
2. Validate new API behavior matches legacy
3. Document edge cases and business logic

Two approaches were considered:
1. **Proxy Recording:** Deploy a proxy in front of production API, record traffic
2. **UAT Integration Testing:** Write integration tests that call UAT environment

## Decision

**We will capture fixtures via integration tests against the UAT environment. No proxy recording will be used.**

The approach:
1. Write integration tests that call UAT Contractors API
2. Record request/response pairs as fixtures
3. Parameterize fixtures (extract IDs, dates, etc.)
4. Use fixtures as test cases for new OMS API

## Rationale

1. **Team Expertise:** Team is not familiar with proxy recording tools
2. **Simpler Setup:** Integration tests are standard practice
3. **Controlled Testing:** Can test specific scenarios, not just production traffic
4. **UAT Availability:** UAT environment is available and stable
5. **Parameterization:** Easier to parameterize in code than with proxy tools

## Consequences

### Positive
- Faster to implement (no proxy infrastructure)
- More control over test scenarios
- Standard testing practices (team familiarity)
- Can capture error cases intentionally

### Negative
- Won't capture actual production traffic patterns
- May miss edge cases that only occur in production
- Requires manual scenario identification

### Mitigations
- Use production logs to identify test scenarios
- Extensive scenario coverage in fixtures
- Monitor production carefully during cutover
- Shadow testing phase to catch discrepancies

## Alternatives Considered

### 1. Proxy Recording (mitmproxy, VCR.py, etc.)
Deploy proxy in front of production API, record all traffic.

**Rejected because:**
- Team unfamiliar with proxy recording tools
- Complex infrastructure setup
- PII concerns with recording production traffic
- Difficult to parameterize recorded fixtures

### 2. Production Log Mining
Parse production logs to extract request/response patterns.

**Rejected because:**
- Logs may not contain full request/response bodies
- Difficult to correlate requests with responses
- PII scrubbing required
- Less reliable than direct API calls

## Implementation Plan

1. Setup UAT access (credentials, VPN, connectivity)
2. Build integration test harness
3. Identify test scenarios from production logs
4. Write integration tests for each scenario
5. Capture and save fixtures
6. Validate fixture quality

## References

- [MIGRATION_STRATEGY.md](../project/MIGRATION_STRATEGY.md) (Phase 1)
- [SETUP_STATUS.md](../docs/SETUP_STATUS.md) (UAT Integration Testing Setup)
- [.env.uat.example](../.env.uat.example)

---

Last Updated: 2026-03-11
