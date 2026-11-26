defmodule HailstormWeb.Layouts do
  @moduledoc """
  This module holds layouts and related functionality
  used by your application.
  """
  use HailstormWeb, :html

  # Embed all files in layouts/* within this module.
  # The default root.html.heex file contains the HTML
  # skeleton of your application, namely HTML headers
  # and other static content.
  embed_templates "layouts/*"

  def app(assigns) do
    ~H"""
    <div>
      <.live_component
        module={HailstormWeb.LiveComponents.CommandPalette}
        id="cmd-palette"
        scope={assigns[:scope]}
        extra_commands={assigns[:extra_commands]}
      />

      <HailstormWeb.NavComponents.top_navbar active={assigns[:site_menu_active]} />

      <.flash_group flash={@flash} />

      <main>
        <div class="px-3 my-0">
          {render_slot(@inner_block)}
        </div>
      </main>

      <footer class="footer mt-auto pt-2 pb-1 px-2">
        <div style="text-align: right;">
          &nbsp;
        </div>
      </footer>
    </div>
    """
  end

  @doc """
  Shows the flash group with standard titles and content.

  ## Examples

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "the map of flash messages"
  attr :id, :string, default: "flash-group", doc: "the optional id of flash container"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite" class="toast toast-top toast-end z-9999">
      <.flash id="flash-info" kind={:info} title="Information" role="alert" flash={@flash} />
      <.flash id="flash-success" kind={:success} title="Success!" role="alert" flash={@flash} />
      <.flash id="flash-warning" kind={:warning} title="Warning!" role="alert" flash={@flash} />
      <.flash id="flash-error" kind={:error} title="Error!" role="alert" flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title="We can't find the internet"
        phx-disconnected={show(".phx-client-error #client-error") |> JS.remove_attribute("hidden")}
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        Attempting to reconnect
      </.flash>
    </div>
    """
  end

  @doc """
  Provides dark vs light theme toggle based on themes defined in app.css.

  See <head> in root.html.heex which applies the theme before page load.
  """
  def theme_toggle(assigns) do
    ~H"""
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
    """
  end
end
