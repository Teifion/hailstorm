defmodule HailstormWeb.ScenarioLive.Definition do
  @moduledoc false
  alias Hailstorm.Scenario

  use HailstormWeb, :live_view

  @impl LiveView
  def mount(%{"scenario_name" => scenario_name}, _session, %Socket{} = socket) do
    socket
    |> assign(scenario_name: scenario_name)
    |> get_scenario_data()
    |> ok()
  end

  defp get_scenario_data(%Socket{assigns: %{scenario_name: scenario_name}} = socket) do
    scenario = Scenario.get_scenario(scenario_name)

    definition = scenario.module.init_definition()

    socket
    |> assign(scenario: scenario, definition: definition)
  end
end
