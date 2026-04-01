# 06 - Reflection

## Purpose
Document what we learned during implementation to improve future migrations and capture knowledge.

## Process

1. **Review implementation journey**
   - What worked well?
   - What took longer than expected?
   - What assumptions were wrong?
   - What discoveries changed our approach?

2. **Document technical discoveries** in `factory/knowledge/`
   - GUID migration patterns
   - JSON serialization requirements
   - Database schema mappings
   - Authorization patterns
   - Integration patterns

3. **Update process READMEs** with improvements
   - Add learnings to relevant process steps
   - Document gotchas and workarounds
   - Update example code with real patterns

4. **Create reflection document** in this directory
   - File: `ENG-XXXXX-reflection.md`
   - Include:
     - What we set out to do
     - Challenges encountered
     - How we solved them
     - What we learned
     - Process improvements identified

5. **Update factory README** if needed
   - Add new tools or techniques discovered
   - Document MCP usage patterns
   - Update troubleshooting sections

## Questions to Answer

### Technical
- What database patterns did we discover?
- What authorization patterns were needed?
- What serialization requirements exist?
- What integration points were involved?

### Process
- Did TDD work as expected?
- Were fixtures easy to create?
- Did property-based testing help?
- Were tests clear and maintainable?

### Tooling
- What MCP servers were useful?
- What queries were commonly needed?
- What debugging techniques helped?
- What automation opportunities exist?

## Knowledge Capture

Document learnings in `/factory/knowledge/`:
- `GUID_MIGRATION_STRATEGY.md` - ID translation patterns
- `JSON_SERIALIZATION.md` - API response format requirements
- `XWALK_BRIDGE_USAGE.md` - Cross-system ID mapping
- `PROPERTY_BASED_TESTING.md` - Test fixture strategies
- `MCP_DATABASE_QUERIES.md` - Useful investigation queries

## Common Themes Across Tickets

These patterns have emerged from completed migrations:

### Data access: OMS-first, Settlement fallback
Query OMS tables first (`party`, `party_attributes`, `party_contact`, `party_relationship`, `xwalk_bridge`). Only reach into Settlement when the data genuinely doesn't exist in OMS. Document gaps in `05-implementation/README.md` Known Migration Gaps table.

### Auth for QA: `factory/scripts/get-cognito-token.sh`
All QA scripts should source `factory/scripts/get-cognito-token.sh` for Cognito JWT tokens. Creds are in `project/secrets/appsettings.Development.json` under `Cognito.*`. No auth bypasses or dev handlers.

### snake_case: universal across all endpoints
UAT returns snake_case JSON. OMS `Program.cs` uses `SnakeCaseLower`. FixtureRecorder must use `SnakeCaseLower` for deserialization. Using `CamelCase` silently produces empty objects.

### SP replication: C# over raw SQL
Replicate stored procedure logic in C# rather than calling SPs directly. Enables SQLite unit testing, eliminates external SP dependency, works in all environments.

### QASeeder: must evolve with each endpoint
Each new endpoint may introduce new fixture `databaseState` fields. Update QASeeder data models and seeding logic to handle them. Backfill NULLs for non-nullable entity columns.

## OMS Skills Available

| Skill | Use for |
|-------|---------|
| `run-complete-work-workflow` | Opens PR to main, transitions Jira to Code Review |
| `validate-pr-readiness` | Final check before PR: review completion, branch base, artifacts |
| `generate-agent-handoff` | Produces agent_handoff.md from ticket state and artifact context |

## Definition of Done
- ✅ Reflection document created
- ✅ Knowledge documents updated
- ✅ Process READMEs improved
- ✅ Lessons captured for next migration

## Next step
Move to `09-done/` and celebrate! Then apply these learnings to the next ticket.
