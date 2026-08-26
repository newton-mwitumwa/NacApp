defmodule NacApp.Repo.Migrations.CreateRehearsalPlans do
  use Ecto.Migration

  def change do
    create table(:rehearsal_plans) do
      add :program_event_id, references(:programevent), null: false
      add :date, :date, null: false
      add :rehearsal_plan, :text, null: false

      timestamps(type: :utc_datetime)
    end

    create index(:rehearsal_plans, [:program_event_id])
    create index(:rehearsal_plans, [:date])
  end
end
