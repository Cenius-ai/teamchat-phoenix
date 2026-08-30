defmodule TeamChatWeb.MembershipController do
  use TeamChatWeb, :controller
  alias TeamChat.Chat

  def join(conn, %{"id" => channel_id}) do
    user_id = conn.assigns.current_user_id
    channel = Chat.get_channel(channel_id)

    if channel do
      case Chat.join_channel(channel_id, user_id) do
        {:ok, _membership} ->
          json(conn, %{ok: true, channel_id: channel_id})

        {:error, changeset} ->
          conn
          |> put_status(422)
          |> json(%{error: "could not join", details: format_errors(changeset)})
      end
    else
      conn
      |> put_status(404)
      |> json(%{error: "channel not found"})
    end
  end

  def leave(conn, %{"id" => channel_id}) do
    user_id = conn.assigns.current_user_id

    case Chat.leave_channel(channel_id, user_id) do
      {:ok, _membership} ->
        json(conn, %{ok: true, channel_id: channel_id})

      {:error, _reason} ->
        conn
        |> put_status(422)
        |> json(%{error: "could not leave channel"})
    end
  end

  defp format_errors(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
      Enum.reduce(opts, msg, fn {key, value}, acc ->
        String.replace(acc, "%{#{key}}", to_string(value))
      end)
    end)
  end
end
