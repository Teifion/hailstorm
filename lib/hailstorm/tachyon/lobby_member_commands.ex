defmodule Hailstorm.Tachyon.LobbyMemberCommands do
  @moduledoc """
  Tachyon commands for general lobby interaction (non-host)
  """

  @doc """
  Options:

  """
  def join_lobby(lobby_id, _opts \\ []) do
    %{
      id: lobby_id
    }
  end
end
