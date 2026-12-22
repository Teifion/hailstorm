defmodule Mix.Tasks.Hailstorm.Run do
  @moduledoc """
  Run with mix hailstorm.run --scenarios=Scenario1,Scenario2,Scenario3
  """
  alias Hailstorm.Plugs.CheckPlug
  alias Hailstorm.Scenario
  alias Hailstorm.Scenarios.ScenarioTask

  @shortdoc "Run one or more scenarios"
  # @usage_str "Usage: `mix hailstorm.run --scenarios=Success,Flunk`"

  use Mix.Task

  @spec run(list()) :: :ok
  def run(args) do
    shell = Mix.shell()

    {parsed, _remaining, _errors} =
      OptionParser.parse(args, strict: [scenarios: :string])

    scenario_ids =
      parsed[:scenarios]
      |> String.split(",")
      |> Enum.map(&String.trim/1)

    scenarios =
      Scenario.list_scenarios()
      |> Enum.filter(fn %Scenario{name: name} ->
        Enum.member?(scenario_ids, name)
      end)

    if Enum.empty?(scenarios) do
      shell.error("No scenarios found")
      exit({:shutdown, 1})
    else
      Application.ensure_all_started([:hailstorm])

      # Do a check
      if CheckPlug.check?() == false do
        shell.error("Teiserver check failed")
        exit({:shutdown, 1})
      end

      results = scenarios
        |> Enum.map(fn scenario ->
          params = %{}
          ScenarioTask.start_scenario_task(scenario.module, params)
        end)
      |> Task.await_many()

      failures =
        results
        |> Enum.filter(fn
          %{result: %{passed: true}} -> false
          _any -> true
        end)

      if Enum.empty?(failures) do
        shell.info("Success, all passed")
        exit({:shutdown, 0})
      else
        shell.error("#{Enum.count(failures)} failure(s)")

        failures
        |> Enum.each(fn result ->
          shell.error("#{result.scenario_name} - exit status: #{result.result.exit}")
        end)

        exit({:shutdown, 1})
      end
    end

    :ok
  end
end
