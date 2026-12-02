defmodule Hailstorm.Workers.IdleWorker do
  @moduledoc """
  Connects to the server and then sits there idle.
  """

  use Hailstorm.Worker

  def name, do: "Idle worker"

  def handle_info(:do_log, state) do
    # Worker.log(state, "Message goes here #{:rand.uniform(1_000_000)}")

    {:ok, state}
  end

  # def handle_frame({:text, msg}, state) do
  #   parsed = Jason.decode!(msg)

  #   IO.puts("")
  #   IO.inspect(parsed, label: "#{__MODULE__}:#{__ENV__.line}")
  #   IO.puts("")

  #   {:ok, state}
  # end

  def handle_connected(state) do
    :timer.send_interval(1_000, :do_log)

    {:ok, state}
  end
end
