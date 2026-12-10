defmodule Hailstorm.Scenario.System do
  @moduledoc false

  alias Hailstorm.Scenario
  alias Hailstorm.Scenario.Recorder
  alias Hailstorm.ScenarioRegistry
  alias Hailstorm.TachyonWorker
  alias Phoenix.PubSub

  use Supervisor

  require Logger

  def start_link(init_arg) do
    Supervisor.start_link(__MODULE__, init_arg, name: __MODULE__)
  end

  @impl Supervisor
  def init(_args) do
    children = [
      # to register individual scenarios
      {Registry, name: ScenarioRegistry, keys: :unique},
      # for the toplevel scenarios
      {DynamicSupervisor, name: Hailstorm.TopLevelScenarioSupervisor},
      {Recorder, name: Recorder}
    ]

    Supervisor.init(children, strategy: :one_for_one)
  end

  def via_scenario_name(scenario_name) do
    {:via, Registry, {ScenarioRegistry, {:scenario, scenario_name}, scenario_name}}
  end

  def via_scenario_supervisor_name(scenario_name) do
    {:via, Registry, {ScenarioRegistry, {:scenario_supervisor, scenario_name}, scenario_name}}
  end

  def via_worker_sup_name(scenario_name), do: via_scenario_name({:supervisor, scenario_name})

  def register_scenario_supervisor(scenario_name) do
    Registry.register(ScenarioRegistry, {:scenario_supervisor, scenario_name}, nil)
  end

  def register_scenario(scenario_name) do
    Registry.register(ScenarioRegistry, {:scenario, scenario_name}, nil)
  end

  def register_start_task(scenario_name, pid \\ self()) do
    Registry.register(ScenarioRegistry, {:start_task, scenario_name, pid}, nil)
  end

  def register_worker(scenario_name, user_id, _pid \\ self()) do
    topic = Scenario.meta_topic_name(scenario_name)
    PubSub.broadcast(Hailstorm.PubSub, topic, %{event: :new_worker, user_id: user_id})

    Registry.register(ScenarioRegistry, {:worker, user_id}, {:worker, scenario_name})
  end

  @doc """
  list of ws connection pid
  """
  def list_workers(scenario_name) do
    spec = [
      {{:_, :"$2", {:"$3", :"$4"}}, [{:==, :"$3", :worker}, {:==, :"$4", scenario_name}], [:"$2"]}
    ]

    Registry.select(ScenarioRegistry, spec)
  end

  def stop_scenario(scenario_name) do
    case Registry.lookup(ScenarioRegistry, {:scenario_supervisor, scenario_name}) do
      [] ->
        nil

      [{pid, _any}] ->
        Logger.info("terminating scenario #{scenario_name} under #{inspect(pid)}")
        # because we want to give the worker some time to properly disconnect
        # we first terminate them before removing the entire supervisor.
        # This means we should first stop the start task in case it is still
        # spawning additional workers
        # There is a race there since a worker registers upon connection, so
        # there could be some workers that are starting but not yet registered
        # when we terminate workers.
        # This isn't much of a problem though since tearing down the supervisor
        # ensure no stray task is left behind. It'll just make a few client
        # disconnect abruptly and leave the session around in teiserver.
        terminate_start_tasks(scenario_name)
        terminate_workers(scenario_name)
        DynamicSupervisor.terminate_child(Hailstorm.TopLevelScenarioSupervisor, pid)
    end
  end

  def scenario_pid(scenario_name) do
    case Registry.lookup(ScenarioRegistry, scenario_name) do
      [{pid, _any}] -> pid
      _any -> nil
    end
  end

  def list_running_scenarios do
    Registry.select(ScenarioRegistry, [{{:_, :_, :"$1"}, [], [:"$1"]}])
    |> Enum.filter(fn x -> is_binary(x) end)
  catch
    :error, %ArgumentError{} ->
      # the registry may not be started yet, and then you get ArgumentError
      []

    :error, {:noproc, _any} ->
      # same
      []
  end

  def terminate_start_tasks(scenario_name) do
    spec = [
      {{{:"$1", :"$2", :_}, :"$3", :_}, [{:==, :"$1", :start_task}, {:==, :"$2", scenario_name}],
       [:"$3"]}
    ]

    Registry.select(ScenarioRegistry, spec)
    |> Enum.each(fn pid ->
      Process.exit(pid, :shutdown)
    end)

    :ok
  end

  def terminate_workers(scenario_name) do
    pids = list_workers(scenario_name)

    Task.async(fn ->
      Enum.map(pids, fn pid ->
        ref = Process.monitor(pid)
        TachyonWorker.shutdown(pid)
        ref
      end)
      |> wait_downs()
    end)
    |> Task.await()
  end

  defp wait_downs([]), do: :ok

  defp wait_downs([ref | rest]) do
    receive do
      {:DOWN, ^ref, :process, _obj, _reason} -> wait_downs(rest)
    end
  end
end
