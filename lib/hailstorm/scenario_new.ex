defmodule Hailstorm.ScenarioNew do
  @moduledoc """
  Macro for scenarios and functions related to them.

  A scenario holds all the information related to executing itself, typically building
  behaviour through workers and their configuration.
  """
  alias Hailstorm.Scenario.System
  alias Hailstorm.ScenarioNew

  @callback scenario :: ScenarioNew

  @enforce_keys [:name, :module]
  defstruct [
    :name,
    :module
  ]

  defmacro __using__(opts) do
    quote location: :keep, bind_quoted: [opts: opts] do
      @behaviour Hailstorm.ScenarioNew

      alias Hailstorm.ScenarioNew
      alias Hailstorm.Worker

      use GenServer

      def noreply(socket), do: {:noreply, socket}
    end
  end

  def list_scenarios do
    {:ok, module_list} = :application.get_key(:hailstorm, :modules)

    module_list
    |> Enum.filter(fn m ->
      Code.ensure_loaded(m)

      scenario_macro? =
        case m.__info__(:attributes)[:behaviour] do
          [] -> false
          nil -> false
          b -> Enum.member?(b, Hailstorm.ScenarioNew)
        end

      scenario_macro? and function_exported?(m, :scenario, 0)
    end)
    |> Enum.map(fn module ->
      module.scenario()
    end)
  end

  def get_scenario(scenario_name) do
    list_scenarios()
    |> Enum.find(fn %{name: name} ->
      name == scenario_name
    end)
  end

  def start_scenario(scenario_module) do
    result =
      DynamicSupervisor.start_child(
        Hailstorm.TopLevelScenarioSupervisor,
        {Hailstorm.Scenario.Supervisor, scenario_module}
      )

    case result do
      {:ok, _pid} ->
        result

      {:error, {:already_started, pid}} ->
        DynamicSupervisor.terminate_child(Hailstorm.TopLevelScenarioSupervisor, pid)
        start_scenario(scenario_module)

      other ->
        other
    end
  end

  defdelegate stop_scenario(name), to: Hailstorm.Scenario.System

  def count_workers(name) do
    name
    |> System.via_worker_sup_name()
    |> DynamicSupervisor.count_children()
    |> Map.get(:workers)
  catch
    :error, {:noproc, _} -> 0
  end
end
