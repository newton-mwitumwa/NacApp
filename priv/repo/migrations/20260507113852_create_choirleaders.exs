defmodule NacApp.Repo.Migrations.CreateChoirleaders do
  use Ecto.Migration

  def change do
    create table(:choirleaders) do
      add :choir_group_id, :integer
      add :apostle_area_id, :integer
      add :apostle_district_id, :integer
      add :congrgation_id, :integer
      add :first_name, :string
      add :last_name, :string
      add :position, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
