defmodule Hailstorm.Workers.IdleWorker do
  @moduledoc """
  Connects to the server and then sits there idle.
  """

  use Hailstorm.Worker

  @impl Worker
  def name, do: "Idle worker"

  @impl GenServer
  def handle_info(msg, state) do
    IO.puts ""
    IO.inspect {msg, state}, label: "#{__MODULE__}:#{__ENV__.line}"
    IO.puts ""

    (state + 1)
    |> noreply()
  end

  def start_link(init_args) do
    # you may want to register your server with `name: __MODULE__`
    # as a third argument to `start_link`
    GenServer.start_link(__MODULE__, [init_args])
  end

  @impl GenServer
  def init(_args) do
    :timer.send_interval(1000, :inc)

    {:ok, 0}
  end
end
