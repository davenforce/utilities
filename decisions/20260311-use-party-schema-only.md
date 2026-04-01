# Use PARTY Schema Exclusively (No Legacy Queries)

**Date:** 2026-03-11
**Status:** Accepted
**Decider:** John Davenport + Data Team

## Context

The Contractors API migration requires accessing contractor data. Two options exist:
1. Query legacy databases (TBL_ICS, TBL_ICS_SUB, etc.)
2. Query the new PARTY schema (17-table unified model)

The PARTY schema was designed as the unified data model for OforceMacroServices, consolidating data from multiple legacy sources. However, it was unclear if:
- The data migration from legacy to PARTY is complete
- All required fields are available in PARTY
- Query performance would be acceptable

## Decision

**We will use the PARTY schema exclusively for all Contractors API endpoints. No queries to legacy databases will be made.**

The migrated API will:
- Query only the 17-table PARTY schema in the OMS database
- Use `xwalk_bridge` table for legacy ID mapping
- Use `party_relationship` table for master/sub contractor relationships
- Never join to legacy databases or tables

## Rationale

1. **Data Migration Complete:** Data team confirmed PARTY schema is fully populated
2. **Single Source of Truth:** PARTY schema is the authoritative data source going forward
3. **Performance:** Indexed properly for OMS query patterns
4. **Maintenance:** No need to maintain dual query paths
5. **Strategic Alignment:** Aligns with OforceMacroServices architecture

## Consequences

### Positive
- Simpler implementation (single data source)
- Better performance (optimized schema)
- Easier maintenance (no dual query paths)
- Future-proof (aligned with platform direction)

### Negative
- Complete dependency on data migration quality
- Cannot fallback to legacy if PARTY data is incorrect
- Must validate PARTY data completeness before migration

### Mitigations
- Extensive UAT testing against PARTY schema
- Fixture capture will validate data completeness
- Shadow testing will catch any discrepancies

## Alternatives Considered

### 1. Dual Query Strategy (PARTY + Legacy Fallback)
Query PARTY first, fallback to legacy if data missing.

**Rejected because:**
- Adds complexity
- Slower performance (two query paths)
- Unclear when to fallback
- Delays inevitable migration to PARTY-only

### 2. Legacy Queries Only
Continue querying legacy databases.

**Rejected because:**
- Doesn't align with OMS architecture
- Legacy schema not optimized for new query patterns
- Prevents consolidation benefits

## References

- [CONTRACTORS_API_PARTY_FIELD_MAP.md](../project/CONTRACTORS_API_PARTY_FIELD_MAP.md)
- [MIGRATION_APPROACH.md](../project/MIGRATION_APPROACH.md)
- SETUP_STATUS.md (lines 314-318, 372-378)

---

Last Updated: 2026-03-11
