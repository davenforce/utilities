defmodule Runner.FactoryMachine do
  @moduledoc """
  The factory state machine. Built on `:gen_statem` (state_functions mode).

  States
  ------
  :idle               — scanning for work
  :research           — Phase 02 Claude session running
  :recording          — Phase 03 Claude session running
  :testing            — Phase 04 Claude session running
  :implementation     — Phase 05 Claude session running
  :qa                 — Phase 06 Claude session running
  :reflection         — Phase 07 Claude session running
  :checkpoint_pending — waiting for human confirmation at a gated phase

  Events (internal)
  -----------------
  :tick               — re-scan for work (sent by :idle)
  {:claude_done, decision, ticket}
                      — Claude finished; decision is {:advance} | {:block, reason}
  {:checkpoint_approved, ticket}
  {:checkpoint_skipped, ticket}
  :quit               — stop the machine
  """

  @behaviour :gen_statem

  require Logger

  alias ClaudeCode.Message.ResultMessage
  alias Runner.Ticket

  @tick_ms 500

  # Dirs Claude gets read/write access to. Paths relative to runner/ at compile time.
  @add_dirs [
    Path.expand("../"),
    Path.expand("../../OforceMacroServices"),
    Path.expand("../../api.contractors"),
    Path.expand("../../api.settlements")
  ]

  defstruct factory_dir: nil,
            opts: [],
            pending_ticket: nil,
            retries: %{}

  # ---------------------------------------------------------------------------
  # Public API
  # ---------------------------------------------------------------------------

  def start_link(opts \\ []) do
    :gen_statem.start_link(__MODULE__, opts, [])
  end

  def start(opts \\ []) do
    :gen_statem.start(__MODULE__, opts, [])
  end

  @doc "Runs the factory synchronously until idle (no work left) or stopped."
  def run(opts \\ []) do
    {:ok, pid} = start(opts)
    ref = Process.monitor(pid)

    receive do
      {:DOWN, ^ref, :process, ^pid, reason} ->
        {:stopped, reason}
    end
  end

  # ---------------------------------------------------------------------------
  # :gen_statem callbacks
  # ---------------------------------------------------------------------------

  @impl :gen_statem
  def callback_mode, do: :state_functions

  @impl :gen_statem
  def init(opts) do
    factory_dir =
      Keyword.get(opts, :factory_dir, Path.expand("../../../factory", __DIR__))

    data = %__MODULE__{factory_dir: factory_dir, opts: opts}
    {:ok, :idle, data, [{:next_event, :internal, :tick}]}
  end

  # ---------------------------------------------------------------------------
  # State: :idle — find the next ticket
  # ---------------------------------------------------------------------------

  def idle(:internal, :tick, data) do
    case Ticket.find_all(data.factory_dir, data.opts) do
      [] ->
        Logger.info("[factory] No tickets need work — idle.")
        stop_if_one_shot(data)

      [ticket | _] ->
        Logger.info("[factory] Next: #{ticket.id} @ #{Ticket.stage_dir(ticket)}")
        enter_phase(ticket, data)
    end
  end

  def idle(:state_timeout, :tick, data), do: idle(:internal, :tick, data)
  def idle(:cast, :quit, _data), do: {:stop, :normal}

  # ---------------------------------------------------------------------------
  # State: :checkpoint_pending — wait for human input
  # ---------------------------------------------------------------------------

  def checkpoint_pending(:internal, {:checkpoint_approved, ticket}, data) do
    do_run_phase(ticket, data)
  end

  def checkpoint_pending(:internal, {:checkpoint_skipped, ticket}, data) do
    Logger.info("[factory] Skipped #{ticket.id} at #{Ticket.stage_dir(ticket)}")
    tick(data)
  end

  def checkpoint_pending(:cast, :quit, _data), do: {:stop, :normal}

  # ---------------------------------------------------------------------------
  # Running phase states: :research | :recording | :testing |
  #                       :implementation | :qa | :reflection
  # ---------------------------------------------------------------------------

  # Claude finished — apply the decision
  def handle_phase_event(:internal, {:claude_done, {:advance}, ticket}, data) do
    Logger.info("[factory] #{ticket.id} → advance")

    case Ticket.advance(ticket, data.factory_dir) do
      {:ok, moved} ->
        Logger.info("[factory] Moved #{moved.id} to #{Ticket.stage_dir(moved)}")
        tick(data)

      {:error, reason} ->
        Logger.error("[factory] Could not advance #{ticket.id}: #{inspect(reason)}")
        tick(data)
    end
  end

  def handle_phase_event(:internal, {:claude_done, {:block, reason}, ticket}, data) do
    Logger.warning("[factory] #{ticket.id} → blocked: #{reason}")

    case Ticket.block(ticket, data.factory_dir) do
      {:ok, _} -> tick(data)
      {:error, r} -> Logger.error("[factory] Could not block #{ticket.id}: #{inspect(r)}") && tick(data)
    end
  end

  def handle_phase_event(:internal, {:claude_done, :no_decision, ticket}, data) do
    Logger.warning(
      "[factory] #{ticket.id} — Claude did not emit a DECISION line. " <>
        "Ticket left in place. Review #{ticket.path}"
    )

    tick(data)
  end

  def handle_phase_event(:cast, :quit, _data), do: {:stop, :normal}

  # Delegate all running-phase events to handle_phase_event/3
  for state <- [:research, :recording, :testing, :implementation, :qa, :code_review, :reflection] do
    def unquote(state)(type, event, data) do
      handle_phase_event(type, event, data)
    end
  end

  # ---------------------------------------------------------------------------
  # Private helpers
  # ---------------------------------------------------------------------------

  # Decide whether to run the phase or gate on a checkpoint first.
  defp enter_phase(ticket, data) do
    phase = ticket.phase

    case phase.guard(ticket) do
      {:error, reason} ->
        Logger.warning(
          "[factory] Guard failed for #{ticket.id} @ #{phase.stage_dir()}: #{reason}"
        )

        # Guard failed means pre-conditions are not met — something is wrong with
        # the ticket. Move it to blocked rather than looping forever.
        Ticket.block(ticket, data.factory_dir)
        tick(data)

      :ok ->
        if phase.requires_checkpoint?() do
          prompt = phase.checkpoint_prompt(ticket)
          IO.write(prompt)
          response = IO.gets("") |> String.trim() |> String.downcase()

          event =
            case response do
              "s" -> {:checkpoint_skipped, ticket}
              "q" -> :quit
              _ -> {:checkpoint_approved, ticket}
            end

          {:next_state, :checkpoint_pending, %{data | pending_ticket: ticket},
           [{:next_event, :internal, event}]}
        else
          do_run_phase(ticket, data)
        end
    end
  end

  # Invoke ClaudeCode synchronously and emit the result as an internal event.
  defp do_run_phase(ticket, data) do
    phase = ticket.phase
    state = phase.state_key()

    system_prompt = phase.system_prompt(data.factory_dir)
    task_prompt = phase.task_prompt(ticket)
    max_turns = Keyword.get(data.opts, :max_turns, 80)
    mcp_config = Path.join(data.factory_dir, "../.mcp.json") |> Path.expand()

    # Per-message timeout (resets each time Claude produces output)
    msg_timeout = Keyword.get(data.opts, :message_timeout, 300_000)
    # Overall session timeout (hard cap on total wall time)
    session_timeout = Keyword.get(data.opts, :session_timeout, 1_800_000)

    Logger.info("[factory] Running Claude for #{ticket.id} @ #{phase.stage_dir()} (session_timeout=#{div(session_timeout, 60_000)}m)")

    task = Task.async(fn ->
      {:ok, session} = ClaudeCode.start_link(
        system_prompt: system_prompt,
        add_dir: @add_dirs,
        permission_mode: :accept_edits,
        max_turns: max_turns,
        mcp_config: mcp_config,
        api_key: resolve_api_key(),
        timeout: msg_timeout,
        can_use_tool: fn tool, input ->
          log_tool(tool, input)
          :ok
        end
      )

      session_id = ClaudeCode.Session.session_id(session)
      record_session(ticket, phase, session_id)

      result =
        session
        |> ClaudeCode.stream(task_prompt)
        |> Enum.reduce(nil, fn
          %ResultMessage{} = r, _acc -> r
          _msg, acc -> acc
        end)
        |> case do
          %ResultMessage{is_error: true} = r -> {:error, r}
          %ResultMessage{} = r -> {:ok, r}
          nil -> {:error, :no_result}
        end

      ClaudeCode.stop(session)
      result
    end)

    result =
      case Task.yield(task, session_timeout) || Task.shutdown(task, :brutal_kill) do
        {:ok, result} -> result
        nil -> {:error, :session_timeout}
      end

    {decision, output_text} =
      case result do
        {:ok, response} ->
          text = to_string(response)
          log_tail(text)
          {parse_decision(text), text}

        {:error, reason} ->
          Logger.error("[factory] Claude error for #{ticket.id}: #{inspect(reason)}")
          {:no_decision, "ERROR: #{inspect(reason)}"}
      end

    persist_output(ticket, phase, output_text, decision)

    # Retry once on error or no_decision (but not if Claude explicitly blocked)
    retry_key = {ticket.id, phase.state_key()}
    retried? = Map.get(data.retries, retry_key, 0) >= 1

    case {decision, retried?} do
      {:no_decision, false} ->
        Logger.warning("[factory] No decision from #{ticket.id} — retrying once")
        data = %{data | retries: Map.put(data.retries, retry_key, 1)}
        # Re-enter the same phase (tick will pick up the same ticket)
        tick(data)

      _ ->
        # Clear retry counter on success or after exhausting retries
        data = %{data | retries: Map.delete(data.retries, retry_key), pending_ticket: nil}
        {:next_state, state, data,
         [{:next_event, :internal, {:claude_done, decision, ticket}}]}
    end
  end

  defp persist_output(ticket, phase, text, decision) do
    timestamp = DateTime.utc_now() |> DateTime.to_iso8601()
    stage = phase.stage_dir()
    decision_str = case decision do
      {:advance} -> "advance"
      {:block, reason} -> "block: #{reason}"
      :no_decision -> "NO DECISION EXTRACTED"
    end

    header = """
    <!-- Runner output: #{ticket.id} @ #{stage} | #{timestamp} | decision: #{decision_str} -->

    """

    filename = "#{stage}-output.md"
    path = Path.join(ticket.path, filename)
    File.write!(path, header <> text)
    Logger.info("[factory] Saved output to #{path}")
  rescue
    e ->
      Logger.error("[factory] Failed to persist output: #{inspect(e)}")
  end

  defp tick(data) do
    {:next_state, :idle, data, [{:state_timeout, @tick_ms, :tick}]}
  end

  defp stop_if_one_shot(data) do
    if Keyword.get(data.opts, :one_shot, false) do
      {:stop, :normal}
    else
      {:keep_state, data, [{:state_timeout, 5_000, :tick}]}
    end
  end

  # ---------------------------------------------------------------------------
  # Decision parsing
  # ---------------------------------------------------------------------------

  # Extracts a DECISION from Claude's output. Tolerates markdown formatting,
  # extra whitespace, backtick wrapping, and case variations.
  # Searches the entire text and takes the LAST match, since Claude often
  # restates decisions at the end.
  defp parse_decision(text) do
    # Strip markdown code fences and backticks that Claude sometimes wraps decisions in
    cleaned = text
      |> String.replace(~r/```[a-z]*\n?/, "")
      |> String.replace("`", "")

    # Collect all decision lines (take last one — Claude often has preamble then final answer)
    advance_matches = Regex.scan(~r/^\s*DECISION:\s*advance\s*$/mi, cleaned)
    block_matches = Regex.scan(~r/^\s*DECISION:\s*block\s+reason\s*=\s*(.+)$/mi, cleaned)

    cond do
      # If both appear, take whichever is later in the text
      advance_matches != [] and block_matches != [] ->
        last_advance_pos = last_match_pos(cleaned, ~r/^\s*DECISION:\s*advance\s*$/mi)
        last_block_pos = last_match_pos(cleaned, ~r/^\s*DECISION:\s*block\s+reason\s*=\s*(.+)$/mi)

        if last_block_pos > last_advance_pos do
          [_, reason] = List.last(block_matches)
          {:block, String.trim(reason)}
        else
          {:advance}
        end

      advance_matches != [] ->
        {:advance}

      block_matches != [] ->
        [_, reason] = List.last(block_matches)
        {:block, String.trim(reason)}

      true ->
        :no_decision
    end
  end

  defp last_match_pos(text, regex) do
    case Regex.scan(regex, text, return: :index) do
      [] -> -1
      matches -> matches |> List.last() |> hd() |> elem(0)
    end
  end

  # ---------------------------------------------------------------------------
  # API key resolution
  # ---------------------------------------------------------------------------

  defp resolve_api_key do
    # Claude Code stores the key via a helper script configured in api_key_settings.json.
    # Try the helper first, fall back to env var.
    helper = Path.expand("~/.claude/anthropic_key.sh")

    if File.exists?(helper) do
      case System.cmd("sh", [helper], stderr_to_stdout: true) do
        {key, 0} -> String.trim(key)
        _ -> System.get_env("ANTHROPIC_API_KEY")
      end
    else
      System.get_env("ANTHROPIC_API_KEY")
    end
  end

  # ---------------------------------------------------------------------------
  # Logging helpers
  # ---------------------------------------------------------------------------

  defp log_tool("Bash", %{"command" => cmd}) do
    Logger.info("[tool] Bash $ #{String.slice(cmd, 0, 120)}")
  end

  defp log_tool(name, %{"file_path" => path}) do
    Logger.info("[tool] #{name} #{path}")
  end

  defp log_tool(name, _), do: Logger.info("[tool] #{name}")

  defp log_tail(text) do
    tail = String.slice(text, -800, 800)
    Logger.info("[claude output tail]\n#{tail}")
  end

  # ---------------------------------------------------------------------------
  # Session tracking — links each phase run to its Claude transcript
  # ---------------------------------------------------------------------------

  defp record_session(ticket, phase, session_id) do
    sessions_path = Path.join(ticket.path, "sessions.json")

    sessions =
      case File.read(sessions_path) do
        {:ok, raw} -> Jason.decode!(raw)
        _ -> []
      end

    entry = %{
      "phase" => phase.stage_dir(),
      "session_id" => session_id,
      "started_at" => DateTime.utc_now() |> DateTime.to_iso8601()
    }

    File.write!(sessions_path, Jason.encode!(sessions ++ [entry], pretty: true))
    Logger.info("[factory] Session #{session_id} for #{ticket.id} @ #{phase.stage_dir()}")
  rescue
    e -> Logger.error("[factory] Failed to record session: #{inspect(e)}")
  end
end
