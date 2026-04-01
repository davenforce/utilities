defmodule Runner.Ticket do
  @moduledoc """
  A factory ticket at a given stage. Handles discovery and directory moves.
  """

  @enforce_keys [:id, :phase, :path]
  defstruct [:id, :phase, :path, metadata: %{}]

  @type t :: %__MODULE__{
          id: String.t(),
          phase: module(),
          path: String.t(),
          metadata: map()
        }

  @doc """
  Scans the factory dir and returns all tickets that have work to do,
  sorted by pipeline order descending (finish what's furthest along first).
  """
  def find_all(factory_dir, opts \\ []) do
    only = Keyword.get(opts, :only)
    exclude = List.wrap(Keyword.get(opts, :exclude, []))
    Runner.Phase.all()
    |> Enum.with_index()
    |> Enum.flat_map(fn {phase, idx} ->
      stage_path = Path.join(factory_dir, phase.stage_dir())

      case File.ls(stage_path) do
        {:ok, entries} ->
          entries
          |> Enum.reject(&(&1 == "README.md"))
          |> Enum.filter(&File.dir?(Path.join(stage_path, &1)))
          |> Enum.map(fn ticket_id ->
            ticket_path = Path.join(stage_path, ticket_id)

            %__MODULE__{
              id: ticket_id,
              phase: phase,
              path: ticket_path,
              metadata: load_metadata(ticket_path)
            }
            # Attach sort index so we can sort below
            |> Map.put(:_sort_idx, idx)
          end)

        {:error, _} ->
          []
      end
    end)
    |> Enum.sort_by(& &1._sort_idx, :desc)
    |> Enum.map(&Map.delete(&1, :_sort_idx))
    |> then(fn tickets ->
      tickets
      |> Enum.reject(&(&1.id in exclude))
      |> then(fn ts -> if only, do: Enum.filter(ts, &(&1.id == only)), else: ts end)
    end)
  end

  @doc "The factory directory name for this ticket's current phase."
  def stage_dir(%__MODULE__{phase: phase}), do: phase.stage_dir()

  @doc """
  Advances the ticket to the next phase, moving its directory.
  Returns {:ok, updated_ticket} or {:error, reason}.
  """
  def advance(%__MODULE__{phase: phase} = ticket, factory_dir) do
    case Runner.Phase.next(phase) do
      nil ->
        # Last phase (reflection) → move to done
        dest = Path.join([factory_dir, "09-done", ticket.id])
        rename(ticket, dest, nil)

      next_phase ->
        dest = Path.join([factory_dir, next_phase.stage_dir(), ticket.id])
        rename(ticket, dest, next_phase)
    end
  end

  @doc "Moves ticket to 99-blocked."
  def block(%__MODULE__{} = ticket, factory_dir) do
    dest = Path.join([factory_dir, "99-blocked", ticket.id])
    rename(ticket, dest, nil)
  end

  # --- private ---

  defp rename(ticket, dest, new_phase) do
    case File.rename(ticket.path, dest) do
      :ok ->
        {:ok, %__MODULE__{ticket | path: dest, phase: new_phase}}

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp load_metadata(ticket_path) do
    meta_file = Path.join(ticket_path, "metadata.json")

    with {:ok, contents} <- File.read(meta_file),
         {:ok, map} <- Jason.decode(contents) do
      map
    else
      _ -> %{}
    end
  end
end
