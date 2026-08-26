defmodule NacApp.Repo.Migrations.CreateProgramevent do
  use Ecto.Migration

  def change do
    create table(:programevent) do
      add :program_code, :string, null: false
      add :program_name, :string, null: false
      add :created_by, :integer, null: false
      add :updated_by, :integer
      add :status, :string, null: false, default: "D"

      timestamps(type: :utc_datetime)
    end

    create unique_index(:programevent, [:program_code])
    create index(:programevent, [:status])
  end
end
