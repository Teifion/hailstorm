defmodule Hailstorm.Scenarios.IdleLoadTestScenario do
  @moduledoc """
  Connects to the server and then sits there idle.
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
end
