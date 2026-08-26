defmodule NacApp.Repo.Migrations.AddChoirLevelIdToCongrgationregisters do
  use Ecto.Migration

  def change do
    alter table(:congrgationregisters) do
      add :choir_level_id, :integer
    end
  end
end
