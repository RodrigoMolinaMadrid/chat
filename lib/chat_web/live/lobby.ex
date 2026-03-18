defmodule ChatWeb.Live.Lobby do
  @moduledoc "LiveView for the lobby, showing available rooms and allowing new ones to be created."

  use ChatWeb, :live_view

  alias Chat.Lobby

  @impl Phoenix.LiveView
  def mount(_params, session, socket) do
    rooms = if connected?(socket), do: Lobby.join(), else: Lobby.list_rooms()

    socket =
      socket
      |> assign_new(:user, fn -> session["user"] end)
      |> assign(rooms: rooms)
      |> assign(room_name: "")

    {:ok, socket}
  end

  @impl Phoenix.LiveView
  def handle_event("create_room", %{"room_name" => ""}, socket) do
    {:noreply, socket}
  end

  def handle_event("create_room", %{"room_name" => room_name}, socket) do
    Lobby.create_room(room_name)
    {:noreply, assign(socket, room_name: "")}
  end

  def handle_event("validate_room_name", %{"room_name" => room_name}, socket) do
    {:noreply, assign(socket, room_name: room_name)}
  end

  @impl Phoenix.LiveView
  def handle_info({:new_room, room_name}, socket) do
    {:noreply, assign(socket, :rooms, [room_name | socket.assigns.rooms])}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} user={@user}>
      <div id="lobby-container">
        <.header>
          <h1 class="text-2xl font-bold">Lobby</h1>
        </.header>
        <.form
          :let={f}
          for={%{"room_name" => @room_name}}
          phx-submit="create_room"
          phx-change="validate_room_name"
          class="my-4"
          autocomplete="off"
        >
          <.input field={f[:room_name]} placeholder="Room name" />
          <.button type="submit">Create Room</.button>
        </.form>
        <ul class="list-none p-0 m-0 flex flex-col gap-3 max-w-sm">
          <.button :for={room <- @rooms} navigate={~p"/rooms/#{room}"}>
            {room}
          </.button>
        </ul>
      </div>
    </Layouts.app>
    """
  end
end
