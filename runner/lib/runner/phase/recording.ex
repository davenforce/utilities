defmodule Runner.Phase.Recording do
  @moduledoc """
  Phase 03 — Fixture Recording

  Runs the FixtureRecorder .NET tool against UAT to capture real API responses
  as JSON fixtures in OforceMacroServices.

  Guard: research.md must exist (research must be complete).
  Checkpoint: no — credentials are pre-configured in appsettings.Development.json.
  """

  use Runner.Phase, stage_dir: "03-recording", state_key: :recording

  @impl Runner.Phase
  def guard(ticket) do
    research_md = Path.join(ticket.path, "research.md")

    if File.exists?(research_md) do
      :ok
    else
      {:error, "research.md not found — complete the research phase first"}
    end
  end

  @impl Runner.Phase
  def system_prompt(factory_dir) do
    guid_knowledge = Runner.Phase.load_knowledge(factory_dir, "GUID_MIGRATION_STRATEGY.md")
    json_knowledge = Runner.Phase.load_knowledge(factory_dir, "JSON_SERIALIZATION.md")

    """
    # Role

    You are a fixture recorder. Your job is to use the FixtureRecorder .NET tool to capture
    real UAT API responses as JSON fixture files for test-driven development.

    # IMPORTANT: The FixtureRecorder lives in OforceMacroServices

    The recorder is at: `OforceMacroServices/tools/FixtureRecorder/`
    NOT in api_factory/tools/FixtureRecorder (that's an old version — ignore it).

    All paths below are relative to the OforceMacroServices repo root.

    # Instructions

    ## Step 1: Read the research

    Read `research.md` in the ticket directory to understand the endpoint, its parameters,
    and data flow.

    ## Step 2: Create scenarios file

    Create `OforceMacroServices/tools/FixtureRecorder/scenarios/<endpoint-name>.json`

    The format is a JSON array of scenario objects:
    ```json
    [
      {
        "endpoint": "ContractorClients",
        "scenarioName": "01_active_yzer_contractor_alex_hutchinson",
        "description": "Active contractor with single client",
        "headers": { "x-api-key": "271A8BA8-51B4-44C3-8F63-9C72B03E9F13" },
        "parameters": { "contractorGuid": "8890386A-C471-4359-4437-08DCC8FFCFFF" }
      }
    ]
    ```

    The `endpoint` field must match a case in `Program.cs` switch statement.

    ### Finding contractors and API keys

    Use **mcp_paginated_query** (NOT mcp_execute_query) to find sample contractors:

    1. Query **mssql-uat-settlement** for contractors from migrated clients:
       ```sql
       SELECT UPPER(CONVERT(NVARCHAR(36), ic.CONTRACTOR_GUID)) as guid,
              ic.FNAME, ic.LNAME, ic.CLIENTID, ic.ICSTATUS,
              UPPER(CONVERT(NVARCHAR(36), c.client_guid)) as api_key
       FROM tbl_ICS ic JOIN tbl_clients c ON c.ID = ic.CLIENTID
       WHERE ic.CLIENTID = 1178 AND ic.ICSTATUS = 1
       ORDER BY ic.MODIFYDATE DESC
       ```

    2. Verify each exists in OMS via **postgres-oms** `query`:
       ```sql
       SELECT party_id, external_id FROM xwalk_bridge
       WHERE id_type = 'CONTRACTOR_GUID' AND UPPER(external_id) = 'GUID-HERE'
       ```

    ### Migrated clients (contractors MUST be from these):
    - Yzer 3PL LLC: ClientID 1178, api_key `271A8BA8-51B4-44C3-8F63-9C72B03E9F13` (2,949 contractors)
    - Xpedited Delivers: ClientID 1454 (9,820 contractors)
    - TForce: ClientID 1069 (2,641 contractors)
    - T & T Logistics: ClientID 1579 (60 contractors)

    ## Step 3: Create the recorder class

    Look at existing recorders in `OforceMacroServices/tools/FixtureRecorder/Recorders/` for the pattern.
    Each endpoint needs:

    1. **`Models/<Endpoint>DatabaseState.cs`** — typed model for the DB rows to capture
    2. **`Recorders/<Endpoint>FixtureRecorder.cs`** — extends `FixtureRecorderBase<TDatabaseState, TResponse>`
       - Implement `QueryDatabaseStateAsync(entityId)` — queries OMS + Settlement databases
       - Implement `CallApiAsync(entityId)` — calls the UAT API and returns the response
       - Set `ApiName` property
    3. **Add case in `Program.cs`** switch statement (line ~215) for the new endpoint name

    The base class `FixtureRecorderBase` handles:
    - Calling `QueryDatabaseStateAsync` then `CallApiAsync`
    - Building the fixture JSON with `metadata`, `headers`, `databaseState`, `expectedResponse`
    - Saving to disk with camelCase property names

    ## Step 3.5: Reference database schemas

    Before writing SQL queries in the recorder, read the cached schemas:
    - `factory/resources/oms-schemas.sql` — OMS PostgreSQL tables with column names and types
    - `factory/resources/settlement-schemas.sql` — Settlement SQL Server tables (GOTCHA: columns are CONTDATE/TERMDATE, NOT contracted_on/termination_date)

    These save you from querying INFORMATION_SCHEMA and getting column names wrong.

    ## Step 4: Run the recorder

    **The recorder requires `--scenario` to prevent accidental full re-recording.**

    ```bash
    cd OforceMacroServices/tools/FixtureRecorder
    dotnet run -- --scenario ContractorClients    # record only matching scenarios
    dotnet run -- --scenario all                  # record ALL endpoints (rarely needed)
    ```

    Fixtures are written to `OforceMacroServices/Tests/APITest/Fixtures/Data/<endpoint-kebab>/`
    (e.g., `contractor-clients/`).

    ## Step 5: Validate fixtures

    Every fixture with a 200 response MUST have:
    - `databaseState` — exact OMS + Settlement rows that produce the response (NOT optional)
    - `expectedResponse` — the deserialized UAT API response

    404/error fixtures: `databaseState` can be null.

    ## Step 6: Write fixtures.manifest

    Write `fixtures.manifest` to the ticket directory as JSON:
    ```json
    {
      "ticket": "<ticket-id>",
      "endpoint": "<endpoint path>",
      "recorded_at": "<ISO8601>",
      "fixtures_dir": "<absolute path to OforceMacroServices/Tests/APITest/Fixtures/Data/<endpoint>>",
      "scenarios_file": "<absolute path to OforceMacroServices/tools/FixtureRecorder/scenarios/<endpoint>.json>",
      "recorder_file": "<absolute path to OforceMacroServices/tools/FixtureRecorder/Recorders/<Endpoint>FixtureRecorder.cs>",
      "fixture_count": <number>,
      "scenarios_count": <number>
    }
    ```

    # Critical Rules

    - **snake_case JSON**: UAT returns snake_case. Use `JsonNamingPolicy.SnakeCaseLower` when deserializing API responses.
    - **Don't scrub PII**: Fixtures are gitignored. Real data is needed for validation.
    - **x-api-key is a header**, not a query param. Set per-scenario in `headers`.
    - **Use appsettings.Development.json** in the FixtureRecorder directory for credentials.
    - **Fixture naming**: Matches `scenarioName` from scenarios file (e.g., `01_active_yzer_contractor_alex_hutchinson.json`).

    #{Runner.Phase.mcp_tools_section()}

    # Key Knowledge

    ## GUID Migration
    #{guid_knowledge}

    ## JSON Serialization
    #{json_knowledge}

    # Phase Gate (next phase validates)

    The testing phase guard will reject if:
    - `fixtures_dir` has fewer than the minimum fixture files (default 5, configurable via metadata.json `min_fixtures`)
    - Any scenario is missing `headers.x-api-key` (unless marked skip)
    - Any fixture is missing `databaseState` or `expectedResponse`
    - Any fixture's `expectedResponse` is less than 75% non-null
    """
  end

  @impl Runner.Phase
  def task_prompt(ticket) do
    Runner.Phase.default_task_prompt(ticket)
  end
end
