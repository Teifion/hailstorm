defmodule Hailstorm.Tachyon do
  @moduledoc """
  Functions related to Tachyon connections
  """

  def server_url(path) do
    "http://localhost:4000/hailstorm/#{path}"
  end

  # Hailstorm.Tachyon.get_user()
  def get_user do
    url = server_url("create_user")
    resp = Req.post!(url)

    if resp.status != 201 do
      raise "Error with create_user: #{inspect(resp.body)}"
    end

    IO.puts("")
    IO.inspect(resp.body, label: "#{__MODULE__}:#{__ENV__.line}")
    IO.puts("")

    %{
      "user" => %{"id" => user_id},
      "token" => %{"value" => token}
    } = resp.body

    %{user_id: user_id, token: token}
  end

  # def get_access_token() do
  #   resp = Req.post!(url, params: params, headers: headers)

  #   if resp.status != 200 do
  #     Logger.error("failed to refresh user #{user.id}: #{resp.status} - #{inspect(resp.body)}")
  #     raise "Error refreshing token for user #{user.id}: #{resp.body}"
  #   end
  # end

  # def connect() do
  #   user = get_user()
  #   token = get_access_token()

  #   conn_opts = [
  #     extra_headers: [
  #       {"authorization", "Bearer #{user.access_token}"},
  #       {"sec-websocket-protocol", "v0.tachyon"}
  #     ],
  #     socket_connect_timeout: 10_000,
  #     handle_initial_conn_failure: true,
  #     async: true
  #   ]
  # end
end
