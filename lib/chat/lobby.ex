defmodule Chat.Lobby do
  @moduledoc """
  The Lobby context.
  """

  alias Chat.Lobby.Server

  @doc """
  Subscribes the calling process to lobby updates and returns the current list of rooms.

  The caller will receive `{:new_room, room_name}` messages whenever a new room is created.
  """
  def join do
    Server.join()
  end

  @doc """
  Creates a new room with the given name and notifies all lobby subscribers.

  If a room with that name already exists it is ignored.
  """
  def create_room(room_name) do
    Server.create_room(room_name)
  end
end
