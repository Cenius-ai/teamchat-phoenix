defmodule TeamChat.Chat do
  import Ecto.Query, warn: false
  alias TeamChat.Repo
  alias TeamChat.Chat.{Channel, Membership, Message}
  alias TeamChat.Accounts.User

  # ── Channels ────────────────────────────────────────────────────────

  @doc """
  Lists all channels with membership status for a given user.
  """
  def list_channels(user_id) do
    channels = Repo.all(from c in Channel, order_by: [asc: c.name])

    member_channel_ids =
      Repo.all(
        from m in Membership,
          where: m.user_id == ^user_id,
          select: m.channel_id
      )
      |> MapSet.new()

    Enum.map(channels, fn channel ->
      %{
        id: channel.id,
        name: channel.name,
        inserted_at: channel.inserted_at,
        joined: MapSet.member?(member_channel_ids, channel.id)
      }
    end)
  end

  @doc """
  Lists only channels the user has joined.
  """
  def list_joined_channels(user_id) do
    Repo.all(
      from c in Channel,
        join: m in Membership,
        on: c.id == m.channel_id,
        where: m.user_id == ^user_id,
        order_by: [asc: c.name]
    )
  end

  @doc """
  Gets a single channel with its member list.
  """
  def get_channel!(id) do
    channel = Repo.get!(Channel, id)

    members =
      Repo.all(
        from u in User,
          join: m in Membership,
          on: u.id == m.user_id,
          where: m.channel_id == ^id,
          select: %{id: u.id, username: u.username, email: u.email}
      )

    %{
      id: channel.id,
      name: channel.name,
      inserted_at: channel.inserted_at,
      members: members
    }
  end

  def get_channel(id), do: Repo.get(Channel, id)

  @doc """
  Creates a channel and auto-joins the creator.
  """
  def create_channel(attrs, creator_id) do
    result =
      %Channel{}
      |> Channel.changeset(attrs)
      |> Repo.insert()

    case result do
      {:ok, channel} ->
        join_channel(channel.id, creator_id)
        {:ok, channel}

      error ->
        error
    end
  end

  # ── Memberships ─────────────────────────────────────────────────────

  @doc """
  Joins a channel. Returns {:ok, membership} or {:error, changeset}.
  """
  def join_channel(channel_id, user_id) do
    %Membership{}
    |> Membership.changeset(%{user_id: user_id, channel_id: channel_id})
    |> Repo.insert(on_conflict: :nothing)
  end

  @doc """
  Leaves a channel. Returns {:ok, membership} or {:error, changeset}.
  """
  def leave_channel(channel_id, user_id) do
    membership =
      Repo.get_by!(Membership, user_id: user_id, channel_id: channel_id)

    Repo.delete(membership)
  end

  @doc """
  Checks if a user is a member of a channel.
  """
  def member?(channel_id, user_id) do
    Repo.exists?(
      from m in Membership, where: m.user_id == ^user_id and m.channel_id == ^channel_id
    )
  end

  # ── Messages ────────────────────────────────────────────────────────

  @doc """
  Lists messages for a channel, paginated. Most recent last.
  Accepts `after_seq` to fetch only messages newer than the last known sequence
  (used after WebSocket reconnection to preserve order without gaps).
  """
  def list_messages(channel_id, limit \\ 50, before_id \\ nil, after_seq \\ nil) do
    query =
      from m in Message,
        join: u in User,
        on: m.user_id == u.id,
        where: m.channel_id == ^channel_id,
        order_by: [desc: m.seq],
        limit: ^limit,
        select: %{
          id: m.id,
          body: m.body,
          seq: m.seq,
          inserted_at: m.inserted_at,
          user: %{id: u.id, username: u.username}
        }

    query =
      cond do
        after_seq ->
          from [m, _u] in query, where: m.seq > ^after_seq

        before_id ->
          from [m, _u] in query, where: m.id < ^before_id

        true ->
          query
      end

    query
    |> Repo.all()
    |> Enum.reverse()
  end

  @doc """
  Creates a message in a channel with an atomically-assigned per-channel
  sequence number for ordering guarantees across reconnections.
  """
  def create_message(channel_id, user_id, body) do
    Repo.transaction(fn ->
      max_seq =
        Repo.one(
          from m in Message,
            where: m.channel_id == ^channel_id,
            select: coalesce(max(m.seq), 0)
        )

      %Message{}
      |> Message.changeset(%{
        body: body,
        user_id: user_id,
        channel_id: channel_id,
        seq: max_seq + 1
      })
      |> Repo.insert!()
    end)
  end

  @doc """
  Gets a message with its user and seq preloaded. Used for broadcasting.
  """
  def get_message_with_user(message_id) do
    Repo.one(
      from m in Message,
        join: u in User,
        on: m.user_id == u.id,
        where: m.id == ^message_id,
        select: %{
          id: m.id,
          body: m.body,
          seq: m.seq,
          inserted_at: m.inserted_at,
          user: %{id: u.id, username: u.username},
          channel_id: m.channel_id
        }
    )
  end
end
