defmodule ChatWeb.Live.Room do
  use ChatWeb, :live_view

  @impl Phoenix.LiveView
  def mount(%{"room_name" => room_name}, session, socket) do
    socket =
      socket
      |> assign_new(:user, fn -> session["user"] end)
      |> assign(room_name: room_name)

    {:ok, socket}
  end

  @impl Phoenix.LiveView
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} user={@user}>
      <div id="room-container">
        <h1>Room: {@room_name}</h1>
      </div>
    </Layouts.app>
    """
  end
end
