defmodule HailstormWeb.ClusterLive.Menu do
  @moduledoc false

  alias Hailstorm.Helpers.TeiserverHelper

  use HailstormWeb, :live_view

  @impl LiveView
  def mount(_params, _session, %Socket{} = socket) do
    socket
    |> get_cluster_data()
    |> ok()
  end

  defp get_cluster_data(socket) do
    nodes = TeiserverHelper.list_nodes()

    socket
    |> assign(nodes: nodes)
  end

  @impl LiveView
  def handle_event("refresh", _payload, socket) do
    nodes = TeiserverHelper.list_nodes()

    # For each node, ping a route to force a reload
    nodes
    |> Enum.each(fn %{"http" => port} ->
      TeiserverHelper.node_ping(port)
    end)

    socket
    |> assign(nodes: nodes)
    |> noreply()
  end

  @impl LiveView
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} site_menu_active={@site_menu_active}>
      <div class="p-4">
        <span class="btn btn-secondary" phx-click="refresh">
          Refresh cluster <Fontawesome.icon icon="sync" style="regular" />
        </span>
      </div>

      <.table id="nodes-table" rows={@nodes} table_class="table-sm table-hover mt-4">
        <:col :let={node} label="Name">{node["name"]}</:col>
        <:col :let={node} label="HTTP">{node["http"]}</:col>
        <:col :let={node} label="HTTPS">{node["https"]}</:col>
      </.table>

      <.back navigate={~p"/"}>Back</.back>
    </Layouts.app>
    """
  end
end
