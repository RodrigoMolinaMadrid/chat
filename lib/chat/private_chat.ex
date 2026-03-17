defmodule Chat.PrivateChat do
  alias Chat.Rooms.Server

  def create(user1, user2) do
    room_name = chat_name(user1, user2)

    case Server.start(name: room_name) do
      {:ok, _pid} -> :ok
      {:error, {:already_started, _pid}} -> :ok
    end
  end

  def chat_name(user1, user2) do
    [user1, user2]
    |> Enum.sort()
    |> Enum.join(":")
  end

  @spec join!(String.t(), String.t()) :: map()
  def join!(chat_name, user) do
    if user_in_chat?(chat_name, user) do
      Server.join(chat_name, user)
    else
      raise "User #{user} is not part of this chat"
    end
  end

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
