import Config

secret_key_base =
  System.get_env("SECRET_KEY_BASE") ||
    Base.encode16(:crypto.strong_rand_bytes(32))

config :team_chat, TeamChatWeb.Endpoint,
  http: [ip: {0, 0, 0, 0}, port: 4000],
  check_origin: false,
  debug_errors: true,
  secret_key_base: secret_key_base,
  watchers: []

config :team_chat, TeamChat.Repo,
  database: Path.expand("../team_chat_dev.db", __DIR__),
  show_sensitive_data_on_connection_error: true,
  pool_size: 5

config :logger, :console, format: "[$level] $message\n"

config :phoenix, :stacktrace_depth, 20

config :phoenix, :plug_init_mode, :runtime

config :phoenix_live_reload,
  patterns: [
    ~r"priv/static/(?!uploads/).*(css|png|jpeg|jpg|gif|js)$",
    ~r"lib/team_chat_web/(live|views)/.*(ex|heex)$",
    ~r"lib/team_chat_web/templates/.*(eex|heex)$"
  ]
