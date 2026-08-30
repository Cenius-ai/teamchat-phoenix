defmodule TeamChatWeb.UserSocket do
  use Phoenix.Socket

  channel "auth", TeamChatWeb.AuthChannel
  channel "channel:*", TeamChatWeb.RoomChannel

  @impl true
  def connect(_params, socket, _connect_info) do
    {:ok, socket}
  end

  @impl true
  def id(socket) do
    case socket.assigns[:user_id] do
      nil -> nil
      user_id -> "users_socket:#{user_id}"
    end
  end
end
