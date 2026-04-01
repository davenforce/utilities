# Contractors API Only, Settlements Out of Scope

**Date:** 2026-03-11
**Status:** Accepted
**Decider:** Bharath Narayanan (Product)

## Context

The ENG-23834 epic initially described migrating "all customer-facing API endpoints" which could include:
- Contractors API (37 endpoints)
- Settlements API (~50 endpoints)
- Integrations API
- Webhooks API

Settlements API represents 21.4% of total API traffic (the `/settlements/{settlementId}` endpoint alone).

The question: Should Settlements API be included in this migration project?

## Decision

**Contractors API only. Settlements API is OUT OF SCOPE for Project Overdrive (ENG-23834).**

Only the 37 Contractors API endpoints will be migrated to OforceMacroServices. Settlements, Integrations, and Webhooks APIs will remain as-is.

## Rationale

1. **Scope Management:** Contractors API alone is 6-9 months of work
2. **Different Domain:** Settlements has different data models and business logic
3. **Separate Teams:** Settlements owned by different team
4. **Risk Reduction:** Smaller scope = lower risk, faster delivery
5. **Product Priority:** Contractors API is higher priority for consolidation

## Consequences

### Positive
- Clear, manageable scope
- Faster delivery (focused effort)
- Lower risk (fewer moving parts)
- Can iterate and learn before tackling Settlements

### Negative
- API landscape remains fragmented longer
- Clients still need to integrate with multiple APIs
- Settlements optimization delayed

### Future Work
- Settlements API migration will be a separate project (future epic)
- Lessons learned from Contractors migration will inform Settlements approach
- Same patterns (PARTY schema, fixture capture, TDD) can be reused

## Affected Endpoints

**IN SCOPE (37 endpoints):**
- `/contractor-guids`
- `/contractors/{contractor_id}`
- `/contractors/{contractor_id}/phones`
- `/contractors/{contractor_id}/addresses`
- `/contractors/{contractor_id}/deposit-options`
- (See ENDPOINT_ANALYSIS.md for full list)

**OUT OF SCOPE:**
- `/settlements/*` (all Settlements endpoints)
- `/integrations/*` (all Integrations endpoints)
- `/webhooks/*` (all Webhooks endpoints)

## References

- [ENG-23834](https://ictherightway.atlassian.net/browse/ENG-23834) (Epic description)
- [MIGRATION_SCOPE.md](../project/MIGRATION_SCOPE.md)
- [ENDPOINT_ANALYSIS.md](../project/ENDPOINT_ANALYSIS.md) (line 128: "NOTE: settlements NOT being migrated")

---

Last Updated: 2026-03-11
