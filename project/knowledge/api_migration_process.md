# API Migration Process — Token Usage & Optimization

## Context

We are migrating 60+ REST endpoints.

I use a kanban-style directory structure and just move a "carrier" directory through the process, adding artifacts to the agents context as it moves through the process.

Claude Code is the primary development tool, with MCP servers providing direct database access (UAT ICM, UAT Settlement, UAT Contractors, OMS PostgreSQL) and Jira integration for ticket management.

## Pipeline Phases & Token Profile

### Phase 1: Research (02-research)

**What happens**: Claude reads the legacy controller/service/repository layers in the source repository, traces the full data flow, queries databases via MCP to understand schema relationships, and produces a feasibility assessment.

**Token drivers**:

- Reading legacy C# source files (controllers, services, repositories, DTOs)
- MCP database queries to Settlement (`tbl_ICS`, `tbl_ROLLUPS`, `tbl_clients`) and OMS (`party`, `party_attributes`, `xwalk_bridge`)
- Producing `research.md` with complete data flow documentation

**Optimization opportunities**:

- Include DDLs of relevant schemas into a resources directory
- Consolidate previous research into a `legacy-patterns.md` mapping common legacy patterns in legacy databases

### Phase 2: Recording (03-recording)

**What happens**: Claude creates fixture scenarios, configures the FixtureRecorder tool, runs it against UAT to capture real API responses with database state, and validates 50+ fixtures per endpoint.

**Token drivers**:

- MCP queries to find valid test contractors across migrated clients
- Writing/configuring `scenarios.json` with per-scenario `x-api-key` headers
- Creating/modifying FixtureRecorder C# code (new endpoint recorders, database state models)
- Validating fixture quality (non-null response density, correct GUID mappings)

**Optimization opportunities**:

- Maintain a shared pool of pre-validated contractor GUIDs with their `x-api-key` values — eliminates repetitive MCP lookups per endpoint
- Template the recorder subclass boilerplate so Claude only fills in the endpoint-specific database state queries
- Batch-validate fixtures with a standalone script instead of Claude reading each file

### Phase 3: Testing (04-testing)

**What happens**: Claude writes xUnit integration tests and comparison strategies that validate OMS output matches UAT fixtures field-by-field. Tests are expected to fail at this stage (no implementation yet).

**Token drivers**:

- Reading existing test patterns (`GetContractorTests.cs`) as templates
- Writing comparison strategies with PII redaction, date truncation, GUID case-insensitivity rules
- Writing failure report generators for debugging mismatches

**Optimization opportunities**:

- Use `dotnet new` templates for the test class / comparison strategy / failure report scaffolding instead of having Claude copy-paste and adapt
- The canonical template pattern already saves significant tokens vs. writing tests from scratch — could be extended with a code generator

### Phase 4: Implementation (05-implementation)

**What happens**: Claude implements the vertical-slice handler in OMS — entity models, services, controllers — to make all integration tests pass. This is the most token-intensive phase.

**Token drivers**:

- Reading OMS codebase patterns (existing services, DbContext, entities)
- Writing new C# code (entities, services, controllers, DTOs)
- Iterating on test failures — each failure requires MCP database investigation to determine if it's a code bug, comparison strategy issue, or data migration gap
- MCP queries to both databases to verify data correctness

**Optimization opportunities**:

- Consolidate research from OMS wiki, skills, and previous implementations to provide shorter summaries of patterns to implement without large greps/reads
- Pre-populate the `party_attributes` JSONB key inventory — a lot of implementation tokens are spent discovering what data is already in OMS vs. needs a Settlement fallback
- Run `dotnet test` with structured output so Claude parses failure summaries instead of reading full stack traces
- Add linter rules to tests to prevent loads of console writes during test passes (soaks up loads of tokens and makes tests noisy)
- The investigation decision tree (comparison bug → implementation bug → migration gap → corrupt data) already prevents wasted iterations — enforcing it strictly would help more

### Phase 5: QA (06-qa)

**What happens**: Claude runs curl-based tests against all recorded scenarios, performs exploratory testing (error cases, edge cases, performance), and produces `qa-results.md`.

**Token drivers**:

- Executing curl commands for 50+ scenarios
- Analyzing response diffs
- Exploratory testing beyond fixtures

**Optimization opportunities**:

- Generate `qa-tests.sh` automatically from `scenarios.json` + `fixtures.manifest` instead of having Claude write curl commands
- Diff responses programmatically and only feed Claude the failures — currently it reads every response
- Standardize exploratory test patterns (404/400/401 checks) into a reusable script
- Consider running this as a separate agent with minimal context

### Phase 6: Code Review (07-code-review)

**What happens**: Claude reviews all implementation code against the OMS standards checklist (authorization, architecture, code quality, naming, testing). Blockers and warnings are fixed in-place.

**Token drivers**:

- Reading all implementation files
- Checking against security/architecture/quality checklist
- Fixing issues found

**Optimization opportunities**:

- Run static analysis tools (`dotnet format`, Roslyn analyzers) before the Claude review pass to catch mechanical issues (naming, formatting) without using tokens
- Use a focused file list from `implementation.manifest` + `tests.manifest` instead of Claude discovering what to review
- Consider running this as a separate agent with minimal context (just the files to review + checklist) to reduce confirmation bias and context window size

### Phase 7: Reflection (08-reflection)

**What happens**: Claude documents technical discoveries, updates knowledge base, and improves process READMEs for future endpoints. Lowest token usage of all phases.

**Token drivers**:

- Summarizing learnings
- Updating shared knowledge documents

**Optimization opportunities**:

- Structure reflection as a checklist ("did we discover a new pattern? did a comparison rule change? did we find a migration gap?") so Claude doesn't open-endedly explore
- Feed reflection output directly into the research phase prompts for the next batch of endpoints — compound the savings
- Do reflection on a stage-by-stage basis

## MCP Integration 

Four MCP database servers provide direct SQL access:

| Server                  | Database        | Purpose                           |
| ----------------------- | --------------- | --------------------------------- |
| `mssql-uat-icm`         | ICM UAT         | Legacy identity/contact data      |
| `mssql-uat-settlement`  | Settlement UAT  | Financial data, stored procedures |
| `mssql-uat-contractors` | Contractors UAT | Legacy contractor records         |
| `postgres-oms`          | OMS Core        | Target migration database         |

**Without MCP**: Each database investigation requires context-switching to external tools, copy-pasting results back into the session, and re-establishing context. This wastes tokens on repeated context building.

**With MCP**: Claude queries databases inline, correlates results across systems in a single session, and makes decisions with complete information. A typical investigation (e.g., "why does this contractor's TIN not match?") takes one session instead of three.

Jira MCP (`atlassian`) enables inline ticket creation for discovered data migration bugs — no context switch needed.

```
├── 01-backlog
│   └── README.md
├── 02-research
│   └── README.md
├── 03-recording
│   └── README.md
├── 04-testing
│   └── README.md
├── 05-implementation
│   └── README.md
├── 06-qa
│   └── README.md
├── 07-code-review
│   └── README.md
├── 08-reflection
│   └── README.md
├── 09-done
│   └── README.md
├── 99-blocked
│   └── README.md
├── issues
│   └── README.md
├── knowledge
│   ├── AUTHORIZATION_PATTERN.md
│   ├── GUID_MIGRATION_STRATEGY.md
│   └── JSON_SERIALIZATION.md
├── README.md
└── scripts
    └── get-cognito-token.sh
```

