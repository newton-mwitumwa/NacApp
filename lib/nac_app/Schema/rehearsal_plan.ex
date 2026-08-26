defmodule NacApp.RehearsalPlanService.RehearsalPlan do
  use Ecto.Schema
  import Ecto.Changeset

  schema "rehearsal_plans" do
    field :program_event_id, :integer
    field :date, :date
    field :rehearsal_plan, :string
    field :show_on_dashboard, :boolean, default: false

    timestamps(type: :utc_datetime)
  end

  def changeset(rehearsal_plan, attrs) do
    rehearsal_plan
    |> cast(attrs, [:program_event_id, :date, :rehearsal_plan, :show_on_dashboard])
    |> validate_required([:program_event_id, :date, :rehearsal_plan])
  end
end
