# 02 - Research

## Purpose
Research the **legacy implementation** in `api.contractors` and perform feasibility analysis before proceeding with migration to OMS.

## Focus: Understand Legacy FIRST
This phase is about understanding what the legacy endpoint does and how it works. Focus your research on `api.contractors/src/Api.Contractors/` - NOT on OMS yet. Understanding the legacy implementation is required before we can assess feasibility of migration.

## Process

1. **Explore legacy code** in `api.contractors/src/Api.Contractors/`
   - Find the controller handling this endpoint
   - Trace through service → repository layers
   - Document complete data flow (all queries, external calls)
   - Identify all data sources (tables, external services)
   - Document business logic and rules

2. **Feasibility Analysis** - Can we migrate this endpoint?
   - ✅ **Data available**: Do we have the data in OMS or can we migrate it?
   - ✅ **No PII blockers**: Can we create test fixtures without committing real PII?
   - ✅ **Dependencies clear**: Are dependencies (other services, tables) available?
   - ✅ **Authorization understood**: How does auth/authz work for this endpoint?

3. **Create research.md** with:
   - Legacy code references (file paths, line numbers)
   - Database tables/queries used
   - External service dependencies
   - Authorization logic
   - Business rules
   - Complete response DTO structure
   - Feasibility assessment
   - Migration strategy (if feasible)

## Decision Points

**If feasible** → Move to `03-recording/`
**If blocked** → Move to `99-blocked/` with reason documented

## Blockers that require rejection
- Real PII required for testing (no fake data possible)
- Missing data that can't be migrated
- External dependencies not yet available in OMS
- Authorization model not yet implemented

## OMS Skills Available

| Skill | Use for |
|-------|---------|
| `run-context-workflow` | Initializes `.planning/<work_id>/`, pulls Jira description + PRD into planning folder |
| `run-start-work-workflow` | Creates/checks out working branch, transitions Jira to In Progress |

## Next step
- **Ready**: Move to `03-recording/`
- **Blocked**: Move to `99-blocked/` with detailed blocker notes
