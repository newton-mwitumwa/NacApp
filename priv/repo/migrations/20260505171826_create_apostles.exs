defmodule NacApp.Repo.Migrations.CreateApostles do
  use Ecto.Migration

  def change do
    create table(:apostles) do
      add :apostle_area_id, :integer
      add :apostle_first_name, :string
      add :apostle_last_name, :string
      add :apostle_man_number, :string
      add :mobile_number, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :islead, :boolean, default: false, null: false
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
