defmodule Runner do
  @moduledoc """
  Entry point for the factory runner.

      # Run until idle (all tickets done or blocked)
      Runner.run()

      # Run one ticket then stop
      Runner.run(one_shot: true)

      # Dry-run: print what would happen, don't invoke Claude
      Runner.run(dry_run: true)

      # Custom factory dir and Claude turn limit
      Runner.run(factory_dir: "/path/to/factory", max_turns: 50)
  """

  def run(opts \\ []) do
    if Keyword.get(opts, :dry_run, false) do
      dry_run(opts)
    else
      Runner.FactoryMachine.run(opts)
    end
  end

  defp dry_run(opts) do
    factory_dir =
      Keyword.get(opts, :factory_dir, Path.expand("../../factory", __DIR__))

    IO.puts("\n[dry-run] Scanning factory dir: #{factory_dir}\n")

    tickets = Runner.Ticket.find_all(factory_dir, opts)

    if tickets == [] do
      IO.puts("[dry-run] No tickets found.")
    else
      Enum.each(tickets, fn ticket ->
        guard_result = ticket.phase.guard(ticket)
        checkpoint = if ticket.phase.requires_checkpoint?(), do: " ⏸ checkpoint", else: ""

        IO.puts(
          "  #{ticket.id}  @  #{Runner.Ticket.stage_dir(ticket)}" <>
            "  guard=#{inspect(guard_result)}#{checkpoint}"
        )
      end)
    end
  end
end
