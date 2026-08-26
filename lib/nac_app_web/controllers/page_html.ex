defmodule NacAppWeb.PageHTML do
  @moduledoc """
  This module contains pages rendered by PageController.

  See the `page_html` directory for all templates available.
  """
  use NacAppWeb, :html

  alias NacAppWeb.RoleAccess

  embed_templates "page_html/*"

  defp can_access?(current_user, path) do
    RoleAccess.can?(current_user, RoleAccess.permission_for_path(path))
  end

  defp landing_program_event_name(program_event_names, id) do
    Map.get(program_event_names, id, "Program event ##{id}")
  end

  defp format_rehearsal_plan_date(nil), do: "Date to be announced"

  defp format_rehearsal_plan_date(%Date{} = date) do
    Calendar.strftime(date, "%d %b %Y")
  end

  defp rehearsal_plan_lines(nil), do: []

  defp rehearsal_plan_lines(plan) do
    plan
    |> String.split(["\r\n", "\n"])
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
  end

  defp choir_level_checked?(form, value) do
    values =
      form[:choir_level_ids_list].value ||
        form[:choir_level_ids].value ||
        []

    values
    |> List.wrap()
    |> Enum.map(&to_string/1)
    |> Enum.member?(to_string(value))
  end

  defp format_announcement_datetime(nil), do: "Date to be announced"

  defp format_announcement_datetime(%NaiveDateTime{} = datetime) do
    Calendar.strftime(datetime, "%d %b %Y, %H:%M")
  end
end
