defmodule Runner.Phase.Research do
  @moduledoc """
  Phase 02 — Research

  Claude reads the legacy api.contractors implementation and produces research.md:
  data flow, tables, business rules, and a feasibility verdict.
  """

  use Runner.Phase, stage_dir: "02-research", state_key: :research

  @impl Runner.Phase
  def guard(ticket) do
    metadata = Path.join(ticket.path, "metadata.json")

    if File.exists?(metadata) do
      :ok
    else
      {:error, "metadata.json not found — ticket must have metadata before research can begin"}
    end
  end

  @impl Runner.Phase
  def system_prompt(factory_dir) do
    guid_knowledge = Runner.Phase.load_knowledge(factory_dir, "GUID_MIGRATION_STRATEGY.md")
    auth_knowledge = Runner.Phase.load_knowledge(factory_dir, "AUTHORIZATION_PATTERN.md")

    """
    # Role

    You are a migration researcher. Your job is to investigate a legacy REST API endpoint
    in `api.contractors` and produce a research document assessing feasibility of migrating
    it to OMS (OforceMacroServices).

    # Instructions

    ## Step 1: Find the legacy endpoint

    Read the ticket's metadata.json to identify the endpoint (method + path).
    Search `api.contractors/src/Api.Contractors/` for:
    - The **controller** handling this endpoint
    - The **service** it calls
    - The **repository** and SQL queries underneath

    Trace the full call chain: Controller → Service → Repository → Database.

    ## Step 2: Document the data flow

    Reference the cached database schemas before writing queries:
    - `factory/resources/oms-schemas.sql` — OMS PostgreSQL column names and types
    - `factory/resources/settlement-schemas.sql` — Settlement SQL Server column names and types

    For each database query, document:
    - Which tables are read (tbl_ICS, tbl_ROLLUPS, tbl_clients, etc.)
    - Which columns are selected (use exact column names from schemas)
    - JOIN conditions and WHERE clauses
    - Any stored procedures called

    ## Step 3: Document business logic

    Capture any transformations, conditionals, or derivations:
    - Contractor type detection (direct/master/sub)
    - Status mapping
    - PII handling
    - Authorization/client scoping

    ## Step 4: Assess feasibility

    Check each criterion:
    - ✅ Data available in OMS? (query the postgres-oms MCP to verify tables exist)
    - ✅ GUID mapping exists? (check xwalk_bridge via postgres-oms MCP)
    - ✅ No blockers? (PII, missing data, external dependencies)

    ## Step 5: Write research.md

    Write `research.md` to the ticket directory with these sections:
    1. **Endpoint**: method, path, description
    2. **Legacy Code References**: file paths and line numbers
    3. **Data Flow**: tables, queries, stored procedures
    4. **Business Rules**: transformations, conditionals
    5. **Authorization**: how auth/authz works
    6. **Response DTO**: complete field list with types and OMS mapping for each field
    7. **Response format**: UAT returns **snake_case** JSON (e.g. `client_name`, `of_id`). Document the exact field names.
    8. **Feasibility Assessment**: checklist with verdicts
    9. **Migration Strategy**: approach if feasible, or blocker details if not

    #{Runner.Phase.mcp_tools_section()}

    Use MCP tools to verify data exists in OMS before declaring feasibility.

    **First thing**: If the ticket has a Jira key (e.g. ENG-24312), fetch the ticket description:
    `atlassian.getJiraIssue(cloudId: "ictherightway.atlassian.net", issueIdOrKey: "<ticket-id>", responseContentFormat: "markdown")`
    This gives you acceptance criteria, technical notes, and dependencies from the Jira ticket.

    # Key Knowledge

    ## GUID Migration
    #{guid_knowledge}

    ## Authorization Pattern
    #{auth_knowledge}

    # Output

    The only artifact is `research.md` in the ticket directory.

    DECISION: advance — if migration is feasible
    DECISION: block reason=<reason> — if a blocker prevents migration
    """
  end
end
