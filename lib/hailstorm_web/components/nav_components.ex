defmodule HailstormWeb.NavComponents do
  @moduledoc false
  alias Phoenix.LiveView.JS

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

  @doc """
  <HailstormWeb.NavComponents.top_navbar active={"string"} />
  """
  attr :active, :string, required: true

  def top_navbar(assigns) do
    ~H"""
    <nav>
      <ul class="menu menu-horizontal w-full relative z-10 flex items-center gap-4 px-4 sm:px-6 lg:px-8 justify-end">
        <li>
          <div
            phx-hook="ServerClock"
            id="server_clock"
            title="Server Time"
            class="p-0 font-semibold text-lg hover:bg-inherit active:bg-inherit hover:cursor-default active:cursor-default active:text-inherit"
          >
            {DateTime.utc_now() |> Calendar.strftime("%H:%M")}
          </div>
        </li>
        <li>
          <button
            type="button"
            class="flex p-2 cursor-pointer rounded"
            phx-click={JS.dispatch("phx:toggle-theme")}
            title="Toggle light/dark theme"
            aria-label="Toggle light/dark theme"
          >
            <Fontawesome.icon
              icon="circle-half-stroke"
              style="solid"
              class="opacity-75 hover:opacity-100"
            />
          </button>
        </li>
        <li class={[@active == "home" && "menu-active"]}>
          <.link href={~p"/"}>Home</.link>
        </li>

        <li class={[@active == "scenarios" && "menu-active"]}>
          <.link href={~p"/scenarios"}>Scenarios</.link>
        </li>
      </ul>
    </nav>
    """
  end
end
