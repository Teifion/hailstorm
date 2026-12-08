defmodule Hailstorm.Tachyon.LobbyHostCommands do
  @moduledoc """
  Tachyon commands for lobby hosting
  """

  @doc """
  Options:
    name: Lobby name
    maxPlayers: maximum players per team, defaults to 1
  """
  def create_lobby(user_id, opts \\ []) do
    lobby_name = opts[:name] || "test lobby #{user_id}"
    teams = Enum.map(1..16, fn _idx -> %{maxPlayers: opts[:maxPlayers] || 1} end)

    %{
      name: lobby_name,
      mapName: opts[:mapName] || "Avalanche 3.4",
      allyTeamConfig: [
        %{
          maxTeams: 16,
          startBox: %{top: 0, bottom: 0, left: 1, right: 1},
          teams: teams
        },
        %{
          maxTeams: 1,
          startBox: %{top: 0, bottom: 0, left: 1, right: 1},
          teams: [%{maxPlayers: 1}]
        }
      ]
    }
  end
end
