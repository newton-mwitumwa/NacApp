defmodule NacApp.Repo.Migrations.CreateChurchregisters do
  use Ecto.Migration

  def change do
    create table(:churchregisters) do
      add :apostle_area_id, :integer
      add :apostle_district_id, :integer
      add :congregation_id, :integer
      add :first_name, :string
      add :last_name, :string
      add :date_of_baptism, :date
      add :baptised_by, :string
      add :holy_sealing_date, :date
      add :sealed_by, :string
      add :date_of_birth, :date
      add :member_number, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
