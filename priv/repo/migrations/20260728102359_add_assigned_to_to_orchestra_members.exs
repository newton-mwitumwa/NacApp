defmodule NacApp.Repo.Migrations.AddAssignedToToOrchestraMembers do
  use Ecto.Migration

  def change do
    alter table(:orchestra_members) do
      add :assigned_to, :string
    end
  end
end
