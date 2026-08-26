defmodule NacApp.Repo.Migrations.AddMinisteryIdToApostles do
  use Ecto.Migration

  def change do
    alter table(:apostles) do
      add :ministery_id, :integer
    end
  end
end
