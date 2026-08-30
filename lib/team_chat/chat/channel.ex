defmodule TeamChat.Chat.Channel do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id
  schema "channels" do
    field :name, :string

    has_many :memberships, TeamChat.Chat.Membership
    has_many :users, through: [:memberships, :user]
    has_many :messages, TeamChat.Chat.Message

    timestamps()
  end

  def changeset(channel, attrs) do
    channel
    |> cast(attrs, [:name])
    |> validate_required([:name])
    |> validate_length(:name, min: 2, max: 50)
    |> validate_format(:name, ~r/^[A-Za-z0-9\-_ ]+$/)
    |> unique_constraint(:name)
  end
end
