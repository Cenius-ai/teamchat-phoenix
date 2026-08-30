import Config

config :team_chat,
  ecto_repos: [TeamChat.Repo],
  jwt_secret: System.get_env("JWT_SECRET", "dev-jwt-secret-not-for-prod-use-32bytes")

config :team_chat, TeamChat.Repo,
  database: Path.expand("../team_chat_dev.db", __DIR__),
  pool_size: 5

config :team_chat, TeamChatWeb.Endpoint,
  url: [host: "localhost"],
  render_errors: [
    formats: [json: TeamChatWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: TeamChat.PubSub,
  live_view: [signing_salt: "dev-signing-salt"]

config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

config :phoenix, :json_library, Jason

config :joken,
  default_signer: System.get_env("JWT_SECRET", "dev-jwt-secret-not-for-prod-use-32bytes")

import_config "#{Mix.env()}.exs"
