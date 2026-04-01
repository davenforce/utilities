# Endpoint Migration Factory

## Overview
A Kanban-style factory for migrating endpoints from legacy Contractors API to OMS.

## Philosophy
- **Test-Driven Development**: Write tests before implementation
- **Fixture-Based Testing**: Record real UAT responses as test fixtures
- **Incremental Migration**: One endpoint at a time
- **Documentation as Process**: Each stage has clear instructions

## Factory Stages

```
01-backlog        → Identify endpoints to migrate
02-research       → Research legacy code, assess feasibility
03-recording      → Record fixtures from UAT
04-testing        → Write integration tests
05-implementation → Implement endpoint in OMS
06-qa             → Autonomous curl-based QA testing
07-code-review    → Independent code review against OMS standards
08-reflection     → Capture learnings and improve process
09-done           → Archive completed migrations
99-blocked        → Endpoints blocked by dependencies/PII/etc
issues/           → Data migration bugs discovered during testing
```

## Workflow

1. **Create ticket** in `01-backlog/`
   - Extract OpenAPI spec
   - Create metadata.json

2. **Research** → Move to `02-research/`
   - Study legacy implementation
   - Feasibility analysis
   - **Decision point**: Continue or block?

3. **Record** → Move to `03-recording/`
   - Create fixture scenarios
   - Run FixtureRecorder against UAT
   - Commit fixtures to OMS

4. **Test** → Move to `04-testing/`
   - Write integration tests
   - Tests should fail (no implementation yet)

5. **Implement** → Move to `05-implementation/`
   - Create vertical slice handler per endpoint
   - Make integration tests pass
   - Verify UAT == OMS responses

6. **QA** → Move to `06-qa/`
   - Autonomous curl-based testing
   - All recorded scenarios must pass
   - Exploratory testing (error cases, edge cases, performance)
   - Cross-environment validation (UAT vs OMS)
   - Document results and issues

7. **Code Review** → Move to `07-code-review/`
   - Independent review against OMS standards checklist
   - Fix all blockers and warnings
   - Re-run tests to confirm no regressions

8. **Reflect** → Move to `08-reflection/`
   - Document what we learned
   - Capture technical discoveries in `knowledge/`
   - Update process READMEs with improvements
   - Create reflection document for continuous learning

9. **Complete** → Move to `09-done/`
   - Archive for reference

## Directory Structure

Each ticket moves through stages as a directory:
```
01-backlog/
  └── ENG-XXXXX/
      ├── metadata.json
      └── spec.json

02-research/
  └── ENG-XXXXX/
      ├── metadata.json
      ├── spec.json
      └── research.md

03-recording/
  └── ENG-XXXXX/
      ├── ...
      ├── scenarios.json
      └── fixtures.manifest

04-testing/
  └── ENG-XXXXX/
      ├── ...
      └── tests.manifest

05-implementation/
  └── ENG-XXXXX/
      ├── ...
      └── implementation.manifest

06-qa/
  └── ENG-XXXXX/
      ├── ...
      └── qa-results.md

07-code-review/
  └── ENG-XXXXX/
      ├── ...
      └── code-review.md

08-reflection/
  └── ENG-XXXXX/
      ├── ...
      └── ENG-XXXXX-reflection.md

09-done/
  └── ENG-XXXXX/
      └── (all artifacts)

99-blocked/
  └── ENG-XXXXX/
      └── (with blocker documentation)
```

## Output Location
- **Fixtures**: `OforceMacroServices/Tests/APITest/Fixtures/`
- **Tests**: `OforceMacroServices/Tests/APITest/`
- **Code**: `OforceMacroServices/Servers/API/`

The factory tracks the process; the actual code lives in OMS.

## OMS Cursor Skills

The OforceMacroServices repo has Cursor skills in `.cursor/skills/` that scaffold artifacts following OMS conventions. Each phase README lists the relevant skills, but the full set is:

| Skill | Description |
|-------|-------------|
| `create-entity` | EF Core entity for OMS_Core or ICM_Legacy |
| `create-service` | Interface + implementation (CQRS-lite) |
| `create-dto` | Request/response DTOs in BaseShared |
| `create-graphql-query` | HotChocolate query extension |
| `create-graphql-mutation` | HotChocolate mutation extension |
| `register-service` | Register service in Program.cs DI |
| `register-graphql` | Register GraphQL type in Program.cs |
| `create-test-service` | xUnit service tests (Moq, FluentAssertions) |
| `create-test-resolver` | GraphQL resolver unit tests |
| `create-blazor-page` | Blazor WebAssembly page (MudBlazor) |
| `run-context-workflow` | Initialize planning folder from Jira |
| `run-start-work-workflow` | Create branch, transition Jira to In Progress |
| `run-code-review` | Pre-PR code review against OMS standards |
| `validate-review-readiness` | Verify artifacts/branch/tests before review |
| `validate-pr-readiness` | Final check before PR creation |
| `validate-artifact` | Validate artifact existence and template compliance |
| `run-complete-work-workflow` | Open PR, transition Jira to Code Review |
| `generate-agent-handoff` | Produce agent_handoff.md from ticket context |
| `process-router` | OMS SDLC state machine — determines next allowed action |

## Templates
See `templates/` directory for file templates.

## Issues Directory

Data migration bugs discovered during fixture testing go in `issues/`.

**Finding busted data IS the point.** When fixtures fail due to data mismatches:

1. Investigate the root cause (see `04-testing/README.md`)
2. Document in `issues/` with SQL queries and expected behavior
3. Swap out the problematic fixture for a clean one
4. File Jira ticket for data team

Issues help track migration quality and inform future data fixes.

## Continuous Improvement

Update stage READMEs as we learn better practices.
