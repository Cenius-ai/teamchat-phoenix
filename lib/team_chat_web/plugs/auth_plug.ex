defmodule TeamChatWeb.AuthPlug do
  @moduledoc """
  Plug that extracts and verifies the JWT from the Authorization header.
  Assigns the current_user_id to the conn on success.
  Returns 401 on failure.
  """
  import Plug.Conn
  alias TeamChat.JWT

  def init(opts), do: opts

  def call(conn, _opts) do
    with ["Bearer " <> token] <- get_req_header(conn, "authorization"),
         {:ok, claims} <- JWT.verify_and_validate(token),
         user_id when is_binary(user_id) <- claims["sub"] do
      assign(conn, :current_user_id, user_id)
    else
      _ -> reject(conn)
    end
  end

  defp reject(conn) do
    conn
    |> put_resp_content_type("application/json")
    |> send_resp(401, Jason.encode!(%{error: "unauthorized"}))
    |> halt()
  end
end
