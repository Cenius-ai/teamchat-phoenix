defmodule TeamChatWeb.AuthChannel do
  use TeamChatWeb, :channel

  @impl true
  def join("auth", %{"token" => token}, socket) do
    case TeamChat.JWT.verify_and_validate(token) do
      {:ok, claims} ->
        user_id = claims["sub"]
        {:ok, assign(socket, :user_id, user_id)}

      {:error, _reason} ->
        {:error, %{reason: "invalid token"}}
    end
  end

  def join("auth", _payload, _socket) do
    {:error, %{reason: "token required"}}
  end
end
