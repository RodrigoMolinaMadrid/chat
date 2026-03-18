defmodule Chat.Lobby do
  @moduledoc """
  The Lobby context.
  """

  @room_registry Chat.RoomRegistry
  @pubsub_registry Chat.PubSubRegistry
  @room_supervisor Chat.RoomSupervisor

  @doc """
  Subscribes the calling process to lobby updates and returns the current list of rooms.

  The caller will receive `{:new_room, room_name}` messages whenever a new room is created.
  """
  @spec join() :: [String.t()]
  def join do
    Registry.register(@pubsub_registry, :lobby, nil)
    list_rooms()
  end

  @doc """
  Returns the current list of room names.
  """
  @spec list_rooms() :: [String.t()]
  def list_rooms do
    @room_registry
    |> Registry.select([{{:"$1", :_, :_}, [], [:"$1"]}])
    |> Enum.reject(&String.contains?(&1, ":"))
  end

  @doc """
  Creates a new room with the given name and notifies all lobby subscribers.

  If a room with that name already exists it is ignored.
  """
  @spec create_room(String.t()) :: :ok
  def create_room(room_name) do
    case DynamicSupervisor.start_child(@room_supervisor, {Chat.Rooms.Server, [name: room_name]}) do
      {:ok, _pid} -> broadcast_new_room(room_name)
      {:error, _} -> :ok
    end

    :ok
  end

  @spec broadcast_new_room(String.t()) :: :ok
  defp broadcast_new_room(room_name) do
    Registry.dispatch(@pubsub_registry, :lobby, fn entries ->
      for {pid, _} <- entries, do: send(pid, {:new_room, room_name})
    end)
  end
end
