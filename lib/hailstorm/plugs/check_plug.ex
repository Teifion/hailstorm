defmodule Hailstorm.Plugs.CheckPlug do
  @moduledoc """
  Used to check the status of the Teiserver before we try to interact with it
  through the UI.

  Currently hangs if the server is not running as it retries a few times and only
  reports if the server is up, ideally we'd like to provide more granular feedback
  to help guide people setting this up who are not server developers.
  """

  alias Hailstorm.Tachyon
  alias Phoenix.Controller
  alias Phoenix.LiveView
  alias Plug.Conn

  import Plug.Conn

  def init(_opts) do
    # opts
  end

  def call(%Conn{} = conn, _opts) do
    if check?() do
      conn
    else
      conn
      |> Controller.redirect(to: "/setup")
      |> halt()
    end
  end

  def on_mount(:default, _params, _session, socket) do
    if check?() do
      {:cont, socket}
    else
      {:halt, LiveView.redirect(socket, to: "/setup")}
    end
  end

  defp check?() do
    url = Tachyon.server_url("check")
    resp = Req.get!(url)

    if resp.status == 200 do
      true
    else
      false
    end
  end
end
