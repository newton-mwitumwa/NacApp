defmodule NacApp.Repo.Migrations.CreateApostlearea do
  use Ecto.Migration

  def change do
    create table(:apostlearea) do
      add :apostlearea_name, :string
      add :apostlearea_code, :string
      add :apostle_name, :integer
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
