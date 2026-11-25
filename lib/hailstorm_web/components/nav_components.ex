defmodule HailstormWeb.NavComponents do
  @moduledoc false
  use Phoenix.Component

  use Phoenix.VerifiedRoutes,
    endpoint: HailstormWeb.Endpoint,
    router: HailstormWeb.Router,
    statics: HailstormWeb.static_paths()

  @doc """
  A square link used on menu pages, typically as part of a grid layout div.

  <.menu_page_link
    icon="icon"
    url={~p""}
  >
    Text here
  </.menu_page_link>
  """
  attr :url, :string, required: true
  attr :icon, :string, required: true
  slot :inner_block, required: true

  def menu_page_link(assigns) do
    ~H"""
    <a href={@url} class="menu-link">
      <Fontawesome.icon icon={@icon} size="4x" /><br />
      <div class="mt-4 text-lg">{render_slot(@inner_block)}</div>
    </a>
    """
  end
end
