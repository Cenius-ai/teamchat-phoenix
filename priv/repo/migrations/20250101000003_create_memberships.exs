defmodule TeamChat.Repo.Migrations.CreateMemberships do
  use Ecto.Migration

  def change do
    create table(:memberships, primary_key: false) do
      add :id, :binary_id, primary_key: true
      add :user_id, references(:users, type: :binary_id, on_delete: :delete_all), null: false
      add :channel_id, references(:channels, type: :binary_id, on_delete: :delete_all), null: false

      timestamps(updated_at: false)
    end

    create unique_index(:memberships, [:user_id, :channel_id])
    create index(:memberships, [:channel_id])
  end
end
