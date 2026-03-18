defmodule Chat.PrivateChat do
  @moduledoc """
  Context for one-to-one private chats between two users.

  Each chat is backed by a `Chat.Rooms.Server` process whose name is derived
  deterministically from the two participants via `chat_name/2`, so both users
  always resolve to the same server regardless of call order.
  """

  alias Chat.Rooms.Server

  @doc """
  Ensures a private chat server exists between `user1` and `user2`, starting one if needed.

  Safe to call multiple times — returns `:ok` whether the server was just created or
  was already running.
  """
  def create(user1, user2) do
    room_name = chat_name(user1, user2)

    case DynamicSupervisor.start_child(Chat.RoomSupervisor, {Server, [name: room_name]}) do
      {:ok, _pid} -> :ok
      {:error, _} -> :ok
    end
  end

  @doc """
  Returns the canonical chat name for the two participants.

  The name is built by sorting the usernames alphabetically and joining them with `":"`,
  so `chat_name("bob", "alice")` and `chat_name("alice", "bob")` both return `"alice:bob"`.
  """
  def chat_name(user1, user2) do
    [user1, user2]
    |> Enum.sort()
    |> Enum.join(":")
  end

  @doc """
  Subscribes `user` (the calling process) to the private chat and returns its current state.

  Returns the same map as `Chat.Rooms.join/2` (`%{users: [...], messages: [...]}`).

  Raises if `user` is not one of the two participants derived from `chat_name`.
  """
  @spec join!(String.t(), String.t()) :: map()
  def join!(chat_name, user) do
    if user_in_chat?(chat_name, user) do
      Server.join(chat_name, user)
    else
      raise "User #{user} is not part of this chat"
    end
  end

  @doc """
  Broadcasts a message from `from` to all subscribers of the private chat.

  Raises if `from` is not one of the two participants derived from `chat_name`.
  """
  def message(chat_name, from, text) do
    if user_in_chat?(chat_name, from) do
      Server.message(chat_name, from, text)
    else
      raise "User #{from} is not part of this chat"
    end
  end

  defp user_in_chat?(chat_name, user) do
    chat_name
    |> String.split(":")
    |> Enum.member?(user)
  end
end
