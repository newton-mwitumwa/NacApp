defmodule NacApp.ProgramEventService do
  import Ecto.Query, warn: false

  alias NacApp.LogsService
  alias NacApp.ProgramEventService.ProgramEvent
  alias NacApp.Repo

  def list_program_events do
    ProgramEvent
    |> order_by([event], asc: event.program_name)
    |> Repo.all()
  end

  def list_active_program_events do
    ProgramEvent
    |> where([event], event.status in ["A", "active", "Active"])
    |> order_by([event], asc: event.program_name)
    |> Repo.all()
  end

  def program_event_name_map(ids) do
    ids =
      ids
      |> List.wrap()
      |> Enum.reject(&is_nil/1)
      |> Enum.uniq()

    ProgramEvent
    |> where([event], event.id in ^ids)
    |> select([event], {event.id, event.program_name})
    |> Repo.all()
    |> Map.new()
  end

  def get_program_event!(id), do: Repo.get!(ProgramEvent, id)

  def get_active_program_event(id) do
    ProgramEvent
    |> where([event], event.id == ^id and event.status in ["A", "active", "Active"])
    |> Repo.one()
  end

  def create_program_event(attrs) do
    %ProgramEvent{}
    |> ProgramEvent.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_program_event", attrs)
  end

  def update_program_event(%ProgramEvent{} = program_event, attrs) do
    program_event
    |> ProgramEvent.changeset(attrs)
    |> Repo.update()
    |> log_result("update_program_event", attrs)
  end

  def activate_program_event(id, user_id) do
    id
    |> get_program_event!()
    |> update_program_event(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_program_event(id, user_id) do
    id
    |> get_program_event!()
    |> update_program_event(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_program_event(id, user_id) do
    id
    |> get_program_event!()
    |> update_program_event(%{"status" => "DEL", "updated_by" => user_id})
  end

  def change_program_event(%ProgramEvent{} = program_event, attrs \\ %{}) do
    ProgramEvent.changeset(program_event, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
