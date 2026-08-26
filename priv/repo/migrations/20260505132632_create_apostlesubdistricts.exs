defmodule NacApp.Repo.Migrations.CreateApostlesubdistricts do
  use Ecto.Migration

  def change do
    create table(:apostlesubdistricts) do
      add :district_id, :integer
      add :subdistrict_name, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
