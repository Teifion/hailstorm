defmodule Hailstorm.Scenarios.ScenarioTask do
  @moduledoc false

  alias Hailstorm.Scenario
  alias Phoenix.PubSub

  def start_scenario_task(scenario_module, params) do
    Task.async(fn ->
      scenario_name = scenario_module.scenario().name
      {:ok, _pid} = Scenario.start_scenario(scenario_module, params)

      :ok = PubSub.subscribe(Hailstorm.PubSub, Scenario.meta_topic_name(scenario_name))

      result = wait_completion()

      %{
        result: result,
        scenario_name: scenario_name
      }
    end)
  end

  def run(step) do
    val = if :rand.uniform() <= 0.6, do: 0, else: step

    :telemetry.execute([:tachyon, :test], %{value: val})
    :timer.sleep(1_000)
    run(step)
  end

  defp wait_completion() do
    receive do
      %{event: :completed, result: result} -> result
      _any -> wait_completion()
    end
  end
end
