defmodule Hailstorm.Worker do
  alias Hailstorm.Scenario.System

  @callback name :: String

  @enforce_keys [:name]
  defstruct [
    :name
  ]

  defmacro __using__(opts) do
    quote location: :keep, bind_quoted: [opts: opts] do
      @behaviour Hailstorm.Worker

      alias Hailstorm.Worker

      use GenServer

      def noreply(socket), do: {:noreply, socket}
    end
  end

  def start_worker(scenario_name, worker_module, opts \\ []) do
    spec = %{
      id: worker_module,
      start: {worker_module, :start_link, [opts]},
      type: :worker,
      restart: :temporary
    }

    DynamicSupervisor.start_child(System.via_worker_sup_name(scenario_name), spec)
  end
end
