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

    # Instructions

    ## Step 1: Read the research

    Read `research.md` in the ticket directory to understand the endpoint, its parameters,
    and data flow.

    ## Step 2: Create or update scenarios

    Create a scenarios JSON file for the FixtureRecorder at:
    `tools/FixtureRecorder/scenarios/<endpoint-name>.json`

    Each scenario needs:
    ```json
    {
      "endpoint": "EndpointName",
      "scenarioName": "01_description_here",
      "description": "What this tests",
      "headers": { "x-api-key": "<client_guid for this contractor's client>" },
      "parameters": { "contractorGuid": "<UAT GUID>" }
    }
    ```

    ### Finding contractors and API keys

    Use MCP tools to find sample contractors:

    1. Query **mssql-uat-settlement** for active contractors from migrated clients:
       ```sql
       SELECT TOP 20 ic.CONTRACTOR_GUID, ic.FNAME, ic.LNAME, ic.ICSTATUS
       FROM tbl_ICS ic WHERE ic.CLIENTID = 1178 AND ic.ICSTATUS = 1
       ORDER BY ic.MODIFYDATE DESC
       ```

    2. Verify each exists in OMS via **postgres-oms**:
       ```sql
       SELECT party_id, external_id FROM xwalk_bridge
       WHERE id_type = 'CONTRACTOR_GUID' AND UPPER(external_id) = 'GUID-HERE'
       ```

    3. Get the x-api-key via **mssql-uat-settlement**:
       ```sql
       SELECT UPPER(CONVERT(NVARCHAR(36), c.client_guid)) AS api_key
       FROM tbl_ICS ic JOIN tbl_clients c ON c.ID = ic.CLIENTID
       WHERE ic.contractor_guid = 'GUID-HERE'
       ```

    ### Migrated clients (contractors MUST be from these):
    - Xpedited Delivers (ClientID 1454, 9820 contractors)
    - Yzer 3PL LLC (ClientID 1178, 2949 contractors)
    - TForce (ClientID 1069, 2641 contractors)
    - T & T Logistics LLC (ClientID 1579, 60 contractors)

    ## Step 3: Create the recorder class

    If a recorder doesn't exist for this endpoint, create one:
    1. `tools/FixtureRecorder/Models/<Endpoint>DatabaseState.cs` — typed model for DB rows
    2. `tools/FixtureRecorder/Recorders/<Endpoint>FixtureRecorder.cs` — extends FixtureRecorderBase
    3. Add case in `Program.cs` switch
    4. Implement `QueryDatabaseStateAsync` to capture relevant DB rows

    ## Step 4: Run the recorder

    ```bash
    cd tools/FixtureRecorder && dotnet run
    ```

    Fixtures are written to `Tests/APITest/Fixtures/Data/<endpoint-dir>/`.

    ## Step 5: Validate fixtures

    Every fixture with a 200 response MUST have:
    - `databaseState` — exact OMS + Settlement rows that produce the response (NOT optional)
    - `expectedResponse` — the UAT response

    404/error fixtures: `databaseState` can be null.

    ## Step 6: Write fixtures.manifest

    Write `fixtures.manifest` to the ticket directory as JSON:
    ```json
    {
      "ticket": "<ticket-id>",
      "endpoint": "<endpoint path>",
      "recorded_at": "<ISO8601>",
      "fixtures_dir": "<absolute path to fixtures dir>",
      "scenarios_file": "<absolute path to scenarios JSON>",
      "recorder_file": "<absolute path to recorder .cs file>",
      "fixture_count": <number>,
      "scenarios_count": <number>
    }
    ```

    # Critical Rules

    - **snake_case JSON**: UAT returns snake_case. Use `JsonNamingPolicy.SnakeCaseLower` in the recorder.
    - **Don't scrub PII**: Fixtures are gitignored. Real data is needed for validation.
    - **x-api-key is a header**, not a query param. Set per-scenario in `headers`.
    - **Use appsettings.Development.json**, not .envrc environment variables.
    - **Fixture naming**: `01_description.json`, `02_description.json`, etc.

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
