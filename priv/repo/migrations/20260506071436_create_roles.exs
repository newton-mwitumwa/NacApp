defmodule NacApp.Repo.Migrations.CreateRoles do
  use Ecto.Migration

  def change do
    create table(:roles) do
      add :is_stuff, :string
      add :role_name, :string
      add :rights, :map
      add :role, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
