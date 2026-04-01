# Issues

Data migration bugs discovered during fixture testing.

## Purpose

When fixture tests fail due to data mismatches (not comparison strategy issues), document the bug here before filing a Jira ticket.

## Process

1. **Investigate** - Query Settlement source and OMS to understand the discrepancy
2. **Document** - Create `JIRA_<ISSUE_NAME>.md` with:
   - Affected contractor(s)
   - Source data (Settlement)
   - Migrated data (OMS)
   - Expected vs actual behavior
   - SQL verification queries
3. **Swap fixture** - Replace problematic contractor with a clean one
4. **File Jira** - Create ticket for data team using the documentation

## Current Issues

| Issue | Contractor | Status |
|-------|------------|--------|
| Address Migration Bug | Emanuel Thompson | Documented |
