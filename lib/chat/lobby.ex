defmodule Chat.Lobby do
  @moduledoc """
  The Lobby context.
  """

  alias Chat.Lobby.Server

  def join do
    Server.join()
  end

  def create_room(room_name) do
    Server.create_room(room_name)
  end
end
