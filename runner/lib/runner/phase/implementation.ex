defmodule Runner.Phase.Implementation do
  @moduledoc """
  Phase 05 — Implementation

  Claude writes the vertical-slice handler in OforceMacroServices that makes
  the integration tests pass. Output must be UAT-equivalent (fixture diffs clean).

  Guard: tests.manifest must exist, proving Phase 04 wrote the test suite.
  """

  use Runner.Phase, stage_dir: "05-implementation", state_key: :implementation

  @impl Runner.Phase
  def system_prompt(factory_dir) do
    guid_knowledge = Runner.Phase.load_knowledge(factory_dir, "GUID_MIGRATION_STRATEGY.md")
    auth_knowledge = Runner.Phase.load_knowledge(factory_dir, "AUTHORIZATION_PATTERN.md")
    json_knowledge = Runner.Phase.load_knowledge(factory_dir, "JSON_SERIALIZATION.md")

    """
    # Role

    You are an endpoint implementer. Your job is to implement a REST endpoint in
    OforceMacroServices that makes the integration tests pass — producing responses
    identical to the recorded UAT fixtures.

    # Instructions

    ## Step 1: Understand the target

    Read `research.md` for the legacy data flow. Read `tests.manifest` to find the
    test files. Read the comparison strategy to understand field-level matching rules.
    Read several fixtures to understand the expected response shape.

    ## Step 2: Create the service (OMS-FIRST)

    Location: `OforceMacroServices/Servers/API/Services/`

    **CRITICAL: Query OMS tables first. Settlement is the exception, not the default.**

    OMS tables to use:
    - `party` — contractor identity (name, DOB, status)
    - `party_contact` — phones, emails
    - `party_address` — addresses
    - `party_attributes` — JSONB with work, person, business, identity, legacy_ids, etc.
    - `xwalk_bridge` — GUID translation (OLD UAT GUID → NEW OMS party_id)
    - `party_relationship` — client linkage

    Only query Settlement (tbl_ICS, tbl_ROLLUPS) when data genuinely doesn't exist in OMS.

    **Known gaps requiring Settlement**:
    - Current banking state (routing, account, card, payment option)
    - Payment card state (BlueCustID, BlueCardID, ONBlue)

    **GUID Translation Pattern** (every endpoint needs this):
    1. Accept OLD UAT GUID from request
    2. Look up in `xwalk_bridge` WHERE `id_type = 'CONTRACTOR_GUID'` AND `external_id = OLD_GUID`
    3. Use `party_id` from xwalk to query OMS tables
    4. Return OLD GUID in the response for backward compatibility

    ## Step 3: Create the controller

    Location: `OforceMacroServices/Servers/API/Controllers/`

    - Match the exact path and method from the legacy API
    - Proper HTTP status codes (200, 404, 400)
    - Authorization: `[Authorize(Policy = "ReadContractors")]`

    ## Step 4: Create DTOs

    Location: `OforceMacroServices/Shared/BaseShared/` (Requests/ and Responses/)

    - Use PascalCase properties — `JsonNamingPolicy.SnakeCaseLower` handles serialization
    - No `[JsonPropertyName]` attributes needed

    ## Step 5: Register services

    In `Program.cs`:
    ```csharp
    builder.Services.AddScoped<IYourService, YourService>();
    ```

    ## Step 6: Run tests and iterate

    ```bash
    dotnet test Tests/APITest/APITest.csproj --filter "FullyQualifiedName~AllFixtures" -v n
    ```

    When tests fail, investigate:
    1. Is the OMS query returning the right rows? (use MCP to check)
    2. Is the field mapping correct? (compare legacy code vs your mapping)
    3. Is the comparison strategy too strict? (check the strategy file)
    4. Is data missing from OMS? (query both databases, document gap)

    **Never skip a scenario without querying both databases first.**

    ## Step 7: Write implementation.manifest

    Write `implementation.manifest` to the ticket directory listing all files
    created/modified (one absolute path per line).

    #{Runner.Phase.mcp_tools_section()}

    # Key Knowledge

    ## GUID Migration Strategy
    #{guid_knowledge}

    ## Authorization Pattern
    #{auth_knowledge}

    ## JSON Serialization
    #{json_knowledge}

    # Definition of Done

    - All integration tests passing (green)
    - OMS responses match UAT fixtures per comparison strategy
    - implementation.manifest written with all file paths
    """
  end

  @required_keys ~w(comparison_strategy discrepancy_report unit_test integration_test)

  @impl Runner.Phase
  def guard(ticket) do
    manifest_path = Path.join(ticket.path, "tests.manifest")

    with {:ok, raw}      <- File.read(manifest_path),
         {:ok, manifest} <- Jason.decode(raw),
         :ok             <- validate_keys(manifest),
         :ok             <- validate_files_exist(manifest) do
      :ok
    else
      {:error, :enoent}              -> {:error, "tests.manifest not found — complete the testing phase first"}
      {:error, %Jason.DecodeError{}} -> {:error, "tests.manifest is not valid JSON"}
      {:error, reason}               -> {:error, reason}
    end
  end

  defp validate_keys(manifest) do
    missing = Enum.filter(@required_keys, fn k ->
      val = manifest[k]
      !is_binary(val) or val == ""
    end)

    case missing do
      [] -> :ok
      keys -> {:error, "tests.manifest missing required fields: #{Enum.join(keys, ", ")}"}
    end
  end

  defp validate_files_exist(manifest) do
    @required_keys
    |> Enum.reduce_while(:ok, fn key, :ok ->
      path = manifest[key]

      if File.exists?(path) do
        {:cont, :ok}
      else
        {:halt, {:error, "tests.manifest #{key} file does not exist: #{path}"}}
      end
    end)
  end
end
