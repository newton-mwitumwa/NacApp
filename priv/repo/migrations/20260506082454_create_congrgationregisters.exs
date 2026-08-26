defmodule NacApp.Repo.Migrations.CreateCongrgationregisters do
  use Ecto.Migration

  def change do
    create table(:congrgationregisters) do
      add :congregation_id, :integer
      add :first_name, :string
      add :last_name, :string
      add :mobile_number, :string
      add :choir_category, :string
      add :choir_group, :string
      add :member_number, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
