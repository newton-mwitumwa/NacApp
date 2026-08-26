defmodule NacApp.Repo.Migrations.CreateApostledistricts do
  use Ecto.Migration

  def change do
    create table(:apostledistricts) do
      add :apostlearea_id, :integer
      add :apostledistrict_name, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
