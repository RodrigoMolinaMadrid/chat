defmodule ChatWeb.Live.Lobby do
  use ChatWeb, :live_view

  alias Chat.Lobby

  @impl Phoenix.LiveView
  def mount(_params, _session, socket) do
    rooms = Lobby.join()

    {:ok, assign(socket, rooms: rooms, room_name: "")}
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
    <Layouts.app flash={@flash}>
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
        >
          <.input field={f[:room_name]} placeholder="Room name" />
          <.button type="submit">Create Room</.button>
        </.form>
        <ul class="list-none p-0 m-0 flex flex-col gap-3">
          <li
            :for={room <- @rooms}
            class="px-4 py-4 bg-base-100 border border-base-300 rounded-lg text-base-content text-base transition-all duration-200 cursor-default hover:bg-base-200 hover:border-primary hover:translate-x-1 hover:shadow-sm"
          >
            {room}
          </li>
        </ul>
      </div>
    </Layouts.app>
    """
  end
end
