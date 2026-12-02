defmodule HailstormWeb.ScenarioLive.Show do
  @moduledoc false
  alias Hailstorm.Scenario.System
  alias Hailstorm.ScenarioNew
  alias Phoenix.PubSub

  use HailstormWeb, :live_view

  @impl LiveView
  def mount(%{"scenario_name" => scenario_name}, _session, %Socket{} = socket) do
    PubSub.subscribe(Hailstorm.PubSub, ScenarioNew.topic_name(scenario_name))

    socket
    |> assign(scenario_name: scenario_name)
    |> get_scenario_data()
    |> get_scenario_live_data()
    |> ok()
  end

  @impl LiveView
  def handle_info(%{event: :log, message: message, id: id}, socket) do
    socket
    |> stream_insert(:logs, %{id: id, value: message}, at: 0)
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
      |> Enum.map(fn {id, msg} -> %{id: id, value: msg} end)
      |> Enum.take(500)

    workers =
      scenario_name
      |> System.list_workers()
      |> Enum.map(fn worker_pid ->
        :sys.get_state(worker_pid)
      end)

    socket
    |> assign(worker_count: worker_count, workers: workers)
    |> stream(:logs, logs)
  end
end
