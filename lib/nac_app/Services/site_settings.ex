defmodule NacApp.SiteSettings do
  @moduledoc """
  Site-wide feature settings controlled by administrators.
  """

  alias NacApp.LogsService
  alias NacApp.Repo
  alias NacApp.SiteSettings.SiteSetting

  @landing_attendance_button_key "landing_attendance_button"
  @landing_attendance_qr_code_key "landing_attendance_barcode"
  @landing_attendance_qr_program_event_key "landing_attendance_qr_program_event"
  @landing_attendance_qr_practice_date_key "landing_attendance_qr_practice_date"
  @landing_choir_register_button_key "landing_choir_register_button"

  def landing_attendance_button_enabled? do
    not is_nil(active_landing_attendance_scope())
  end

  def landing_attendance_button_enabled?(scope) do
    active_landing_attendance_scope() == normalize_scope(scope)
  end

  def set_landing_attendance_button_enabled(enabled, user_id \\ nil) do
    set_landing_attendance_button_enabled(enabled, user_id, "all")
  end

  def set_landing_attendance_button_enabled(enabled, user_id, scope) do
    value =
      if truthy?(enabled) do
        normalize_scope(scope) || "all"
      else
        "false"
      end

    set_value(@landing_attendance_button_key, value, user_id)
  end

  def active_landing_attendance_scope do
    case get_setting(@landing_attendance_button_key) do
      %SiteSetting{value: value} -> normalize_scope(value)
      nil -> nil
    end
  end

  def landing_attendance_qr_code_enabled? do
    enabled?(@landing_attendance_qr_code_key)
  end

  def set_landing_attendance_qr_code_enabled(enabled, user_id \\ nil) do
    set_boolean(@landing_attendance_qr_code_key, enabled, user_id)
  end

  def landing_attendance_qr_program_event_id do
    case get_setting(@landing_attendance_qr_program_event_key) do
      %SiteSetting{value: value} -> parse_integer(value)
      nil -> nil
    end
  end

  def landing_attendance_qr_practice_date do
    case get_setting(@landing_attendance_qr_practice_date_key) do
      %SiteSetting{value: value} -> parse_date(value)
      nil -> nil
    end
  end

  def set_landing_attendance_qr_config(attrs, user_id \\ nil) do
    program_event_id = attrs |> Map.get("program_event_id") |> parse_integer()
    practice_date = attrs |> Map.get("practice_date") |> parse_date()

    with {:program_event_id, id} when not is_nil(id) <- {:program_event_id, program_event_id},
         {:practice_date, %Date{} = date} <- {:practice_date, practice_date},
         {:ok, program_setting} <-
           set_value(@landing_attendance_qr_program_event_key, Integer.to_string(id), user_id),
         {:ok, date_setting} <-
           set_value(@landing_attendance_qr_practice_date_key, Date.to_iso8601(date), user_id) do
      {:ok, %{program_event: program_setting, practice_date: date_setting}}
    else
      {:program_event_id, _value} -> {:error, :program_event_required}
      {:practice_date, _value} -> {:error, :practice_date_required}
      {:error, reason} -> {:error, reason}
    end
  end

  def landing_choir_register_button_enabled? do
    enabled?(@landing_choir_register_button_key)
  end

  def set_landing_choir_register_button_enabled(enabled, user_id \\ nil) do
    set_boolean(@landing_choir_register_button_key, enabled, user_id)
  end

  def enabled?(key) do
    case get_setting(key) do
      %SiteSetting{value: value} -> value == "true"
      nil -> false
    end
  end

  def get_setting(key) do
    Repo.get_by(SiteSetting, key: key)
  end

  def set_boolean(key, enabled, user_id \\ nil) do
    value = if truthy?(enabled), do: "true", else: "false"
    set_value(key, value, user_id)
  end

  def set_value(key, value, user_id \\ nil) do
    attrs = %{
      "key" => key,
      "value" => value,
      "updated_by" => user_id
    }

    case get_setting(key) do
      nil ->
        %SiteSetting{}
        |> SiteSetting.changeset(Map.put(attrs, "created_by", user_id))
        |> Repo.insert()
        |> LogsService.record_result("create_site_setting", attrs)

      %SiteSetting{} = setting ->
        setting
        |> SiteSetting.changeset(attrs)
        |> Repo.update()
        |> LogsService.record_result("update_site_setting", attrs)
    end
  end

  defp truthy?(value) when value in [true, "true", "on", "1", 1], do: true
  defp truthy?(_value), do: false

  defp normalize_scope(value) do
    value = value |> to_string() |> String.trim()

    case value do
      "" -> nil
      "false" -> nil
      "off" -> nil
      "0" -> nil
      "true" -> "all"
      scope -> scope
    end
  end

  defp parse_integer(value) do
    case Integer.parse(to_string(value || "")) do
      {integer, ""} -> integer
      _invalid -> nil
    end
  end

  defp parse_date(%Date{} = date), do: date

  defp parse_date(value) do
    case Date.from_iso8601(to_string(value || "")) do
      {:ok, date} -> date
      {:error, _reason} -> nil
    end
  end
end
