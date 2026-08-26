defmodule NacApp.Repo.Migrations.AddGivenToAndOwnershipToOrchestraInstruments do
  use Ecto.Migration

  def change do
    alter table(:orchestra_instruments) do
      add :given_to, :string
      add :ownership, :string, default: "church", null: false
    end
  end
end
