defmodule Hailstorm.Scenarios.SuccessScenario do
  @moduledoc """
  Runs for a second and marks as being complete

  Intended to be used as a way to test scaffolding around CI/CD or as simple a scenario
  for templating as reasonable.
  """
  alias Hailstorm.Scenarios.SuccessScenario

  use Hailstorm.Scenario

  @name "Success scenario"

  @impl Scenario
  def scenario do
    %Scenario{
      name: @name,
      module: SuccessScenario
    }
  end

  @definition []

  @impl Scenario
  def init_definition, do: @definition

  @impl GenServer
  def handle_info(:complete_scenario, state) do
    result = %{
      passed: true,
      exit: :normal
    }

    Recorder.record_result(@name, result)
    Scenario.stop_scenario(@name)

    state
    |> noreply()
  end

  def initial_state(state) do
    :timer.send_after(1000, :complete_scenario)

    state
  end
end
