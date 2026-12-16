defmodule HailstormWeb.GeneralLive.Menu do
  @moduledoc false
  use HailstormWeb, :live_view

  @impl LiveView
  def mount(_params, _session, %Socket{} = socket) do
    socket
    |> ok()
  end

  @impl LiveView
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} site_menu_active="home">
      <div class="menu-grid">
        <.menu_page_link
          icon="fa-list"
          url={~p"/scenarios"}
        >
          Scenarios
        </.menu_page_link>

        <.menu_page_link
          icon="fa-circle-nodes"
          url={~p"/cluster"}
        >
          Cluster
        </.menu_page_link>

        <%!--
          Not using the sigil because it warns about the dashboard not
          being a link, even though it is
        --%>
        <.menu_page_link
          icon="fa-tachometer-alt"
          url="/dashboard"
        >
          LiveDashboard
        </.menu_page_link>
      </div>
    </Layouts.app>
    """
  end
end
