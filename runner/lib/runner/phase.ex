defmodule Runner.Phase do
  @moduledoc """
  Behaviour for factory phases. Each phase is a module that defines:

    - its stage directory name
    - its guard (pre-conditions before Claude runs)
    - whether it requires a human checkpoint
    - its Claude system prompt
    - its per-ticket task prompt

  Registry maps stage directory names and state machine atoms to modules.
  """

  alias Runner.Ticket

  @type guard_result :: :ok | {:error, String.t()}

  @callback stage_dir() :: String.t()
  @callback state_key() :: atom()

  @doc "Pre-conditions that must hold before Claude is invoked for this phase."
  @callback guard(ticket :: Ticket.t()) :: guard_result()

  @doc "True if a human must confirm before Claude runs. Default false."
  @callback requires_checkpoint?() :: boolean()

  @doc "Prompt shown to the human at a checkpoint gate."
  @callback checkpoint_prompt(ticket :: Ticket.t()) :: String.t()

  @doc "System prompt for Claude (usually loaded from the phase README)."
  @callback system_prompt(factory_dir :: String.t()) :: String.t()

  @doc "Per-ticket task prompt for Claude."
  @callback task_prompt(ticket :: Ticket.t()) :: String.t()

  # Optional default implementations
  defmacro __using__(opts) do
    dir = Keyword.fetch!(opts, :stage_dir)
    key = Keyword.fetch!(opts, :state_key)

    quote do
      @behaviour Runner.Phase

      @impl Runner.Phase
      def stage_dir, do: unquote(dir)

      @impl Runner.Phase
      def state_key, do: unquote(key)

      @impl Runner.Phase
      def guard(_ticket), do: :ok

      @impl Runner.Phase
      def requires_checkpoint?, do: false

      @impl Runner.Phase
      def checkpoint_prompt(ticket) do
        "\n⏸  Checkpoint — #{unquote(key)} for #{ticket.id}\n[Enter] proceed  |  [s] skip  |  [q] quit:  "
      end

      @impl Runner.Phase
      def system_prompt(factory_dir) do
        readme = Path.join([factory_dir, unquote(dir), "README.md"])

        case File.read(readme) do
          {:ok, contents} ->
            contents

          {:error, _} ->
            "Work this factory stage. Read the ticket files to understand the task."
        end
      end

      @impl Runner.Phase
      def task_prompt(ticket) do
        Runner.Phase.default_task_prompt(ticket)
      end

      defoverridable guard: 1,
                     requires_checkpoint?: 0,
                     checkpoint_prompt: 1,
                     system_prompt: 1,
                     task_prompt: 1
    end
  end

  # ---------------------------------------------------------------------------
  # Registry
  # ---------------------------------------------------------------------------

  @phases [
    Runner.Phase.Research,
    Runner.Phase.Recording,
    Runner.Phase.Testing,
    Runner.Phase.Implementation,
    Runner.Phase.QA,
    Runner.Phase.CodeReview,
    Runner.Phase.Reflection
  ]

  @doc "All phases in pipeline order."
  def all, do: @phases

  @doc "All state keys in pipeline order."
  def state_keys, do: Enum.map(@phases, & &1.state_key())

  @doc "Look up a phase module by state key atom."
  def by_key(key), do: Enum.find(@phases, &(&1.state_key() == key))

  @doc "Look up a phase module by factory directory name."
  def by_dir(dir), do: Enum.find(@phases, &(&1.stage_dir() == dir))

  @doc "Returns the phase module that follows the given one, or nil."
  def next(phase) do
    idx = Enum.find_index(@phases, &(&1 == phase))

    case idx do
      nil -> nil
      i -> Enum.at(@phases, i + 1)
    end
  end

  # ---------------------------------------------------------------------------
  # Shared constants
  # ---------------------------------------------------------------------------

  @mcp_tools_section """
  # Available MCP Tools

  You have access to these MCP database tools. Use them to query real data.

  ## Database tools

  Use the `mcp_execute_query` variant for all SQL queries (NOT `mcp_SQL_execute_query`).

  | Tool | Database | Key tables |
  |------|----------|------------|
  | `mssql-uat-settlement` → `mcp_paginated_query` | Settlement (bbd_staging) | tbl_ICS, tbl_ROLLUPS, tbl_clients, tbl_IC_LOCATIONS |
  | `mssql-uat-contractors` → `mcp_paginated_query` | contractors_uat | Legacy contractors database |
  | `mssql-uat-icm` → `mcp_paginated_query` | ICM (icm_uat) | Phones, contacts, users, ICM_Clients, ICM_IndependentContractors |
  | `postgres-oms` → `query` | OMS PostgreSQL (oms_core) | party, xwalk_bridge, party_contact, party_address, party_attributes, party_relationship |

  **IMPORTANT for MSSQL**: Use `mcp_paginated_query` (NOT `mcp_execute_query`) — only paginated_query displays actual row data.
  Do NOT use `TOP N` with paginated_query (it conflicts with OFFSET); use `pageSize` parameter instead.

  ## Atlassian

  | Tool | Use for |
  |------|---------|
  | `atlassian` → `getJiraIssue` | Fetch Jira ticket details. **cloudId**: `ictherightway.atlassian.net` |
  | `atlassian` → `searchJiraIssuesUsingJql` | Search for related tickets. **cloudId**: `ictherightway.atlassian.net` |

  ## Connection failures

  If an MCP tool returns a **connection timeout** or **ETIMEDOUT** error, **stop and inform the user immediately**.
  They likely need to connect to VPN. Do NOT silently retry or work around it.

  **Use MCP tools proactively** — don't guess at data, query it. Verify assumptions with SQL.
  """

  def mcp_tools_section, do: @mcp_tools_section

  # ---------------------------------------------------------------------------
  # Shared helpers (called from phase modules via default implementations)
  # ---------------------------------------------------------------------------

  def default_task_prompt(ticket) do
    meta = format_metadata(ticket.metadata)
    file_listing = list_files(ticket.path)
    key_contents = inject_key_files(ticket.path)

    """
    ## Task

    Work ticket **#{ticket.id}** at stage **#{Ticket.stage_dir(ticket)}**.

    Ticket directory: `#{ticket.path}`

    ### Metadata

    #{meta}

    ### Files in ticket directory

    #{file_listing}

    #{key_contents}

    ---

    When you have completed all work for this stage, output exactly one of the
    following on its own line as the very last thing in your response:

        DECISION: advance
        DECISION: block reason=<concise reason>

    `advance` — stage complete, ticket is ready to move forward.
    `block`   — a dependency or blocker prevents completion.
    """
  end

  @doc "Load a knowledge file from factory/knowledge/ and return its contents."
  def load_knowledge(factory_dir, filename) do
    path = Path.join([factory_dir, "knowledge", filename])

    case File.read(path) do
      {:ok, contents} -> contents
      {:error, _} -> ""
    end
  end

  @doc "Load multiple knowledge files, each wrapped with a header."
  def load_knowledge_section(factory_dir, filenames) do
    filenames
    |> Enum.map(fn filename ->
      content = load_knowledge(factory_dir, filename)
      if content != "" do
        "### Knowledge: #{filename}\n\n#{content}"
      end
    end)
    |> Enum.reject(&is_nil/1)
    |> Enum.join("\n\n---\n\n")
  end

  @doc "Read a specific file from the ticket directory, returning empty string if missing."
  def read_ticket_file(ticket, filename) do
    path = Path.join(ticket.path, filename)

    case File.read(path) do
      {:ok, contents} -> contents
      {:error, _} -> ""
    end
  end

  # Inject contents of key ticket files so the agent doesn't waste turns reading them.
  # Only includes files that exist and are under 50KB.
  @key_files ~w(metadata.json research.md fixtures.manifest tests.manifest implementation.manifest qa-results.md code-review.md)
  @max_inject_size 50_000

  defp inject_key_files(path) do
    @key_files
    |> Enum.map(fn filename ->
      file_path = Path.join(path, filename)

      with {:ok, %{size: size}} <- File.stat(file_path),
           true <- size <= @max_inject_size,
           {:ok, contents} <- File.read(file_path) do
        """
        <file name="#{filename}">
        #{String.trim(contents)}
        </file>
        """
      else
        _ -> nil
      end
    end)
    |> Enum.reject(&is_nil/1)
    |> case do
      [] -> ""
      sections ->
        "### Key file contents\n\n" <> Enum.join(sections, "\n")
    end
  end

  defp list_files(path) do
    case File.ls(path) do
      {:ok, files} -> files |> Enum.sort() |> Enum.map_join("\n", &"  - #{&1}")
      _ -> "  (no files found)"
    end
  end

  defp format_metadata(meta) when map_size(meta) == 0, do: "  (no metadata.json)"

  defp format_metadata(meta) do
    Enum.map_join(meta, "\n", fn {k, v} -> "  - **#{k}**: #{v}" end)
  end
end
