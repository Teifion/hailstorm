defmodule Hailstorm.Scenario.Supervisor do
  @moduledoc false

  alias Hailstorm.Scenario

  use Supervisor

  def start_link(%{module: module} = args) do
    name = module.scenario().name

    Supervisor.start_link(
      __MODULE__,
      %{
        module: module,
        params: Map.get(args, :params, %{})
      },
      name: Scenario.System.via_scenario_supervisor_name(name)
    )
  end

  @impl Supervisor
  def init(%{module: scenario_module, params: params}) do
    name = scenario_module.scenario().name

    Scenario.System.register_scenario_supervisor(name)

    children = [
      {DynamicSupervisor,
       name: Scenario.System.via_worker_sup_name(name), strategy: :one_for_one},
      {scenario_module, %{scenario: scenario_module.scenario(), params: params}}
    ]

    Supervisor.init(children, strategy: :one_for_one)
  end
end
