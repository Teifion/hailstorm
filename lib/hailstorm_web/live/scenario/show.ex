defmodule HailstormWeb.ScenarioLive.Show do
  @moduledoc false
  alias Hailstorm.ScenarioNew

  use HailstormWeb, :live_view

  @impl LiveView
  def mount(%{"scenario_name" => scenario_name}, _session, %Socket{} = socket) do
    socket
    |> assign(scenario_name: scenario_name)
    |> get_scenario_data()
    |> get_scenario_live_data()
    |> ok()
  end

  defp get_scenario_data(%Socket{assigns: %{scenario_name: scenario_name}} = socket) do
    scenario = ScenarioNew.get_scenario(scenario_name)

    socket
    |> assign(scenario: scenario)
  end

  defp get_scenario_live_data(%Socket{assigns: %{scenario_name: scenario_name}} = socket) do
    worker_count = ScenarioNew.count_workers(scenario_name)

    logs = [%{id: 2, value: "Test 2"}, %{id: 1, value: "Test 1"}]

    socket
    |> assign(worker_count: worker_count)
    |> stream(:logs, logs)
  end
end
