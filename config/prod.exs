import Config

config :team_chat, TeamChatWeb.Endpoint,
  cache_static_manifest: "priv/static/cache_manifest.json",
  server: true

config :logger, level: :info

config :phoenix, :serve_endpoints, true

config :team_chat, TeamChat.Repo,
  database: Path.expand("../team_chat_prod.db", __DIR__),
  pool_size: 10
