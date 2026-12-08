defmodule HailstormWeb.ScenarioLive.Menu do
  @moduledoc false
  alias Hailstorm.Scenario.System
  alias Hailstorm.ScenarioNew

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
  def handle_event("start-scenario", %{"scenario" => scenario_name} = params, socket) do
    scenario = ScenarioNew.get_scenario(scenario_name)

    if scenario do
      ScenarioNew.start_scenario(scenario.module)

      if params["action"] == "redirect" do
        socket
        |> push_navigate(to: ~p"/scenarios/show/#{scenario_name}")
        |> noreply()
      else
        socket
        |> put_flash(:info, "Scenario started")
        |> get_scenario_data()
        |> noreply()
      end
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
    <Layouts.app flash={@flash} site_menu_active={@site_menu_active}>
      <div class="mb-4">
        <h3 class="text-xl font-bold">Running scenarios</h3>
        <.table id="scenarios-table" rows={@running_scenarios} table_class="table-sm table-hover">
          <:col :let={scenario} label="Name">{scenario}</:col>
          <:action :let={scenario}>
            <a
              class="btn btn-sm btn-info"
              href={~p"/scenarios/show/#{scenario}"}
            >
              <Fontawesome.icon icon="eye" style="solid" /> Show
            </a>
          </:action>
        </.table>
      </div>

      <div class="mb-4">
        <h3 class="text-xl font-bold">Available scenarios</h3>
        <.table id="scenarios-table" rows={@available_scenarios} table_class="table-sm table-hover">
          <:col :let={scenario} label="Name">{scenario.name}</:col>
          <:col :let={scenario} label="Status">
            <span :if={Enum.member?(@running_scenarios, scenario.name)} class="text-success"><Fontawesome.icon
              icon="play"
              style="solid"
            /></span>
            <span :if={not Enum.member?(@running_scenarios, scenario.name)} class="text-error"><Fontawesome.icon
              icon="square"
              style="solid"
            /></span>
          </:col>
          <:action :let={scenario}>
            <span
              :if={Enum.member?(@running_scenarios, scenario.name)}
              class="btn btn-sm btn-error"
              phx-click="stop-scenario"
              phx-value-scenario={scenario.name}
            >
              <Fontawesome.icon icon="square" style="solid" /> Stop scenario
            </span>

            <span
              :if={not Enum.member?(@running_scenarios, scenario.name)}
              class="btn btn-sm btn-success"
              phx-click="start-scenario"
              phx-value-scenario={scenario.name}
            >
              <Fontawesome.icon icon="play" style="regular" /> Start scenario
            </span>

            <span
              :if={not Enum.member?(@running_scenarios, scenario.name)}
              class="btn btn-sm btn-info ml-4"
              phx-click="start-scenario"
              phx-value-scenario={scenario.name}
              phx-value-action="redirect"
            >
              <Fontawesome.icon icon="play" style="regular" />
              <Fontawesome.icon icon="arrow-right" style="regular" /> Start and show
            </span>
          </:action>
        </.table>
      </div>

      <.back navigate={~p"/"}>Back</.back>
    </Layouts.app>
    """
  end
end
