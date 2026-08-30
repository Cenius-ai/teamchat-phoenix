defmodule TeamChatWeb.MessageController do
  use TeamChatWeb, :controller
  alias TeamChat.Chat

  def index(conn, %{"id" => channel_id} = params) do
    user_id = conn.assigns.current_user_id

    unless Chat.member?(channel_id, user_id) do
      conn
      |> put_status(403)
      |> json(%{error: "you are not a member of this channel"})
      |> halt()
    else
      before_id = params["before"]
      after_seq = parse_int_param(params["after_seq"])
      messages = Chat.list_messages(channel_id, 50, before_id, after_seq)
      json(conn, messages)
    end
  end

  def create(conn, %{"id" => channel_id, "body" => body}) do
    user_id = conn.assigns.current_user_id

    unless Chat.member?(channel_id, user_id) do
      conn
      |> put_status(403)
      |> json(%{error: "you are not a member of this channel"})
      |> halt()
    else
      case Chat.create_message(channel_id, user_id, body) do
        {:ok, message} ->
          full_message = Chat.get_message_with_user(message.id)

          # Broadcast to the channel's room
          TeamChatWeb.Endpoint.broadcast!("channel:#{channel_id}", "new_message", full_message)

          conn
          |> put_status(201)
          |> json(full_message)

        {:error, changeset} ->
          conn
          |> put_status(422)
          |> json(%{
            error: "validation failed",
            details:
              Ecto.Changeset.traverse_errors(changeset, fn {msg, opts} ->
                Enum.reduce(opts, msg, fn {key, value}, acc ->
                  String.replace(acc, "%{#{key}}", to_string(value))
                end)
              end)
          })
      end
    end
  end

  def create(conn, _params) do
    conn
    |> put_status(400)
    |> json(%{error: "body is required"})
  end

  defp parse_int_param(nil), do: nil

  defp parse_int_param(str) when is_binary(str) do
    case Integer.parse(str) do
      {n, _} -> n
      :error -> nil
    end
  end
end
