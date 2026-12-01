defmodule Hailstorm.Scenarios.IdleTestScenario do
  @moduledoc """
  Connects to the server and slowly adds more and more clients as an idle load test.
  """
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

  # Hailstorm.Worker.start_worker("Idle test", Hailstorm.Workers.IdleWorker)
  @impl GenServer
  def handle_info(:create_worker, state) do
    Worker.start_worker(scenario().name, IdleWorker)

    IO.puts("--- Worker created --")

    state
    |> noreply()
  end

  def initial_state(state, _args) do
    :timer.send_after(1000, :create_worker)

    state
  end
end
