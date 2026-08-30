defmodule TeamChatWeb.ChannelController do
  use TeamChatWeb, :controller
  alias TeamChat.Chat

  def index(conn, params) do
    user_id = conn.assigns.current_user_id

    channels =
      if params["all"] == "true" do
        Chat.list_channels(user_id)
      else
        joined = Chat.list_joined_channels(user_id)

        Enum.map(joined, fn c ->
          %{
            id: c.id,
            name: c.name,
            inserted_at: c.inserted_at,
            joined: true
          }
        end)
      end

    json(conn, channels)
  end

  def create(conn, %{"name" => name}) do
    user_id = conn.assigns.current_user_id

    case Chat.create_channel(%{"name" => name}, user_id) do
      {:ok, channel} ->
        conn
        |> put_status(201)
        |> json(%{
          id: channel.id,
          name: channel.name,
          inserted_at: channel.inserted_at,
          joined: true
        })

      {:error, changeset} ->
        conn
        |> put_status(422)
        |> json(%{error: "validation failed", details: format_errors(changeset)})
    end
  end

  def create(conn, _params) do
    conn
    |> put_status(400)
    |> json(%{error: "name is required"})
  end

  def show(conn, %{"id" => id}) do
    user_id = conn.assigns.current_user_id

    unless Chat.member?(id, user_id) do
      conn
      |> put_status(403)
      |> json(%{error: "you are not a member of this channel"})
    else
      channel = Chat.get_channel!(id)

      json(conn, %{
        id: channel.id,
        name: channel.name,
        inserted_at: channel.inserted_at,
        members: channel.members,
        joined: true
      })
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
