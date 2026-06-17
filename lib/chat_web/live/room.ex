defmodule ChatWeb.Live.Room do
  @moduledoc "LiveView for a public chat room."

  use ChatWeb, :live_view

  alias Chat.Rooms
  alias Phoenix.LiveView.Socket

  @impl Phoenix.LiveView
  def mount(%{"room_name" => room_name}, session, socket) do
    socket =
      socket
      |> assign_new(:user, fn -> session["user"] end)
      |> assign(room_name: room_name)
      |> assign(form: to_form(%{"message" => ""}))
      |> assign(users: [])
      |> join_room()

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

  def handle_event("start_private_chat", %{"user" => target_user}, socket) do
    Rooms.notify_private_chat(socket.assigns.room_name, socket.assigns.user, target_user)
    {:noreply, push_navigate(socket, to: ~p"/chat/#{target_user}")}
  end

  @impl Phoenix.LiveView
  def handle_info({:users, users}, socket) do
    {:noreply, assign(socket, users: users)}
  end

  def handle_info({:message, message}, socket) do
    message = Map.put(message, :id, System.unique_integer([:positive, :monotonic]))
    {:noreply, stream_insert(socket, :messages, message, at: 0)}
  end

  def handle_info({:private_chat_invite, from_user}, socket) do
    notification = %{
      id: System.unique_integer([:positive, :monotonic]),
      type: :invite,
      from: from_user,
      timestamp: DateTime.utc_now()
    }

    {:noreply, stream_insert(socket, :messages, notification, at: 0)}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} user={@user} full_height={true}>
      <div class="flex h-[calc(100dvh-4rem)]">
        <.users_sidebar users={@users} current_user={@user} />

        <%!-- Chat column --%>
        <div class="flex flex-col flex-1 min-w-0">
          <%!-- Room header --%>
          <div class="shrink-0 px-4 py-3 border-b border-base-300 bg-base-100 flex items-center gap-3">
            <div class="w-10 h-10 rounded-full bg-primary flex items-center justify-center text-primary-content font-bold">
              {String.first(@room_name) |> String.upcase()}
            </div>
            <div>
              <h1 class="font-semibold">{@room_name}</h1>
              <p class="text-xs text-base-content/50">
                {length(@users)} {if length(@users) == 1, do: "member", else: "members"}
              </p>
            </div>
          </div>

          <.message_list streams={@streams} current_user={@user} />
          <.message_input form={@form} />
        </div>
      </div>
    </Layouts.app>
    """
  end

  @spec join_room(Socket.t()) :: Socket.t()
  defp join_room(socket) do
    if connected?(socket) do
      room_name = socket.assigns.room_name
      user = socket.assigns.user

      %{users: users, messages: messages} = Rooms.join(room_name, user)

      messages_with_ids =
        Enum.map(messages, &Map.put(&1, :id, System.unique_integer([:positive, :monotonic])))

      socket
      |> assign(users: users)
      |> stream(:messages, messages_with_ids)
    else
      socket
      |> assign(users: [])
      |> stream(:messages, [])
    end
  end

  @spec send_message(Socket.t(), String.t()) :: :ok
  defp send_message(socket, message) do
    room_name = socket.assigns.room_name
    user = socket.assigns.user

    Rooms.message(room_name, user, message)
  end
end
