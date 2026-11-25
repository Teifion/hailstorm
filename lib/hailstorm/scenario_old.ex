defmodule Hailstorm.Scenario do
  @moduledoc """
  The old scenario method, will be removed as we migrate stuff over.
  """

  alias Hailstorm.Scenario.StartTask

  @enforce_keys [:name, :worker]
  defstruct [
    :name,
    :worker,
    worker_args: %{},
    vus: 1,
    duration: 10_000,
    rampup_duration: 0,
    rampup_step: 1
  ]

  def start_scenario(scenario) do
    result =
      DynamicSupervisor.start_child(
        Hailstorm.TopLevelScenarioSupervisor,
        {Hailstorm.Scenario.Supervisor, scenario}
      )

    case result do
      {:ok, _pid} ->
        result

      {:error, {:already_started, pid}} ->
        DynamicSupervisor.terminate_child(Hailstorm.TopLevelScenarioSupervisor, pid)
        start_scenario(scenario)

      other ->
        other
    end
  end

  defdelegate stop_scenario(name), to: Hailstorm.Scenario.System

  def add_more_workers(scenario) do
    StartTask.start_worker_task(scenario)
  end

  defdelegate list_running_scenarios(), to: Hailstorm.Scenario.System

  def count_workers do
    list_running_scenarios()
    |> Enum.map(&count_workers/1)
    |> Enum.sum()
  end

  def count_workers(%__MODULE__{} = scenario), do: count_workers(scenario.name)

  def count_workers(name) do
    name
    |> Hailstorm.Scenario.System.via_worker_sup_name()
    |> DynamicSupervisor.count_children()
    |> Map.get(:workers)
  catch
    :error, {:noproc, _} -> 0
  end
end
