defmodule NacApp.Repo.Migrations.CreateChoirlevels do
  use Ecto.Migration

  def change do
    create table(:choirlevels) do
      add :level_name, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
