defmodule TeamChatWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :team_chat

  socket "/socket", TeamChatWeb.UserSocket,
    websocket: true,
    longpoll: false

  plug Plug.Static,
    at: "/",
    from: :team_chat,
    gzip: false,
    only: TeamChatWeb.static_paths()

  if code_reloading? do
    socket "/phoenix/live_reload/socket", Phoenix.LiveReload.Socket
    plug Phoenix.LiveReload
    plug Phoenix.CodeReloader
  end

  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint]

  plug Plug.Parsers,
    parsers: [:urlencoded, :multipart, :json],
    pass: ["*/*"],
    json_decoder: Phoenix.json_library()

  plug Plug.MethodOverride
  plug Plug.Head
  plug TeamChatWeb.Router
end
