defmodule Chat.Rooms.Server do
  @moduledoc """
  The Rooms server.
  """

  use GenServer

  @type subscriber :: {String.t(), pid()}
  @type message :: %{from: String.t(), text: String.t(), timestamp: DateTime.t()}
  @type state :: %{subscribers: MapSet.t(), messages: [message()]}

  ## API

  @spec start_link(keyword()) :: GenServer.on_start()
  def start_link(opts) do
    name = Keyword.fetch!(opts, :name)
    GenServer.start_link(__MODULE__, [], name: via(name))
  end

  @spec join(String.t(), String.t()) :: %{users: [String.t()], messages: [message()]}
  def join(room_name, user) do
    GenServer.call(via(room_name), {:join, user})
  end

  @spec message(String.t(), String.t(), String.t()) :: :ok
  def message(room_name, from, text) do
    GenServer.cast(via(room_name), {:message, from, text})
  end

  @spec notify_private_chat(String.t(), String.t(), String.t()) :: :ok
  def notify_private_chat(room_name, from_user, to_user) do
    GenServer.cast(via(room_name), {:notify_private_chat, from_user, to_user})
  end

  @spec get_state(String.t()) :: state()
  def get_state(room_name), do: GenServer.call(via(room_name), :get_state)

  @spec via(String.t()) :: {:via, Registry, {Chat.RoomRegistry, String.t()}}
  defp via(name), do: {:via, Registry, {Chat.RoomRegistry, name}}

  ## GenServer callbacks

  @impl true
  def init(_opts) do
    {:ok, initial_state()}
  end

  @impl true
  def handle_call({:join, user}, {pid, _ref}, state) do
    state = add_subscriber(state, {user, pid})

    {:reply, initial_response(state), state}
  end

  def handle_call(:get_state, _, state) do
    {:reply, state, state}
  end

  @impl true
  def handle_cast({:message, from, text}, state) do
    {:noreply, add_message(state, from, text)}
  end

  @impl true
  def handle_cast({:notify_private_chat, from_user, to_user}, state) do
    state.subscribers
    |> Enum.filter(fn {user, _pid} -> user == to_user end)
    |> Enum.each(fn {_user, pid} -> send(pid, {:private_chat_invite, from_user}) end)

    {:noreply, state}
  end

  @impl true
  def handle_info({:DOWN, _ref, :process, pid, _reason}, state) do
    state = remove_subscriber(state, pid)
    {:noreply, state}
  end

  defp initial_state do
    %{subscribers: MapSet.new(), messages: []}
  end

  @spec add_subscriber(state(), subscriber()) :: state()
  defp add_subscriber(state, {user, pid}) do
    Process.monitor(pid)

    state
    |> Map.update!(:subscribers, &MapSet.put(&1, {user, pid}))
    |> broadcast_users()
  end

  @spec remove_subscriber(state(), pid()) :: state()
  defp remove_subscriber(state, pid) do
    state
    |> Map.update!(:subscribers, &MapSet.reject(&1, fn {_user, p} -> p == pid end))
    |> broadcast_users()
  end

  @spec broadcast_users(state()) :: state()
  defp broadcast_users(state) do
    Enum.each(state.subscribers, fn {_user, pid} -> send(pid, {:users, get_users(state)}) end)
    state
  end

  @spec initial_response(state()) :: %{users: [String.t()], messages: [message()]}
  defp initial_response(state) do
    %{
      users: get_users(state),
      messages: state.messages
    }
  end

  @spec get_users(state()) :: [String.t()]
  defp get_users(state) do
    state.subscribers
    |> Enum.map(fn {user, _pid} -> user end)
    |> Enum.sort()
    |> Enum.uniq()
  end

  @spec add_message(state(), String.t(), String.t()) :: state()
  defp add_message(state, from, text) do
    message = %{from: from, text: text, timestamp: DateTime.utc_now()}
    broadcast_message(state, message)
    Map.update!(state, :messages, &[message | &1])
  end

  @spec broadcast_message(state(), message()) :: state()
  defp broadcast_message(state, message) do
    Enum.each(state.subscribers, fn {_user, pid} -> send(pid, {:message, message}) end)
    state
  end
end
