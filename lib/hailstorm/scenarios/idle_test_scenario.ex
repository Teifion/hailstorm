defmodule Hailstorm.Scenarios.IdleTestScenario do
  @moduledoc """
  Connects to the server and slowly adds more and more clients as an idle load test.
  """
  alias Hailstorm.Helpers.TeiserverHelper
  alias Hailstorm.Scenarios.IdleTestScenario
  alias Hailstorm.Workers.IdleWorker

  use Hailstorm.ScenarioNew

  @impl ScenarioNew
  def scenario do
    %ScenarioNew{
      name: "Idle test",
      module: IdleTestScenario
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
