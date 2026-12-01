defmodule HailstormWeb.GeneralLive.Setup do
  @moduledoc false
  use HailstormWeb, :live_view

  @impl LiveView
  def mount(_params, _session, %Socket{} = socket) do
    :timer.send_after(5_000, :retry)

    socket
    |> ok()
  end

  @impl LiveView
  def handle_info(:retry, socket) do
    socket
    |> redirect(to: ~p"/scenarios")
    |> noreply()
  end

  @impl LiveView
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} site_menu_active="home">
      The server is not running or hailstorm is not enabled. <br /><br />
      We will automatically re-attempt connection every 5 seconds. <br /><br />

      <a href={~p"/scenarios"} class="btn btn-info">
        Try now
      </a>
    </Layouts.app>
    """
  end
end
