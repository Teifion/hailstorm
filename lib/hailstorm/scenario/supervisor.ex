defmodule Hailstorm.Scenario.Supervisor do
  @moduledoc false

  alias Hailstorm.Scenario

  use Supervisor

  def start_link(module) do
    name = module.scenario().name

    Supervisor.start_link(__MODULE__, module,
      name: Scenario.System.via_scenario_name(name)
    )
  end

  @impl Supervisor
  def init(scenario) do
    name = scenario.scenario().name

    Scenario.System.register_scenario(name)

    children = [
      {DynamicSupervisor,
       name: Scenario.System.via_worker_sup_name(name), strategy: :one_for_one},
      scenario
      # {Scenario.StartTask, scenario},
      # {Task,
      #  fn ->
      #    :timer.sleep(scenario.duration)
      #    Task.start(Scenario.System, :stop_scenario, [name])
      #  end}
    ]

    Supervisor.init(children, strategy: :one_for_one)
  end
end
