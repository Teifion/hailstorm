defmodule Hailstorm.Scenario.Recorder do
  @moduledoc """
  A GenServer used to store results of scenarios.
  """

  alias Hailstorm.Scenario
  alias Hailstorm.ScenarioRegistry
  alias Phoenix.PubSub

  use GenServer

  @impl GenServer
  def handle_cast({:register_result, scenario_name, result}, state) do
    state
    |> register_result(scenario_name, result)
    |> noreply()
  end

  def handle_cast({:register_scenario, scenario_name, pid}, state) do
    ref = Process.monitor(pid)

    data = %{
      start_time: System.monotonic_time(),
      ref: ref
    }

    state
    |> put_in([:running, scenario_name], data)
    |> noreply()
  end

  @impl GenServer
  def handle_info({:DOWN, ref, :process, _pid, reason}, state) do
    result =
      state.running
      |> Enum.find(fn {_name, scenario} ->
        scenario.ref == ref
      end)

    # If the scenario is meant to still be running then it's stopped unexpectedly so
    # we need to track that differently
    case result do
      {scenario_name, %{} = _scenario} ->
        # Stop the scenario, otherwise we keep restarting it
        # TODO add options to allow scenarios to retry
        Scenario.stop_scenario(scenario_name)

        scenario_result = %{passed: false, exit: :error, reason: reason}

        state
        |> register_result(scenario_name, scenario_result)
        |> noreply()

      nil ->
        noreply(state)
    end
  end

  @impl GenServer
  def handle_call(:get_results, _from, state) do
    {:reply, state.results, state}
  end

  def handle_call({:get_result, scenario_name}, _from, state) do
    {:reply, Map.get(state.results, scenario_name, nil), state}
  end

  def start_link(init_args) do
    GenServer.start_link(__MODULE__, [init_args])
  end

  @impl GenServer
  def init(_args) do
    Registry.register(ScenarioRegistry, :recorder, nil)

    {:ok,
     %{
       results: %{},
       running: %{},
       listeners: %{}
     }}
  end

  def register_scenario(scenario_name) do
    via_registry()
    |> GenServer.cast({:register_scenario, scenario_name, self()})
  end

  def record_result(scenario_name, result) do
    via_registry()
    |> GenServer.cast({:register_result, scenario_name, result})
  end

  def get_results do
    via_registry()
    |> GenServer.call(:get_results)
  end

  def get_result(scenario_name) do
    via_registry()
    |> GenServer.call({:get_results, scenario_name})
  end

  defp via_registry do
    {:via, Registry, {ScenarioRegistry, :recorder, nil}}
  end

  defp register_result(state, scenario_name, result) do
    topic = Scenario.meta_topic_name(scenario_name)

    PubSub.broadcast(Hailstorm.PubSub, topic, %{
      event: :completed,
      result: result
    })

    %{
      state
      | results: Map.put(state.results, scenario_name, result),
        running: Map.drop(state.running, [scenario_name])
    }
  end

  defp noreply(state), do: {:noreply, state}
end
