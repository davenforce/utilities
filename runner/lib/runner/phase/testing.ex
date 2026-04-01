defmodule Runner.Phase.Testing do
  @moduledoc """
  Phase 04 — Integration Tests

  Claude writes xUnit integration tests against the recorded fixtures.
  Tests should FAIL at this stage (no implementation exists yet).

  Guard: validates fixtures.manifest exists and is complete.
  """

  use Runner.Phase, stage_dir: "04-testing", state_key: :testing

  @impl Runner.Phase
  def system_prompt(factory_dir) do
    json_knowledge = Runner.Phase.load_knowledge(factory_dir, "JSON_SERIALIZATION.md")

    """
    # Role

    You are a test writer. Your job is to create fixture comparison tests that validate
    OMS responses match recorded UAT fixtures. Tests WILL fail at this stage — that's TDD.

    # Instructions

    ## Step 1: Read fixtures.manifest

    The manifest tells you where fixtures live, the scenarios file, and the recorder file.
    Read several fixture files to understand the response structure.

    ## Step 2: Copy the canonical test template

    The ONLY test pattern is fixture comparison. Copy `GetContractorTests.cs` exactly.
    Find it at: `OforceMacroServices/Tests/APITest/Integration/GetContractorTests.cs`

    Adapt ONLY these things:
    - Class name
    - Fixtures directory path
    - Endpoint path template
    - Comparison strategy class name

    DO NOT invent other test structures, mocks, or hand-crafted assertions.

    ## Step 3: Create comparison strategy

    Create `{Endpoint}ComparisonStrategy.cs` with field-by-field rules:

    - **PII fields** (SSN, DL, TIN): Compare last 4 chars only
    - **Email**: Compare username only, case-insensitive
    - **GUIDs**: Case-insensitive comparison
    - **Dates**: Truncate to seconds before comparing
    - **Strings**: Case-insensitive for most fields

    ## Step 4: Create failure report class

    Copy `ContractorTestFailureReport.cs`, update class name and output subdirectory.

    ## Step 5: Create unit test class

    Create `Get{Endpoint}UnitTests.cs` that seeds in-memory SQLite from fixture
    `databaseState` and calls the service directly. These will be skipped until
    the implementation phase.

    ## Step 6: Write tests.manifest

    Write `tests.manifest` to the ticket directory as JSON:
    ```json
    {
      "comparison_strategy": "<absolute path to comparison strategy .cs>",
      "discrepancy_report": "<absolute path to failure report .cs>",
      "unit_test": "<absolute path to unit test .cs>",
      "integration_test": "<absolute path to integration test .cs>"
    }
    ```

    All four files must exist.

    # Critical Rules

    - **Fixtures ARE the spec.** Compare OMS output against fixtures. Nothing else.
    - **Tests SHOULD fail** at this stage. That's expected and correct.
    - **snake_case fields**: OMS must return snake_case JSON to match fixtures.
    - **x-api-key required**: Every fixture has headers.x-api-key that tests must apply.
    - **Finding busted data IS the point.** Never delete a fixture because it fails.

    # JSON Serialization Knowledge
    #{json_knowledge}

    #{Runner.Phase.mcp_tools_section()}

    # Investigation workflow (for future reference — tests fail now, investigate in implementation)

    ```
    test fails → comparison strategy bug? → fix strategy
               → OMS code bug? → fix handler
               → data migration gap? → document, file Jira, keep fixture
               → UAT data corrupt? → skip in scenarios.json (LAST RESORT)
    ```
    """
  end

  @impl Runner.Phase
  def task_prompt(ticket) do
    Runner.Phase.default_task_prompt(ticket)
  end

  @default_min_fixture_count 5

  @impl Runner.Phase
  def guard(ticket) do
    manifest_path = Path.join(ticket.path, "fixtures.manifest")
    min_fixtures = get_in(ticket.metadata, ["min_fixtures"]) || @default_min_fixture_count

    with {:ok, raw}            <- File.read(manifest_path),
         {:ok, manifest}       <- Jason.decode(raw),
         {:ok, fixtures_dir}   <- fetch_key(manifest, "fixtures_dir"),
         {:ok, scenarios_file} <- fetch_key(manifest, "scenarios_file"),
         {:ok, recorder_file}  <- fetch_key(manifest, "recorder_file"),
         :ok                   <- assert_dir(fixtures_dir),
         :ok                   <- assert_file(scenarios_file),
         :ok                   <- validate_scenarios(scenarios_file),
         :ok                   <- assert_file(recorder_file),
         {:ok, fixture_files}  <- list_json_files(fixtures_dir),
         :ok                   <- assert_min_count(fixture_files, min_fixtures),
         :ok                   <- validate_all_fixtures(fixture_files) do
      :ok
    else
      {:error, :enoent}              -> {:error, "fixtures.manifest not found in #{ticket.path}"}
      {:error, %Jason.DecodeError{}} -> {:error, "fixtures.manifest is not valid JSON"}
      {:error, reason}               -> {:error, reason}
    end
  end

  # ---------------------------------------------------------------------------
  # Guard helpers
  # ---------------------------------------------------------------------------

  defp fetch_key(map, key) do
    case Map.fetch(map, key) do
      {:ok, val} when is_binary(val) and val != "" ->
        {:ok, val}

      _ ->
        {:error, "fixtures.manifest missing required field: \"#{key}\""}
    end
  end

  defp assert_dir(path) do
    if File.dir?(path),
      do: :ok,
      else: {:error, "fixtures_dir does not exist: #{path}"}
  end

  defp assert_file(path) do
    if File.exists?(path),
      do: :ok,
      else: {:error, "file does not exist: #{path}"}
  end

  defp list_json_files(dir) do
    case File.ls(dir) do
      {:ok, entries} ->
        files =
          entries
          |> Enum.filter(&String.ends_with?(&1, ".json"))
          |> Enum.map(&Path.join(dir, &1))

        {:ok, files}

      {:error, reason} ->
        {:error, "cannot read fixtures_dir (#{reason}): #{dir}"}
    end
  end

  defp assert_min_count(files, min) do
    count = length(files)

    if count >= min,
      do: :ok,
      else: {:error, "only #{count} fixtures found — need at least #{min} (set min_fixtures in metadata.json to override)"}
  end

  defp validate_scenarios(scenarios_file) do
    with {:ok, raw}       <- File.read(scenarios_file),
         {:ok, scenarios} <- Jason.decode(raw) do
      scenarios
      |> Enum.reject(& &1["skip"])
      |> Enum.reduce_while(:ok, fn scenario, :ok ->
        name = scenario["scenarioName"] || "(unnamed)"
        api_key = get_in(scenario, ["headers", "x-api-key"])

        if is_binary(api_key) and api_key != "" do
          {:cont, :ok}
        else
          {:halt, {:error, "scenario #{name} is missing headers.x-api-key"}}
        end
      end)
    else
      {:error, %Jason.DecodeError{}} -> {:error, "#{Path.basename(scenarios_file)} is not valid JSON"}
      {:error, reason}               -> {:error, "cannot read scenarios file (#{reason})"}
    end
  end

  defp validate_all_fixtures(files) do
    Enum.reduce_while(files, :ok, fn path, :ok ->
      case validate_fixture(path) do
        :ok -> {:cont, :ok}
        error -> {:halt, error}
      end
    end)
  end

  defp validate_fixture(path) do
    name = Path.basename(path)

    with {:ok, raw}     <- File.read(path),
         {:ok, fixture} <- Jason.decode(raw),
         :ok            <- assert_field(fixture, "databaseState", name),
         :ok            <- assert_field(fixture, "expectedResponse", name),
         :ok            <- assert_response_density(fixture["expectedResponse"], name) do
      :ok
    else
      {:error, %Jason.DecodeError{}} -> {:error, "#{name} is not valid JSON"}
      {:error, reason}               -> {:error, reason}
    end
  end

  defp assert_field(fixture, field, filename) do
    if not is_nil(fixture[field]),
      do: :ok,
      else: {:error, "#{filename} missing #{field}"}
  end

  @min_non_null_ratio 0.75

  defp assert_response_density(response, filename) when is_map(response) do
    values = flat_values(response)
    total = length(values)

    if total == 0 do
      {:error, "#{filename} expectedResponse has no fields"}
    else
      non_null = Enum.count(values, &(not is_nil(&1)))
      ratio = non_null / total

      if ratio >= @min_non_null_ratio,
        do: :ok,
        else: {:error, "#{filename} expectedResponse only #{round(ratio * 100)}% non-null (need #{round(@min_non_null_ratio * 100)}%)"}
    end
  end

  defp assert_response_density(response, filename) when is_list(response) do
    values = Enum.flat_map(response, fn
      el when is_map(el) -> flat_values(el)
      el -> [el]
    end)

    total = length(values)

    if total == 0 do
      {:error, "#{filename} expectedResponse is an empty array"}
    else
      non_null = Enum.count(values, &(not is_nil(&1)))
      ratio = non_null / total

      if ratio >= @min_non_null_ratio,
        do: :ok,
        else: {:error, "#{filename} expectedResponse only #{round(ratio * 100)}% non-null (need #{round(@min_non_null_ratio * 100)}%)"}
    end
  end

  defp assert_response_density(_response, filename) do
    {:error, "#{filename} expectedResponse is not an object or array"}
  end

  defp flat_values(map) when is_map(map) do
    Enum.flat_map(map, fn {_k, v} ->
      case v do
        m when is_map(m) -> flat_values(m)
        l when is_list(l) -> Enum.flat_map(l, fn el -> if is_map(el), do: flat_values(el), else: [el] end)
        _ -> [v]
      end
    end)
  end
end
