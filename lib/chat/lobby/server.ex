defmodule Chat.Lobby.Server do
  @moduledoc """
  The Lobby server.
  """

  @doc """
  Starts the Lobby server.
  """
  use GenServer

  alias Chat.Rooms.Server, as: RoomsServer

  @type state :: %{rooms: [String.t()], subscribers: MapSet.t(pid())}

  ## API

  def start_link(_opts) do
    GenServer.start_link(__MODULE__, [], name: __MODULE__)
  end

  def join do
    GenServer.call(__MODULE__, :join)
  end

  def create_room(room_name) do
    GenServer.cast(__MODULE__, {:create_room, room_name})
  end

  ## GenServer callbacks

  @impl true
  def init(_opts) do
    {:ok, %{rooms: [], subscribers: MapSet.new()}}
  end

  @impl true
  def handle_call(:join, {pid, _ref}, state) do
    Process.monitor(pid)
    new_state = Map.update!(state, :subscribers, &MapSet.put(&1, pid))

    {:reply, state.rooms, new_state}
  end

  @impl true
  def handle_cast({:create_room, room_name}, state) do
    {:noreply, add_room(state, room_name)}
  end

  @impl true
  def handle_info({:DOWN, _ref, :process, pid, _reason}, state) do
    new_state = Map.update!(state, :subscribers, &MapSet.delete(&1, pid))
    {:noreply, new_state}
  end

  @spec broadcast_new_room(state()) :: state()
  defp broadcast_new_room(%{rooms: []} = state), do: state

  defp broadcast_new_room(%{subscribers: subscribers, rooms: [room_name | _]} = state) do
    Enum.each(subscribers, &send(&1, {:new_room, room_name}))
    state
  end

  @spec check_subscribers(state()) :: state()
  defp check_subscribers(state) do
    Map.update!(state, :subscribers, fn subscribers ->
      MapSet.filter(subscribers, &Process.alive?/1)
    end)
  end

  @spec add_room(state(), String.t()) :: state()
  defp add_room(state, room_name) do
    if room_name in state.rooms do
      state
    else
      RoomsServer.start_link(name: room_name)

      state
      |> Map.update!(:rooms, &[room_name | &1])
      |> check_subscribers()
      |> broadcast_new_room()
    end
  end
end
