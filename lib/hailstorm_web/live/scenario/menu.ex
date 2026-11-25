defmodule HailstormWeb.ScenarioLive.Menu do
  @moduledoc false
  alias Hailstorm.ScenarioNew
  alias Hailstorm.Scenario.System

  use HailstormWeb, :live_view

  @impl LiveView
  def mount(_params, _session, %Socket{} = socket) do
    socket
    |> get_scenario_data()
    |> ok()
  end

  defp get_scenario_data(socket) do
    running_scenarios = System.list_running_scenarios()
    available_scenarios = ScenarioNew.list_scenarios()

    socket
    |> assign(running_scenarios: running_scenarios, available_scenarios: available_scenarios)
  end

  @impl LiveView
  def handle_event("start-scenario", %{"scenario" => scenario_name}, socket) do
    scenario = socket.assigns.available_scenarios
    |> Enum.find(fn %{name: name} ->
      name == scenario_name
    end)

    if scenario do
      ScenarioNew.start_scenario(scenario.module)

      socket
      |> put_flash(:info, "Scenario started")
      |> get_scenario_data()
      |> noreply()
    else
      socket
      |> put_flash(:error, "Unable to find scenario")
      |> noreply()
    end
  end

  def handle_event("stop-scenario", %{"scenario" => scenario_name}, socket) do
    ScenarioNew.stop_scenario(scenario_name)

    socket
    |> put_flash(:info, "Scenario stopped")
    |> get_scenario_data()
    |> noreply()
  end

  @impl LiveView
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="mb-4">
        <h3 class="text-xl font-bold">Running scenarios</h3>
        <.table id="scenarios-table" rows={@running_scenarios} table_class="table-sm table-hover">
          <:col :let={scenario} label="Name">{scenario}</:col>
        </.table>
      </div>

      <div class="mb-4">
        <h3 class="text-xl font-bold">Available scenarios</h3>
        <.table id="scenarios-table" rows={@available_scenarios} table_class="table-sm table-hover">
          <:col :let={scenario} label="Name">{scenario.name}</:col>
          <:col :let={scenario} label="Status">
            <span class="text-success" :if={Enum.member?(@running_scenarios, scenario.name)}><Fontawesome.icon icon="play" style="solid" /></span>
            <span class="text-error" :if={not Enum.member?(@running_scenarios, scenario.name)}><Fontawesome.icon icon="square" style="solid" /></span>
          </:col>
          <:action :let={scenario}>
            <span
              class="btn btn-sm btn-error"
              phx-click="stop-scenario"
              phx-value-scenario={scenario.name}
              :if={Enum.member?(@running_scenarios, scenario.name)}
            >
              <Fontawesome.icon icon="square" style="solid" /> Stop scenario
            </span>

            <span
              class="btn btn-sm btn-success"
              phx-click="start-scenario"
              phx-value-scenario={scenario.name}
              :if={not Enum.member?(@running_scenarios, scenario.name)}
            >
              <Fontawesome.icon icon="play" style="regular" /> Start scenario
            </span>
          </:action>
        </.table>
      </div>

      <.back navigate={~p"/"}>Back</.back>
    </Layouts.app>
    """
  end
end
