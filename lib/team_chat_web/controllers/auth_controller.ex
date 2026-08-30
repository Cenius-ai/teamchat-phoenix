defmodule TeamChatWeb.AuthController do
  use TeamChatWeb, :controller
  alias TeamChat.Accounts
  alias TeamChat.JWT

  def register(conn, %{"email" => email, "username" => username, "password" => password}) do
    case Accounts.register_user(%{
           "email" => email,
           "username" => username,
           "password" => password
         }) do
      {:ok, user} ->
        {:ok, token, _claims} = JWT.generate_token(user.id)

        conn
        |> put_status(201)
        |> json(%{
          token: token,
          user: %{
            id: user.id,
            email: user.email,
            username: user.username
          }
        })

      {:error, changeset} ->
        conn
        |> put_status(422)
        |> json(%{error: "validation failed", details: format_errors(changeset)})
    end
  end

  def register(conn, _params) do
    conn
    |> put_status(400)
    |> json(%{error: "email, username, and password are required"})
  end

  def login(conn, %{"email" => email, "password" => password}) do
    case Accounts.authenticate_user(email, password) do
      {:ok, user} ->
        {:ok, token, _claims} = JWT.generate_token(user.id)

        conn
        |> put_status(200)
        |> json(%{
          token: token,
          user: %{
            id: user.id,
            email: user.email,
            username: user.username
          }
        })

      {:error, _reason} ->
        conn
        |> put_status(401)
        |> json(%{error: "invalid email or password"})
    end
  end

  def login(conn, _params) do
    conn
    |> put_status(400)
    |> json(%{error: "email and password are required"})
  end

  def me(conn, _params) do
    user = Accounts.get_user!(conn.assigns.current_user_id)

    conn
    |> put_status(200)
    |> json(%{
      id: user.id,
      email: user.email,
      username: user.username
    })
  end

  defp format_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Enum.reduce(opts, msg, fn {key, value}, acc ->
        String.replace(acc, "%{#{key}}", to_string(value))
      end)
    end)
  end
end
