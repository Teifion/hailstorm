defmodule Hailstorm.Tachyon do
  @moduledoc """
  Functions related to Tachyon connections
  """

  def server_url(path, port \\ 4000) do
    "http://localhost:#{port}/hailstorm/#{path}"
  end

  # Hailstorm.Tachyon.get_user()
  def get_user do
    url = server_url("create_user")
    resp = Req.post!(url)

    if resp.status != 201 do
      raise "Error with create_user: #{inspect(resp.body)}"
    end

    %{
      "user" => %{"id" => user_id},
      "token" => %{"value" => token}
    } = resp.body

    %{user_id: user_id, token: token}
  end
end
