defmodule Runner.Application do
  use Application

  require Logger

  @port 4567

  @impl Application
  def start(_type, _args) do
    factory_dir = Application.get_env(:runner, :factory_dir, default_factory_dir())
    Application.put_env(:runner, :factory_dir, factory_dir)

    children = [
      {Bandit, plug: Runner.Web, port: @port},
      %{id: Runner.State, start: {Agent, :start_link, [fn -> :idle end, [name: Runner.State]]}}
    ]

    opts = [strategy: :one_for_one, name: Runner.Supervisor]
    result = Supervisor.start_link(children, opts)
    Logger.info("[factory] HTTP server listening on http://localhost:#{@port}")
    Logger.info("[factory] Factory dir: #{factory_dir}")
    result
  end

  defp default_factory_dir do
    # Same default as FactoryMachine.init/1
    Path.expand("../../../factory", __DIR__)
  end
end
