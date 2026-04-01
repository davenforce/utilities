defmodule Runner.Web do
  use Plug.Router

  require Logger

  plug Plug.Parsers, parsers: [:urlencoded, :json], json_decoder: Jason
  plug :match
  plug :dispatch

  # POST /run
  # Optional params: only=ENG-XXXXX, exclude=ENG-XXXXX
  post "/run" do
    if running?() do
      Logger.info("[factory] /run called but machine already running — skipping")
      send_resp(conn, 202, ~s({"status":"already_running"}))
    else
      opts = build_opts(conn.params)
      Logger.info("[factory] /run triggered via stop hook#{format_opts(opts)}")

      Task.start(fn ->
        set_running(true)
        Runner.FactoryMachine.run([one_shot: true] ++ opts)
        set_running(false)
      end)

      send_resp(conn, 202, ~s({"status":"started"}))
    end
  end

  # GET /status
  get "/status" do
    factory_dir = Application.get_env(:runner, :factory_dir)
    tickets = Runner.Ticket.find_all(factory_dir)

    body =
      Jason.encode!(%{
        running: running?(),
        pending_tickets: Enum.map(tickets, &%{id: &1.id, stage: Runner.Ticket.stage_dir(&1)})
      })

    send_resp(conn, 200, body)
  end

  # GET /next[?only=ENG-XXXXX&exclude=ENG-XXXXX]
  # Returns the next workable ticket with prompts, or {status: "idle"}.
  get "/next" do
    factory_dir = Application.get_env(:runner, :factory_dir)
    opts = build_opts(conn.params)
    tickets = Runner.Ticket.find_all(factory_dir, opts)

    body =
      case find_next_workable(tickets, factory_dir) do
        nil ->
          Jason.encode!(%{status: "idle"})

        {ticket, system_prompt, task_prompt, nil} ->
          Jason.encode!(%{
            status: "ready",
            ticket_id: ticket.id,
            stage: Runner.Ticket.stage_dir(ticket),
            system_prompt: system_prompt,
            task_prompt: task_prompt
          })

        {ticket, system_prompt, task_prompt, guard_error} ->
          Jason.encode!(%{
            status: "guard_failed",
            ticket_id: ticket.id,
            stage: Runner.Ticket.stage_dir(ticket),
            guard_error: guard_error,
            system_prompt: system_prompt,
            task_prompt: task_prompt
          })
      end

    send_resp(conn, 200, body)
  end

  # POST /decide  body: {ticket_id, decision: "advance"|"block", reason?: "..."}
  post "/decide" do
    factory_dir = Application.get_env(:runner, :factory_dir)
    ticket_id = conn.params["ticket_id"]
    decision = conn.params["decision"]

    tickets = Runner.Ticket.find_all(factory_dir)
    ticket = Enum.find(tickets, &(&1.id == ticket_id))

    if ticket do
      case decision do
        "advance" ->
          Runner.Ticket.advance(ticket, factory_dir)
          Logger.info("[factory] /decide → advanced #{ticket_id}")

        "block" ->
          reason = conn.params["reason"] || "blocked by agent"
          Runner.Ticket.block(ticket, factory_dir)
          Logger.warning("[factory] /decide → blocked #{ticket_id}: #{reason}")

        other ->
          Logger.warning("[factory] /decide unknown decision: #{other}")
      end

      send_resp(conn, 200, Jason.encode!(%{status: "ok"}))
    else
      send_resp(conn, 404, Jason.encode!(%{error: "ticket not found: #{ticket_id}"}))
    end
  end

  # GET /stop-check
  # Returns Claude Code Stop hook JSON: blocks stop if there's pending work.
  get "/stop-check" do
    factory_dir = Application.get_env(:runner, :factory_dir)
    tickets = Runner.Ticket.find_all(factory_dir)

    body =
      case find_next_workable(tickets, factory_dir) do
        nil ->
          ""

        {ticket, _system_prompt, _task_prompt, _guard_error} ->
          stage = Runner.Ticket.stage_dir(ticket)

          Jason.encode!(%{
            continue: false,
            stopReason:
              "Factory ticket #{ticket.id} @ #{stage} needs work. " <>
                "Fetch the full task with: curl -s http://localhost:4567/next"
          })
      end

    send_resp(conn, 200, body)
  end

  match _ do
    send_resp(conn, 404, "not found")
  end

  # --- state helpers ---

  defp running?, do: Agent.get(Runner.State, & &1) == :running
  defp set_running(true), do: Agent.update(Runner.State, fn _ -> :running end)
  defp set_running(false), do: Agent.update(Runner.State, fn _ -> :idle end)

  defp find_next_workable([], _factory_dir), do: nil

  defp find_next_workable([ticket | rest], factory_dir) do
    phase = ticket.phase

    case phase.guard(ticket) do
      :ok ->
        system_prompt = phase.system_prompt(factory_dir)
        task_prompt = phase.task_prompt(ticket)
        {ticket, system_prompt, task_prompt, nil}

      {:error, reason} ->
        Logger.warning("[factory] Guard failed for #{ticket.id} @ #{phase.stage_dir()}: #{reason}")
        # Try next ticket instead of returning the failed one
        find_next_workable(rest, factory_dir)
    end
  end

  defp build_opts(params) do
    []
    |> then(fn o -> if params["only"], do: [{:only, params["only"]} | o], else: o end)
    |> then(fn o -> if params["exclude"], do: [{:exclude, params["exclude"]} | o], else: o end)
  end

  defp format_opts([]), do: ""
  defp format_opts(opts), do: " #{inspect(opts)}"
end
