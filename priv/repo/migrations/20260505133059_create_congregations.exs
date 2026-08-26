defmodule NacApp.Repo.Migrations.CreateCongregations do
  use Ecto.Migration

  def change do
    create table(:congregations) do
      add :subdistrict_id, :integer
      add :congrgation_name, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
