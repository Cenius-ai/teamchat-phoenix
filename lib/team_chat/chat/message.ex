defmodule TeamChat.Chat.Message do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "messages" do
    field :body, :string
    field :seq, :integer

    belongs_to :user, TeamChat.Accounts.User
    belongs_to :channel, TeamChat.Chat.Channel

    timestamps(updated_at: false)
  end

  def changeset(message, attrs) do
    message
    |> cast(attrs, [:body, :user_id, :channel_id, :seq])
    |> validate_required([:body, :user_id, :channel_id, :seq])
    |> validate_length(:body, min: 1, max: 5000)
    |> validate_number(:seq, greater_than: 0)
  end
end
