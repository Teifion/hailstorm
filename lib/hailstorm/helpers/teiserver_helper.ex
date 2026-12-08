defmodule Hailstorm.Helpers.TeiserverHelper do
  @moduledoc """
  A set of functions for interacting with Teiserver
  """

  alias Hailstorm.Tachyon

  @doc """
  List all the nodes in the cluster
  """
  def list_nodes do
    url = Tachyon.server_url("cluster")
    resp = Req.get!(url)

    case resp do
      %{status: 200, body: body} ->
        body
    end
  end

  @doc """
  We call a path on the node to tell liveview to refresh the page, allows us
  to get a live reload across a cluster when developing locally
  """
  def node_ping(port) do
    url = Tachyon.server_url("check", port)
    Req.get(url)
  end
end
