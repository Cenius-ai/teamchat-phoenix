defmodule TeamChatWeb.RoomChannel do
  use TeamChatWeb, :channel
  alias TeamChat.Chat
  alias TeamChat.Accounts

  @impl true
  def join("channel:" <> channel_id, _payload, socket) do
    case socket.assigns[:user_id] do
      nil ->
        {:error, %{reason: "authentication required"}}

      user_id ->
        if Chat.member?(channel_id, user_id) do
          send(self(), :after_join)
          {:ok, assign(socket, :channel_id, channel_id)}
        else
          {:error, %{reason: "not a member of this channel"}}
        end
    end
  end

  @impl true
  def handle_info(:after_join, socket) do
    user_id = socket.assigns.user_id
    channel_id = socket.assigns.channel_id
    user = Accounts.get_user!(user_id)

    # Track presence
    {:ok, _} =
      TeamChatWeb.Presence.track(
        self(),
        "channel:#{channel_id}",
        user_id,
        %{
          username: user.username,
          online_at: System.system_time(:second)
        }
      )

    # Send current presence list
    push(socket, "presence_state", TeamChatWeb.Presence.list(socket))

    {:noreply, socket}
  end

  @impl true
  def handle_in("new_message", %{"body" => body}, socket) do
    user_id = socket.assigns.user_id
    channel_id = socket.assigns.channel_id

    case Chat.create_message(channel_id, user_id, body) do
      {:ok, message} ->
        full_message = Chat.get_message_with_user(message.id)
        broadcast!(socket, "new_message", full_message)
        {:reply, {:ok, full_message}, socket}

      {:error, _changeset} ->
        {:reply, {:error, %{reason: "validation failed"}}, socket}
    end
  end
end
