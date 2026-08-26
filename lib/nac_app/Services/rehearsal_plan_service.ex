defmodule NacApp.RehearsalPlanService do
  import Ecto.Query, warn: false

  alias NacApp.LogsService
  alias NacApp.RehearsalPlanService.RehearsalPlan
  alias NacApp.Repo

  def list_rehearsal_plans do
    RehearsalPlan
    |> order_by([plan], desc: plan.date, desc: plan.inserted_at)
    |> Repo.all()
  end

  def list_dashboard_rehearsal_plans do
    RehearsalPlan
    |> where([plan], plan.show_on_dashboard == true)
    |> order_by([plan], asc: plan.date, desc: plan.inserted_at)
    |> Repo.all()
  end

  def get_rehearsal_plan!(id), do: Repo.get!(RehearsalPlan, id)

  def create_rehearsal_plan(attrs) do
    %RehearsalPlan{}
    |> RehearsalPlan.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_rehearsal_plan", attrs)
  end

  def update_rehearsal_plan(%RehearsalPlan{} = rehearsal_plan, attrs) do
    rehearsal_plan
    |> RehearsalPlan.changeset(attrs)
    |> Repo.update()
    |> log_result("update_rehearsal_plan", attrs)
  end

  def delete_rehearsal_plan(%RehearsalPlan{} = rehearsal_plan) do
    Repo.delete(rehearsal_plan)
    |> log_result("delete_rehearsal_plan", rehearsal_plan)
  end

  def show_on_dashboard(id) do
    id
    |> get_rehearsal_plan!()
    |> update_rehearsal_plan(%{"show_on_dashboard" => true})
  end

  def hide_from_dashboard(id) do
    id
    |> get_rehearsal_plan!()
    |> update_rehearsal_plan(%{"show_on_dashboard" => false})
  end

  def change_rehearsal_plan(%RehearsalPlan{} = rehearsal_plan, attrs \\ %{}) do
    RehearsalPlan.changeset(rehearsal_plan, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
