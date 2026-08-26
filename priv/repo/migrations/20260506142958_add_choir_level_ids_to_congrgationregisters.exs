defmodule NacApp.Repo.Migrations.AddChoirLevelIdsToCongrgationregisters do
  use Ecto.Migration

  def change do
    alter table(:congrgationregisters) do
      add :choir_level_ids, :string
    end
  end
end
