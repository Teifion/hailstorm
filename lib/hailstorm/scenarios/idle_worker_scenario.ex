defmodule Hailstorm.Scenarios.IdleWorkerScenario do
  @moduledoc """
  Connects to the server and spawns a single worker per node to sit there idle.
  """
  alias Hailstorm.Helpers.TeiserverHelper
  alias Hailstorm.Scenarios.IdleWorkerScenario
  alias Hailstorm.Workers.IdleWorker

  use Hailstorm.Scenario

  @impl Scenario
  def scenario do
    %Scenario{
      name: "Idle test",
      module: IdleWorkerScenario
    }
  end

  @impl GenServer
  def handle_info(:create_workers, state) do
    TeiserverHelper.list_nodes()
    |> Enum.each(fn %{"https" => port, "name" => node} ->
      opts = [
        port: port,
        node: node
      ]

      Worker.start_worker(scenario().name, IdleWorker, opts)
    end)

    IO.puts("--- Workers created --")

    state
    |> noreply()
  end

  def initial_state(state, _args) do
    :timer.send_after(1000, :create_workers)

    state
  end
end
