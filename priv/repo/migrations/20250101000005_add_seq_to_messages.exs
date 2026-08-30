defmodule TeamChat.Repo.Migrations.AddSeqToMessages do
  use Ecto.Migration

  def change do
    alter table(:messages) do
      add :seq, :integer
    end

    create index(:messages, [:channel_id, :seq])
  end
end
