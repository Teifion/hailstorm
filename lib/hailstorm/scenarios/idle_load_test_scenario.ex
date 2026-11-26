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
    x = Worker.start_worker(scenario().name, IdleWorker)

    IO.puts("")
    IO.inspect(x, label: "#{__MODULE__}:#{__ENV__.line}")
    IO.puts("")

    state
    |> noreply()
  end

  def start_link(init_args) do
    # you may want to register your server with `name: __MODULE__`
    # as a third argument to `start_link`
    GenServer.start_link(__MODULE__, [init_args])
  end

  @impl GenServer
  def init(_args) do
    :timer.send_after(1000, :create_worker)

    {:ok, %{}}
  end
end
