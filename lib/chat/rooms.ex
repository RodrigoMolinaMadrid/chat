defmodule Chat.Rooms do
  @moduledoc """
  The Rooms context.
  """

  alias Chat.Rooms.Server

  @doc """
  Subscribes `user` (the calling process) to the given room and returns its current state.

  Returns a map with:
  - `:users` — list of usernames currently connected
  - `:messages` — list of past messages, newest first

  The caller will receive `{:users, users}` and `{:message, message}` messages
  as the room state changes.
  """
  @spec join(String.t(), String.t()) :: map()
  def join(room_name, user) do
    Server.join(room_name, user)
  end

  @doc """
  Broadcasts a message from `from` to all subscribers of `room_name`.
  """
  @spec message(String.t(), String.t(), String.t()) :: :ok
  def message(room_name, from, text) do
    Server.message(room_name, from, text)
  end

  @doc """
  Sends a `{:private_chat_invite, from_user}` notification to all subscribers of
  `room_name` whose username matches `to_user`.

  Used to alert a specific user that someone wants to start a private chat with them.
  """
  @spec notify_private_chat(String.t(), String.t(), String.t()) :: :ok
  def notify_private_chat(room_name, from_user, to_user) do
    Server.notify_private_chat(room_name, from_user, to_user)
  end
end
