defmodule Hailstorm.Scenario do
  @moduledoc """
  Macro for scenarios and functions related to them.

  A scenario holds all the information related to executing itself, typically building
  behaviour through workers and their configuration.

  ### Overrides

  `initial_state/2` to alter the state at startup:
    - accept_logs: set to false to disable receipt of logs

    initial_state(default_state, keyword_args)


  `handle_worker_message/3` to handle receipt of messages from workers within the
  scenario.

    handle_worker_message(message, worker_user_id, scenario_state)

  """
  alias Hailstorm.Scenario.Recorder
  alias Hailstorm.Scenario.System

  @callback scenario :: Scenario

  @callback init_definition :: list()

  @enforce_keys [:name, :module]
  defstruct [
    :name,
    :module
  ]

  defmacro __using__(opts) do
    quote location: :keep, bind_quoted: [opts: opts] do
      @behaviour Hailstorm.Scenario

      alias Hailstorm.Scenario
      alias Hailstorm.Scenario.Recorder
      alias Hailstorm.Worker
      alias Phoenix.PubSub

      use GenServer

      def noreply(state), do: {:noreply, state}

      def handle_call(:logs, _from, state) do
        {:reply, state.logs, state}
      end

      def handle_cast({:log, %{message: _message, user_id: _user_id} = log}, state) do
        state
        |> add_log(log)
        |> noreply()
      end

      def handle_cast({:worker_message, user_id, message}, state) do
        handle_worker_message(message, user_id, state)
      end

      defp add_log(%{accept_logs: true} = state, log) when is_map(log) do
        new_logs = [{state.log_counter, log} | state.logs]

        PubSub.broadcast(Hailstorm.PubSub, state.topic, %{
          event: :log,
          log: log,
          id: state.log_counter
        })

        %{state | logs: new_logs, log_counter: state.log_counter + 1}
      end

      # If we pass in just a string to this then it's the scenario itself logging
      defp add_log(%{accept_logs: true} = state, message) do
        add_log(state, %{
          message: message,
          user_id: nil
        })
      end

      # If we're not accepting logs then don't do anything
      defp add_log(state, _log), do: state

      def init([%{scenario: scenario_data, params: params}]) do
        System.register_scenario(scenario_data.name)
        Recorder.register_scenario(scenario_data.name)

        # Put in default params where any are missing
        params =
          scenario_data.module.init_definition()
          |> Map.new(fn {key, field} ->
            value = Map.get(params, key, field[:default])
            {key, value}
          end)

        # Default initial state, can be overridden by the Scenario initial_state/1 function
        state = %{
          accept_logs: true,
          logs: [],
          log_counter: 0,
          result: nil,
          params: params,
          topic: Scenario.topic_name(scenario_data.name)
        }

        {:ok, initial_state(state)}
      end

      def start_link(init_args) do
        # you may want to register your server with `name: __MODULE__`
        # as a third argument to `start_link`
        GenServer.start_link(__MODULE__, [init_args])
      end

      def initial_state(state), do: state
      def handle_worker_message(_message, _user_id, state), do: {:noreply, state}

      defoverridable initial_state: 1, handle_worker_message: 3
    end
  end

  def list_scenarios do
    {:ok, module_list} = :application.get_key(:hailstorm, :modules)

    module_list
    |> Enum.filter(fn m ->
      Code.ensure_loaded(m)

      # If a module is renamed then the live-reload will
      # choke on this part saying the module is not available
      if Code.loaded?(m) do
        scenario_macro? =
          case m.__info__(:attributes)[:behaviour] do
            [] -> false
            nil -> false
            b -> Enum.member?(b, Hailstorm.Scenario)
          end

        scenario_macro? and function_exported?(m, :scenario, 0)
      end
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

  def start_scenario(scenario_module, params \\ %{}) do
    result =
      DynamicSupervisor.start_child(
        Hailstorm.TopLevelScenarioSupervisor,
        {Hailstorm.Scenario.Supervisor, %{module: scenario_module, params: params}}
      )

    case result do
      {:ok, _pid} ->
        result

      {:error, {:already_started, pid}} ->
        DynamicSupervisor.terminate_child(Hailstorm.TopLevelScenarioSupervisor, pid)
        start_scenario(scenario_module, params)

      other ->
        other
    end
  end

  defdelegate stop_scenario(name), to: Hailstorm.Scenario.System

  def count_workers do
    System.list_running_scenarios()
    |> Enum.map(&count_workers/1)
    |> Enum.sum()
  end

  def count_workers(name) do
    name
    |> System.via_worker_sup_name()
    |> DynamicSupervisor.count_children()
    |> Map.get(:workers)
  catch
    :error, {:noproc, _any} -> 0
    :exit, _reason -> 0
  end

  def get_logs(name) do
    name
    |> System.via_scenario_name()
    |> GenServer.call(:logs)
  catch
    :error, {:noproc, _any} -> []
    :exit, _reason -> []
  end

  def topic_name(scenario_name), do: "scenario:#{scenario_name}"
  def meta_topic_name(scenario_name), do: "scenario-meta:#{scenario_name}"
end
