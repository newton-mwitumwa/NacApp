defmodule NacApp.Repo.Migrations.AddShowOnDashboardToRehearsalPlans do
  use Ecto.Migration

  def change do
    alter table(:rehearsal_plans) do
      add :show_on_dashboard, :boolean, null: false, default: false
    end

    create index(:rehearsal_plans, [:show_on_dashboard])
  end
end
