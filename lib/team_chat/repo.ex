defmodule TeamChat.Repo do
  use Ecto.Repo,
    otp_app: :team_chat,
    adapter: Ecto.Adapters.SQLite3
end
