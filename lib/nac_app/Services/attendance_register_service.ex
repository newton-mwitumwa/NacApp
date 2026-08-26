defmodule NacApp.AttendanceRegisterService do
  import Ecto.Query, warn: false

  alias NacApp.AttendanceRegisterService.AttendanceRegister
  alias NacApp.LogsService
  alias NacApp.Repo

  def list_attendance_registers do
    Repo.all(AttendanceRegister)
  end

  def list_visible_attendance_registers do
    AttendanceRegister
    |> where([attendance], attendance.status != "DEL")
    |> order_by([attendance], desc: attendance.practice_date, desc: attendance.inserted_at)
    |> Repo.all()
  end

  def get_attendance_register!(id), do: Repo.get!(AttendanceRegister, id)

  def get_attendance_register_by_member_and_date(member_id, practice_date, program_event_id) do
    Repo.get_by(AttendanceRegister,
      congrgation_register_id: member_id,
      practice_date: practice_date,
      program_event_id: program_event_id
    )
  end

  def get_visible_attendance_register_by_member_and_date(member_id, practice_date) do
    AttendanceRegister
    |> where(
      [attendance],
      attendance.congrgation_register_id == ^member_id and
        attendance.practice_date == ^practice_date and
        attendance.status != "DEL"
    )
    |> order_by([attendance], desc: attendance.inserted_at)
    |> limit(1)
    |> Repo.one()
  end

  def get_attendance_register_by_member_date_and_scope(
        member_id,
        practice_date,
        register_scope,
        nil,
        program_event_id
      ) do
    AttendanceRegister
    |> where(
      [attendance],
      attendance.congrgation_register_id == ^member_id and
        attendance.practice_date == ^practice_date and
        attendance.register_scope == ^register_scope and
        is_nil(attendance.choir_level_id) and
        attendance.program_event_id == ^program_event_id
    )
    |> Repo.one()
  end

  def get_attendance_register_by_member_date_and_scope(
        member_id,
        practice_date,
        register_scope,
        choir_level_id,
        program_event_id
      ) do
    AttendanceRegister
    |> where(
      [attendance],
      attendance.congrgation_register_id == ^member_id and
        attendance.practice_date == ^practice_date and
        attendance.register_scope == ^register_scope and
        attendance.choir_level_id == ^choir_level_id and
        attendance.program_event_id == ^program_event_id
    )
    |> Repo.one()
  end

  def create_attendance_register(attrs) do
    %AttendanceRegister{}
    |> AttendanceRegister.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_attendance_register", attrs)
  end

  def upsert_attendance_register(attrs) do
    member_id = attrs |> value_from("congrgation_register_id") |> normalize_member_id()
    practice_date = attrs |> value_from("practice_date") |> normalize_practice_date()
    register_scope = attrs |> value_from("register_scope") |> normalize_register_scope()
    choir_level_id = attrs |> value_from("choir_level_id") |> normalize_choir_level_id()
    program_event_id = attrs |> value_from("program_event_id") |> normalize_id()

    attrs =
      attrs
      |> put_normalized_value("register_scope", register_scope)
      |> put_normalized_value("choir_level_id", choir_level_id)
      |> put_normalized_value("program_event_id", program_event_id)

    case get_attendance_register_by_member_date_and_scope(
           member_id,
           practice_date,
           register_scope,
           choir_level_id,
           program_event_id
         ) do
      nil ->
        create_attendance_register(attrs)

      %AttendanceRegister{} = attendance ->
        update_attendance_register(attendance, drop_created_by(attrs))
    end
  end

  def upsert_attendance_registers(attrs_list) when is_list(attrs_list) do
    Repo.transaction(fn ->
      attrs_list
      |> Enum.reduce_while([], fn attrs, records ->
        case upsert_attendance_register(attrs) do
          {:ok, attendance} -> {:cont, [attendance | records]}
          {:error, changeset} -> Repo.rollback(changeset)
        end
      end)
      |> Enum.reverse()
    end)
  end

  def update_attendance_register(%AttendanceRegister{} = attendance_register, attrs) do
    attendance_register
    |> AttendanceRegister.changeset(attrs)
    |> Repo.update()
    |> log_result("update_attendance_register", attrs)
  end

  def soft_delete_attendance_register(id, user_id) do
    id
    |> get_attendance_register!()
    |> update_attendance_register(%{"status" => "DEL", "updated_by" => user_id})
  end

  def change_attendance_register(%AttendanceRegister{} = attendance_register, attrs \\ %{}) do
    AttendanceRegister.changeset(attendance_register, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result

  defp drop_created_by(attrs) do
    attrs
    |> Map.delete(:created_by)
    |> Map.delete("created_by")
  end

  defp value_from(attrs, key) do
    Map.get(attrs, key) || Map.get(attrs, String.to_existing_atom(key))
  rescue
    ArgumentError -> Map.get(attrs, key)
  end

  defp normalize_member_id(value) when is_integer(value), do: value

  defp normalize_member_id(value) do
    case Integer.parse(to_string(value)) do
      {id, ""} -> id
      _ -> value
    end
  end

  defp normalize_practice_date(%Date{} = date), do: date

  defp normalize_practice_date(value) do
    case Date.from_iso8601(to_string(value)) do
      {:ok, date} -> date
      {:error, _reason} -> value
    end
  end

  defp normalize_register_scope(value) do
    value
    |> to_string()
    |> String.trim()
    |> case do
      "" -> "member"
      scope -> scope
    end
  end

  defp normalize_choir_level_id(nil), do: nil
  defp normalize_choir_level_id(""), do: nil
  defp normalize_choir_level_id(value) when is_integer(value), do: value

  defp normalize_choir_level_id(value) do
    case Integer.parse(to_string(value)) do
      {id, ""} -> id
      _invalid -> nil
    end
  end

  defp normalize_id(nil), do: nil
  defp normalize_id(""), do: nil
  defp normalize_id(value) when is_integer(value), do: value

  defp normalize_id(value) do
    case Integer.parse(to_string(value)) do
      {id, ""} -> id
      _invalid -> nil
    end
  end

  defp put_normalized_value(attrs, key, value) do
    cond do
      Map.has_key?(attrs, key) ->
        Map.put(attrs, key, value)

      Map.has_key?(attrs, String.to_existing_atom(key)) ->
        Map.put(attrs, String.to_existing_atom(key), value)

      true ->
        Map.put(attrs, key, value)
    end
  rescue
    ArgumentError -> Map.put(attrs, key, value)
  end
end
