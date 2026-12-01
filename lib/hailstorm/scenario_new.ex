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
      alias Phoenix.PubSub

      use GenServer

      def noreply(socket), do: {:noreply, socket}

      def handle_call(:logs, _from, state) do
        {:reply, state.logs, state}
      end

      def handle_cast({:log, message}, state) do
        new_logs = [{state.log_counter, message} | state.logs]
        new_state = %{state | logs: new_logs, log_counter: state.log_counter + 1}

        PubSub.broadcast(Hailstorm.PubSub, state.topic, %{
          event: :log,
          message: message,
          id: state.log_counter
        })

        new_state
        |> noreply()
      end

      # We expect to be adding more cast handlers in as we extend the scenario
      # functionality
      # def handle_cast(msg, state) do
      #   IO.puts "handle_cast"
      #   IO.inspect msg, label: "#{__MODULE__}:#{__ENV__.line}"
      #   IO.puts ""
      #   {:noreply, state}
      # end

      def init([scenario_data]) do
        System.register_scenario(scenario_data.name)

        state = %{
          logs: [],
          log_counter: 0,
          topic: ScenarioNew.topic_name(scenario_data.name)
        }

        {:ok, initial_state(state, scenario_data)}
      end

      def start_link(init_args) do
        # you may want to register your server with `name: __MODULE__`
        # as a third argument to `start_link`
        GenServer.start_link(__MODULE__, [init_args])
      end

      def initial_state(state, _args), do: state

      defoverridable initial_state: 2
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

  def get_logs(name) do
    name
    |> System.via_scenario_name()
    |> GenServer.call(:logs)
  end

  def topic_name(scenario_name), do: "scenario:#{scenario_name}"
end
