defmodule TeamChatWeb.Presence do
  use Phoenix.Presence,
    otp_app: :team_chat,
    pubsub_server: TeamChat.PubSub
end
