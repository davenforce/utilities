# 99 - Blocked

## Purpose
Endpoints that cannot be migrated due to blockers.

## Common Blockers

### PII Requirements
**Example**: ENG-24314 (contractor-guids)
- Endpoint requires real PII (SSN, DOB) for fixtures
- Cannot create safe test fixtures without real data
- Cannot commit real PII to repository

**Resolution**: Need to hydrate fake contractors in UAT with known test data

### Missing Data
- Required data not available in OMS
- Data migration not yet completed
- External data source not available

### Authorization Not Ready
- FGA/authorization model not implemented
- Client permissions not configured
- OAuth scoping not ready

### External Dependencies
- Dependent services not migrated yet
- Third-party APIs not available in OMS
- Infrastructure not provisioned

## What to document
When moving a ticket here, update `research.md` with:
- **Specific blocker**: What exactly is blocking migration?
- **Impact**: What functionality is affected?
- **Resolution path**: What needs to happen to unblock?
- **Alternatives**: Any workarounds or interim solutions?

## Revisiting blocked tickets
Periodically review this directory to see if blockers have been resolved.
