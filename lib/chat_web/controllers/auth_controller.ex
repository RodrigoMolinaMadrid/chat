defmodule ChatWeb.AuthController do
  use ChatWeb, :controller

  def login(conn, _params) do
    case get_session(conn, :user) do
      nil ->
        render(conn, :login)

      _user ->
        redirect(conn, to: ~p"/")
    end
  end

  @spec login_post(Plug.Conn.t(), map()) :: Plug.Conn.t()
  def login_post(conn, %{"username" => ""}) do
    conn
    |> put_flash(:error, "Username cannot be empty")
    |> redirect(to: ~p"/login")
  end

  def login_post(conn, %{"username" => username}) do
    conn
    |> put_session(:user, username)
    |> redirect(to: ~p"/")
  end

  def logout(conn, _params) do
    conn
    |> clear_session()
    |> redirect(to: ~p"/login")
  end
end
