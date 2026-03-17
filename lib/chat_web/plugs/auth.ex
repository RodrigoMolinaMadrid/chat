defmodule ChatWeb.Plugs.Auth do
  @moduledoc "Plug that enforces authentication, redirecting unauthenticated requests to the login page."
  import Plug.Conn
  import Phoenix.Controller

  def init(opts) do
    opts
  end

  def call(conn, _opts) do
    case get_user(conn) do
      nil ->
        conn
        |> redirect(to: "/login")
        |> halt()

      user ->
        assign(conn, :user, user)
    end
  end

  defp get_user(conn) do
    Plug.Conn.get_session(conn, :user)
  end
end
