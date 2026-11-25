defmodule Hailstorm.Scenarios.IdleLoadTestScenario do
  @moduledoc """
  Connects to the server and slowly adds more and more clients as an idle load test.
  """
  alias Hailstorm.Scenarios.IdleLoadTestScenario

  use Hailstorm.ScenarioNew

  @impl ScenarioNew
  def scenario do
    %ScenarioNew{
      name: "Idle load test",
      module: IdleLoadTestScenario
    }
  end

  def start_link(init_args) do
    # you may want to register your server with `name: __MODULE__`
    # as a third argument to `start_link`
    GenServer.start_link(__MODULE__, [init_args])
  end

  @impl GenServer
  def init(_args) do
    IO.puts ""
    IO.inspect "INIT"
    IO.puts ""

    {:ok, %{}}
  end
end
