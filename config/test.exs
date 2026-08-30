import Config

secret_key_base =
  System.get_env("SECRET_KEY_BASE") ||
    Base.encode16(:crypto.strong_rand_bytes(32))

config :team_chat, TeamChat.Repo,
  database: Path.expand("../team_chat_test.db", __DIR__),
  pool_size: 2

config :team_chat, TeamChatWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: secret_key_base,
  server: false

config :logger, level: :warning

config :phoenix, :plug_init_mode, :runtime
