defmodule TeamChatWeb.PageController do
  use TeamChatWeb, :controller

  def index(conn, _params) do
    conn
    |> put_resp_header("content-type", "text/html; charset=utf-8")
    |> send_file(200, Application.app_dir(:team_chat, "priv/static/index.html"))
  end
end
