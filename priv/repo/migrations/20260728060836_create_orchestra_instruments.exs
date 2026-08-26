defmodule NacApp.Repo.Migrations.CreateOrchestraInstruments do
  use Ecto.Migration

  def change do
    create table(:orchestra_instruments) do
      add :asset_tag, :string
      add :instrument_name, :string
      add :model, :string
      add :serial_number, :string
      add :condition, :string
      add :status, :string, default: "D"
      add :congregation_id, :integer
      add :department, :string
      add :updated_by, :integer
      add :created_by, :integer
      add :category, :string

      timestamps(type: :utc_datetime)
    end

    create index(:orchestra_instruments, [:asset_tag])
    create index(:orchestra_instruments, [:serial_number])
    create index(:orchestra_instruments, [:congregation_id])
  end
end
