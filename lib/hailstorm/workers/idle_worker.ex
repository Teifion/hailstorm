defmodule Hailstorm.Workers.IdleWorker do
  @moduledoc """
  Connects to the server and then sits there idle.
  """

  use Hailstorm.Worker

  def name, do: "Idle worker"

  def handle_info(msg, state) do
    IO.puts("")
    IO.inspect(msg, label: "#{__MODULE__}:#{__ENV__.line}")
    IO.inspect(state)
    IO.puts("")

    {:ok, state}
  end

  def handle_frame({:text, msg}, state) do
    parsed = Jason.decode!(msg)

    IO.puts("")
    IO.inspect(parsed, label: "#{__MODULE__}:#{__ENV__.line}")
    IO.puts("")

    {:ok, state}
  end
end
