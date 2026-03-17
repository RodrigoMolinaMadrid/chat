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
end
