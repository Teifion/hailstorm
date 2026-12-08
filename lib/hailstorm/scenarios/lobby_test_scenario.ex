defmodule Hailstorm.Scenarios.LobbyTestScenario do
  @moduledoc """
  Creates a lobby and then multiple workers join and leave it
  """
  alias Hailstorm.Helpers.TeiserverHelper
  alias Hailstorm.Scenarios.LobbyTestScenario
  alias Hailstorm.Workers.LobbyCreateWorker
  alias Hailstorm.Workers.LobbyJoinWorker

  use Hailstorm.ScenarioNew

  @impl ScenarioNew
  def scenario do
    %ScenarioNew{
      name: "Lobby test",
      module: LobbyTestScenario
    }
  end

  @impl GenServer
  def handle_info(:add_hosts, state) do
    TeiserverHelper.list_nodes()
    |> Enum.each(fn %{"https" => port, "name" => node} ->
      opts = [
        port: port,
        node: node
      ]

      Worker.start_worker(scenario().name, LobbyCreateWorker, opts)
    end)

    state
    |> add_log("Started hosts")
    |> noreply()
  end

  def handle_worker_message(%{event: :lobby_created, lobby_id: lobby_id}, _user_id, state) do
    # We have a new lobby, lets create some joiners for it
    TeiserverHelper.list_nodes()
    |> Enum.each(fn %{"https" => port, "name" => node} ->
      opts = [
        port: port,
        node: node,
        lobby_id: lobby_id
      ]

      Worker.start_worker(scenario().name, LobbyJoinWorker, opts)
    end)

    state
    |> add_log("Started joiners for #{lobby_id}")
    |> noreply()
  end

  def handle_worker_message(%{event: :lobby_joined}, _user_id, state) do
    state
    |> noreply()
  end

  def handle_worker_message(_message, _user_id, state), do: noreply(state)

  def initial_state(state, _args) do
    send(self(), :add_hosts)

    Map.merge(state, %{
      lobbies: %{}
    })
  end
end
