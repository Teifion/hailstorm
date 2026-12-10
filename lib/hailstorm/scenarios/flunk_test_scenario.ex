defmodule Hailstorm.Scenarios.FlunkScenario do
  @moduledoc """
  Runs for a few seconds and flunks. Intended purely for testing CI/CD scaffolding.
  """
  alias Hailstorm.Scenarios.FlunkScenario

  use Hailstorm.Scenario

  @name "Flunk scenario"

  @impl Scenario
  def scenario do
    %Scenario{
      name: @name,
      module: FlunkScenario
    }
  end

  @impl GenServer
  def handle_info(:fail_scenario, state) do
    result = %{
      passed: false,
      exit: :normal
    }

    Recorder.record_result(@name, result)
    Scenario.stop_scenario(@name)

    state
    |> noreply()
  end

  def initial_state(state, _args) do
    :timer.send_after(3000, :fail_scenario)

    state
  end
end
