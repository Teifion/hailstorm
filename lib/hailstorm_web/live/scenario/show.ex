defmodule HailstormWeb.ScenarioLive.Show do
  @moduledoc false
  alias Hailstorm.Helpers.TeiserverHelper
  alias Hailstorm.Scenario.System
  alias Hailstorm.ScenarioNew
  alias HailstormWeb.Endpoint
  alias Phoenix.CodeReloader
  alias Phoenix.PubSub

  use HailstormWeb, :live_view

  @impl LiveView
  def mount(%{"scenario_name" => scenario_name}, _session, %Socket{} = socket) do
    :ok = PubSub.subscribe(Hailstorm.PubSub, ScenarioNew.topic_name(scenario_name))
    :ok = PubSub.subscribe(Hailstorm.PubSub, ScenarioNew.meta_topic_name(scenario_name))
    :timer.send_interval(5_000, :refresh_live_data)

    socket
    |> assign(scenario_name: scenario_name)
    |> get_scenario_data()
    |> get_scenario_live_data()
    |> ok()
  end

  @impl LiveView
  def handle_info(:refresh_live_data, socket) do
    socket
    |> get_scenario_live_data()
    |> noreply()
  end

  def handle_info(%{event: :log, log: log, id: id}, socket) do
    socket
    |> stream_insert(:logs, %{id: id, message: log.message, user_id: log.user_id}, at: 0)
    |> noreply()
  end

  def handle_info(%{event: :new_worker}, socket) do
    socket
    |> get_scenario_live_data()
    |> noreply()
  end

  @impl LiveView
  def handle_event("stop-scenario", _params, socket) do
    %Socket{assigns: %{scenario_name: scenario_name}} = socket
    ScenarioNew.stop_scenario(scenario_name)

    socket
    |> put_flash(:info, "Scenario stopped")
    |> noreply()
  end

  def handle_event("restart-scenario", _params, socket) do
    # If we are restarting it there's a possibility something was changed
    # so lets reload the code _before_ we restart it
    CodeReloader.reload(Endpoint)

    # We also want to refresh each cluster node
    TeiserverHelper.list_nodes()
    |> Enum.each(fn %{"http" => port} ->
      TeiserverHelper.node_ping(port)
    end)

    %Socket{assigns: %{scenario_name: scenario_name}} = socket
    ScenarioNew.stop_scenario(scenario_name)

    scenario = ScenarioNew.get_scenario(scenario_name)
    ScenarioNew.start_scenario(scenario.module)

    socket
    |> put_flash(:info, "Scenario restarted, nodes refreshed")
    |> redirect(to: ~p"/scenarios/show/#{scenario_name}")
    |> noreply()
  end

  defp get_scenario_data(%Socket{assigns: %{scenario_name: scenario_name}} = socket) do
    scenario = ScenarioNew.get_scenario(scenario_name)

    socket
    |> assign(scenario: scenario)
  end

  defp get_scenario_live_data(%Socket{assigns: %{scenario_name: scenario_name}} = socket) do
    worker_count = ScenarioNew.count_workers(scenario_name)

    # Get the latest 500 logs and stream them out
    logs =
      ScenarioNew.get_logs(scenario_name)
      |> Enum.map(fn {id, log} -> %{id: id, message: log.message, user_id: log.user_id} end)
      |> Enum.take(500)

    workers =
      scenario_name
      |> System.list_workers()
      |> Enum.map(fn worker_pid -> :sys.get_state(worker_pid) end)
      |> Enum.sort_by(fn worker -> worker.user_id end, &<=/2)

    socket
    |> assign(worker_count: worker_count, workers: workers)
    |> stream(:logs, logs)
  end
end
