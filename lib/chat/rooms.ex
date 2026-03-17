defmodule Chat.Rooms do
  @moduledoc """
  The Rooms context.
  """

  alias Chat.Rooms.Server

  @spec join(String.t(), String.t()) :: map()
  def join(room_name, user) do
    Server.join(room_name, user)
  end

  @spec message(String.t(), String.t(), String.t()) :: :ok
  def message(room_name, from, text) do
    Server.message(room_name, from, text)
  end

  @spec notify_private_chat(String.t(), String.t(), String.t()) :: :ok
  def notify_private_chat(room_name, from_user, to_user) do
    Server.notify_private_chat(room_name, from_user, to_user)
  end
end
