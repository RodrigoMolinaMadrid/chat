defmodule ChatWeb.Live.PrivateChat do
  @moduledoc "LiveView for a one-to-one private chat between two users."

  use ChatWeb, :live_view

  alias Chat.PrivateChat
  alias Phoenix.LiveView.Socket

  @impl Phoenix.LiveView
  def mount(%{"user_with" => user_with}, session, socket) do
    socket =
      socket
      |> assign_new(:user, fn -> session["user"] end)
      |> assign(user_with: user_with)
      |> assign(form: to_form(%{"message" => ""}))
      |> join_chat()

    {:ok, socket}
  end

  @impl Phoenix.LiveView
  def handle_event("validate_message", %{"message" => message}, socket) do
    {:noreply, assign(socket, form: to_form(%{"message" => message}))}
  end

  def handle_event("send_message", %{"message" => message}, socket) do
    send_message(socket, message)
    {:noreply, assign(socket, form: to_form(%{"message" => ""}))}
  end

  @impl Phoenix.LiveView
  def handle_info({:users, _users}, socket) do
    {:noreply, socket}
  end

  def handle_info({:message, message}, socket) do
    message = Map.put(message, :id, System.unique_integer([:positive, :monotonic]))
    {:noreply, stream_insert(socket, :messages, message, at: 0)}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} user={@user} full_height={true}>
      <div class="flex flex-col h-[calc(100dvh-4rem)]">
        <%!-- Chat header --%>
        <div class="shrink-0 px-4 py-3 border-b border-base-300 bg-base-100 flex items-center gap-3">
          <div class="w-10 h-10 rounded-full bg-secondary flex items-center justify-center text-secondary-content font-bold">
            {String.first(@user_with) |> String.upcase()}
          </div>
          <div>
            <h1 class="font-semibold">{@user_with}</h1>
            <p class="text-xs text-base-content/50">Private chat</p>
          </div>
        </div>

        <.message_list streams={@streams} current_user={@user} />
        <.message_input form={@form} />
      </div>
    </Layouts.app>
    """
  end

  @spec join_chat(Socket.t()) :: Socket.t()
  defp join_chat(socket) do
    if connected?(socket) do
      user = socket.assigns.user
      user_with = socket.assigns.user_with
      chat_name = PrivateChat.chat_name(user, user_with)

      PrivateChat.create(user, user_with)
      %{messages: messages} = PrivateChat.join!(chat_name, user)

      messages_with_ids =
        Enum.map(messages, &Map.put(&1, :id, System.unique_integer([:positive, :monotonic])))

      stream(socket, :messages, messages_with_ids)
    else
      stream(socket, :messages, [])
    end
  end

  @spec send_message(Socket.t(), String.t()) :: :ok
  defp send_message(socket, message) do
    user = socket.assigns.user
    user_with = socket.assigns.user_with
    chat_name = PrivateChat.chat_name(user, user_with)

    PrivateChat.message(chat_name, user, message)
  end
end
