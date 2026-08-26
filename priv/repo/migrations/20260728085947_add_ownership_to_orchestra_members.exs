defmodule NacApp.Repo.Migrations.AddOwnershipToOrchestraMembers do
  use Ecto.Migration

  def change do
    alter table(:orchestra_members) do
      add :ownership, :string, default: "church", null: false
    end
  end
end
