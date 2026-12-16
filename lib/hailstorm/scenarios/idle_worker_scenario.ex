defmodule Hailstorm.Scenarios.IdleWorkerScenario do
  @moduledoc """
  Connects to the server and spawns a single worker per node to sit there idle.
  """
  alias Hailstorm.Helpers.TeiserverHelper
  alias Hailstorm.Scenarios.IdleWorkerScenario
  alias Hailstorm.Workers.IdleWorker

  use Hailstorm.Scenario

  @name "Idle test"

  @impl Scenario
  def scenario do
    %Scenario{
      name: @name,
      module: IdleWorkerScenario
    }
  end

  @definition [
    workers_per_node: [
      label: "Workers per node",
      description: "The number of workers spawned for each node.",
      type: :non_neg_integer,
      default: 2
    ]
  ]

  @impl Scenario
  def init_definition, do: @definition

  @impl GenServer
  def handle_info(:create_workers, state) do
    TeiserverHelper.list_nodes()
    |> Enum.each(fn %{"https" => port, "name" => node} ->
      opts = [
        port: port,
        node: node
      ]

      Range.new(1, state.params[:workers_per_node])
      |> Enum.each(fn _idx ->
        Worker.start_worker(scenario().name, IdleWorker, opts)
      end)
    end)

    state
    |> noreply()
  end

  def initial_state(state) do
    :timer.send_after(1000, :create_workers)

    state
  end
end
