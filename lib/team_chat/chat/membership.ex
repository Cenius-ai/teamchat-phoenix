defmodule TeamChat.Chat.Membership do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "memberships" do
    belongs_to :user, TeamChat.Accounts.User
    belongs_to :channel, TeamChat.Chat.Channel

    timestamps(updated_at: false)
  end

  def changeset(membership, attrs) do
    membership
    |> cast(attrs, [:user_id, :channel_id])
    |> validate_required([:user_id, :channel_id])
    |> unique_constraint([:user_id, :channel_id])
  end
end
