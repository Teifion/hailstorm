defmodule HailstormWeb.ScenarioLive.Menu do
  @moduledoc false
  alias Hailstorm.ScenarioNew
  alias Hailstorm.Scenario.System

  use HailstormWeb, :live_view

  @impl Phoenix.LiveView
  def mount(_params, _session, %Socket{} = socket) do
    running_scenarios = System.list_running_scenarios()
    available_scenarios = ScenarioNew.list_scenarios()

    socket
    |> assign(running_scenarios: running_scenarios, available_scenarios: available_scenarios)
    |> ok()
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <div class="mb-4">
      <h3 class="text-xl font-bold">Running scenarios</h3>
      <.table id="scenarios-table" rows={@running_scenarios} table_class="table-sm table-hover">
        <:col :let={scenario} label="Name">{scenario.name}</:col>
      </.table>
    </div>

    <div class="mb-4">
      <h3 class="text-xl font-bold">Available scenarios</h3>
      <.table id="scenarios-table" rows={@available_scenarios} table_class="table-sm table-hover">
        <:col :let={scenario} label="Name">{scenario.name}</:col>
      </.table>
    </div>

    <div class="menu-grid">
      <.menu_page_link icon="fa-arrow-left" url={~p"/"}>
        Back
      </.menu_page_link>
    </div>
    """
  end
end
