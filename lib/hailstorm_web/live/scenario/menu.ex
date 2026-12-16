defmodule HailstormWeb.ScenarioLive.Menu do
  @moduledoc false
  alias Hailstorm.Scenario
  alias Hailstorm.Scenario.Recorder
  alias Hailstorm.Scenario.System
  alias HailstormWeb.ScenarioLive.FormComponent

  use HailstormWeb, :live_view

  @impl LiveView
  def mount(_params, _session, %Socket{} = socket) do
    :timer.send_interval(5_000, :refresh_live_data)

    socket
    |> assign(definition: nil)
    |> get_scenario_data()
    |> ok()
  end

  # We need this or closing the modal will error, it doesn't actually do anything though
  @impl LiveView
  def handle_params(_params, _url, socket) do
    socket
    |> noreply()
  end

  @impl LiveView
  def handle_info(:refresh_live_data, socket) do
    socket
    |> get_scenario_data()
    |> noreply()
  end

  def handle_info({FormComponent, {:custom_scenario, scenario_name, params}}, socket) do
    scenario = Scenario.get_scenario(scenario_name)
    Scenario.start_scenario(scenario.module, params)

    socket
    |> push_navigate(to: ~p"/scenarios/show/#{scenario_name}")
    |> noreply()
  end

  defp get_scenario_data(socket) do
    running_scenarios = System.list_running_scenarios()
    available_scenarios = Scenario.list_scenarios()
    results = Recorder.get_results()

    socket
    |> assign(
      running_scenarios: running_scenarios,
      available_scenarios: available_scenarios,
      results: results
    )
  end

  @impl LiveView
  def handle_event("start-scenario", %{"scenario" => scenario_name} = params, socket) do
    scenario = Scenario.get_scenario(scenario_name)

    if scenario do
      Scenario.start_scenario(scenario.module)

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

  def handle_event("scenario-form", %{"scenario" => scenario_name} = _params, socket) do
    scenario = Scenario.get_scenario(scenario_name)

    if scenario do
      socket
      |> assign(definition: scenario.module.init_definition(), scenario_name: scenario_name)
      |> noreply()
    else
      socket
      |> put_flash(:error, "Unable to find scenario")
      |> noreply()
    end
  end

  def handle_event("stop-scenario", %{"scenario" => scenario_name}, socket) do
    Scenario.stop_scenario(scenario_name)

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

          <:col :let={scenario} label="Links">
            <a
              class="btn btn-sm btn-secondary btn-soft ml-4"
              href={~p"/scenarios/definition/#{scenario.name}"}
            >
              <Fontawesome.icon icon="code" style="regular" /> Definition
            </a>
          </:col>

          <:col :let={scenario} label="Actions">
            <span
              :if={not Enum.member?(@running_scenarios, scenario.name)}
              class="btn btn-sm btn-success me-4"
              phx-click="scenario-form"
              phx-value-scenario={scenario.name}
            >
              <Fontawesome.icon icon="keyboard" style="regular" /> Custom start
            </span>

            <span
              :if={Enum.member?(@running_scenarios, scenario.name)}
              class="btn btn-sm btn-error me-4"
              phx-click="stop-scenario"
              phx-value-scenario={scenario.name}
            >
              <Fontawesome.icon icon="square" style="solid" /> Stop scenario
            </span>

            <span
              :if={not Enum.member?(@running_scenarios, scenario.name)}
              class="btn btn-sm btn-success me-4"
              phx-click="start-scenario"
              phx-value-scenario={scenario.name}
            >
              <Fontawesome.icon icon="play" style="regular" /> Quick start
            </span>

            <span
              :if={not Enum.member?(@running_scenarios, scenario.name)}
              class="btn btn-sm btn-info me-4"
              phx-click="start-scenario"
              phx-value-scenario={scenario.name}
              phx-value-action="redirect"
            >
              <Fontawesome.icon icon="arrow-right" style="regular" /> Quick start &amp; show
            </span>
          </:col>
        </.table>
      </div>

      <div class="mb-4">
        <h3 class="text-xl font-bold">Results ({Enum.count(@results)})</h3>
        <.table id="results-table" rows={@results} table_class="table-sm table-hover">
          <:col :let={{scenario_name, _result}} label="Scenario">{scenario_name}</:col>
          <:col :let={{_scenario_name, result}} label="Pass?">
            <span :if={result.passed} class="text-success"><Fontawesome.icon
              icon="check"
              style="solid"
            /></span>
            <span :if={not result.passed} class="text-error"><Fontawesome.icon
              icon="times"
              style="solid"
            /></span>
          </:col>
          <:col :let={{_scenario_name, result}} label="Exit">{result.exit}</:col>
          <:col :let={{_scenario_name, result}} label="Other">
            {inspect(Map.drop(result, [:passed, :exit]))}
          </:col>
        </.table>
      </div>

      <.back navigate={~p"/"}>Back</.back>
    </Layouts.app>

    <.modal
      :if={@definition}
      id="scenario-modal"
      show
      on_cancel={JS.navigate(~p"/scenarios")}
    >
      <.live_component
        module={FormComponent}
        id={:new}
        title={@scenario_name}
        definition={@definition}
        patch={~p"/scenarios"}
      />
    </.modal>
    """
  end
end
