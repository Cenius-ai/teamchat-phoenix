import Config

if config_env() == :prod do
  secret_key_base =
    System.get_env("SECRET_KEY_BASE") ||
      raise """
      environment variable SECRET_KEY_BASE is missing.
      You can generate one by calling: mix phx.gen.secret
      """

  jwt_secret =
    System.get_env("JWT_SECRET") ||
      raise """
      environment variable JWT_SECRET is missing.
      """

  config :team_chat, TeamChatWeb.Endpoint, secret_key_base: secret_key_base
  config :team_chat, :jwt_secret, jwt_secret

  database_path =
    System.get_env("DATABASE_PATH", "team_chat_prod.db")

  config :team_chat, TeamChat.Repo,
    database: database_path
end
