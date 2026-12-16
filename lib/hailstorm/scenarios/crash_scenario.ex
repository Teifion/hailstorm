defmodule Hailstorm.Scenarios.CrashScenario do
  @moduledoc """
  Runs for a few seconds and raises an exception causing the process to crash and thus fail
  with a different exit status to the FlunkScenario
  """
  alias Hailstorm.Scenarios.CrashScenario

  use Hailstorm.Scenario

  @name "Crash scenario"

  @impl Scenario
  def scenario do
    %Scenario{
      name: @name,
      module: CrashScenario
    }
  end

  @definition []

  @impl Scenario
  def init_definition, do: @definition

  @impl GenServer
  def handle_info(:crash_scenario, state) do
    raise "Crash scenario crashes"

    state
    |> noreply()
  end

  def initial_state(state) do
    :timer.send_after(3000, :crash_scenario)

    state
  end
end
