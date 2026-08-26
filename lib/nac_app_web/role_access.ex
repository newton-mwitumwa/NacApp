defmodule NacAppWeb.RoleAccess do
  @moduledoc """
  Role permission helpers for route, template, and LiveView action checks.
  """

  alias NacApp.RoleService

  @managed_tables [
    {"user", ~r"^/user(?:_manage)?(?:/|$)"},
    {"user_role", ~r"^/roles(?:/|$)"},
    {"apostle_area", ~r"^/apostlearea(?:/|$)"},
    {"apostle_district", ~r"^/apostledistricts(?:/|$)"},
    {"apostle_sub_district", ~r"^/apostlesubdistricts(?:/|$)"},
    {"congregation", ~r"^/congregations(?:/|$)"},
    {"minister", ~r"^/(?:ministers|minister_manage|apostles)(?:/|$)"},
    {"region", ~r"^/region(?:/|$)"},
    {"attendance_register", ~r"^/attendance_register(?:/|$)"},
    {"apostle_area_register", ~r"^/apostle_area_register(?:/|$)"},
    {"apostle_district_register", ~r"^/apostle_district_register(?:/|$)"},
    {"congregation_register",
     ~r"^/(?:apostle_congregation_register|congrgationregisters)(?:/|$)"},
    {"choir_level", ~r"^/(?:choirlevels|choir_levels)(?:/|$)"},
    {"church_register", ~r"^/(?:church_register|churchregisters)(?:/|$)"},
    {"orchestra_member", ~r"^/orchestra_members(?:/|$)"},
    {"orchestra_instrument", ~r"^/orchestra_instruments(?:/|$)"},
    {"choir_group", ~r"^/(?:choirgroups|choir_group_management)(?:/|$)"},
    {"choir_leader", ~r"^/(?:choirleaders|choir_leader_management)(?:/|$)"},
    {"ticket_class", ~r"^/(?:ticketclasses|ticket_class)(?:/|$)"},
    {"ticket_allocation", ~r"^/(?:ticketallocation|ticket_allocation)(?:/|$)"},
    {"announcement", ~r"^/announcements(?:/|$)"},
    {"theme", ~r"^/themes(?:/|$)"},
    {"program_event", ~r"^/program_events(?:/|$)"},
    {"rehearsal_plan", ~r"^/rehearsal_plans(?:/|$)"},
    {"history_entry", ~r"^/history_settings(?:/|$)"},
    {"log", ~r"^/logs(?:/|$)"},
    {"pdf_music", ~r"^/(?:pdf_music_management|pdfmusics)(?:/|$)"},
    {"audio_class_group", ~r"^/audio_class_group(?:/|$)"},
    {"audio_music", ~r"^/audio_music_management(?:/|$)"},
    {"feedback", ~r"^/feedback(?:/|$)"}
  ]

  @explicit_permissions for {table, _pattern} <- @managed_tables,
                            action <- ~w(create update view delete),
                            do: "#{action}_#{table}"

  @dashboard_visibility_permissions ~w(
    view_dashboard_totals
    view_dashboard_choir_analytics
    view_dashboard_ministers_table
    view_dashboard_search
    view_dashboard_notifications
  )

  @explicit_permissions @explicit_permissions ++ @dashboard_visibility_permissions

  @public_authenticated_paths [
    ~r"^/global_search/?$",
    ~r"^/users/session/keep_alive/?$"
  ]

  @dashboard_paths [
    ~r"^/dashboard/?$"
  ]

  @report_paths [
    ~r"^/choir_reports/?$",
    ~r"^/music_pdf_reports/?$",
    ~r"^/music_leaders_reports/?$",
    ~r"^/downloaded_pdf_reports/?$"
  ]

  @landing_paths [
    {"dashboard", "/dashboard"},
    {"view_region", "/region"},
    {"view_attendance_register", "/attendance_register"},
    {"view_apostle_area_register", "/apostle_area_register"},
    {"view_apostle_district_register", "/apostle_district_register"},
    {"view_congregation_register", "/apostle_congregation_register"},
    {"view_church_register", "/church_register"},
    {"view_orchestra_member", "/orchestra_members"},
    {"view_orchestra_instrument", "/orchestra_instruments"},
    {"view_minister", "/minister_manage"},
    {"view_user", "/user"},
    {"view_user_role", "/roles"},
    {"view_apostle_area", "/apostlearea"},
    {"view_apostle_district", "/apostledistricts"},
    {"view_apostle_sub_district", "/apostlesubdistricts"},
    {"view_congregation", "/congregations"},
    {"view_choir_level", "/choirlevels"},
    {"view_choir_group", "/choir_group_management"},
    {"view_choir_leader", "/choir_leader_management"},
    {"view_ticket_class", "/ticket_class"},
    {"view_ticket_allocation", "/ticket_allocation"},
    {"view_announcement", "/announcements"},
    {"view_theme", "/themes"},
    {"view_program_event", "/program_events"},
    {"view_rehearsal_plan", "/rehearsal_plans"},
    {"view_history_entry", "/history_settings"},
    {"view_log", "/logs"},
    {"view_pdf_music", "/pdf_music_management"},
    {"view_audio_class_group", "/audio_class_group"},
    {"view_audio_music", "/audio_music_management"},
    {"view_feedback", "/feedback"}
  ]

  def permission_for_path(path) do
    path = path |> to_string() |> String.split("?") |> List.first()

    cond do
      matches_any?(path, @public_authenticated_paths) ->
        nil

      matches_any?(path, @dashboard_paths) ->
        "dashboard"

      matches_any?(path, @report_paths) ->
        "reports"

      table = table_for_path(path) ->
        table_permission(table, path_action(path))

      String.ends_with?(path, "/new") ->
        "create_any_utility"

      Regex.match?(~r"/\d+/(edit|reject|print-setup)/?$", path) ->
        "update_any_utility"

      Regex.match?(~r"/\d+/view/?$", path) ->
        "view_any_utility"

      Regex.match?(~r"/\d+/?$", path) ->
        "view_any_utility"

      true ->
        "view_any_utility"
    end
  end

  def permission_for_event(event, path, live_action \\ nil)

  def permission_for_event("delete", path, _live_action), do: action_permission(path, :delete)
  def permission_for_event("active", path, _live_action), do: action_permission(path, :update)
  def permission_for_event("activate", path, _live_action), do: action_permission(path, :update)
  def permission_for_event("unblock", path, _live_action), do: action_permission(path, :update)
  def permission_for_event("deactivate", path, _live_action), do: action_permission(path, :update)

  def permission_for_event("reset_password", path, _live_action),
    do: action_permission(path, :update)

  def permission_for_event("approve", path, _live_action), do: action_permission(path, :update)

  def permission_for_event("save_rejection", path, _live_action),
    do: action_permission(path, :update)

  def permission_for_event("upload_attendance", path, _live_action),
    do: action_permission(path, :create)

  def permission_for_event("validate_upload", path, _live_action),
    do: action_permission(path, :create)

  def permission_for_event("cancel-upload", path, _live_action),
    do: action_permission(path, :create)

  def permission_for_event("save", path, live_action) do
    cond do
      live_action in [
        :new,
        :region_new,
        :area_register_new,
        :district_register_new,
        :area_new,
        :district_new,
        :congregation_new
      ] ->
        action_permission(path, :create)

      live_action in [
        :edit,
        :region_edit,
        :area_register_edit,
        :district_register_edit,
        :transfer,
        :region_transfer,
        :area_register_transfer,
        :district_register_transfer,
        :area_edit,
        :district_edit,
        :congregation_edit
      ] ->
        action_permission(path, :update)

      String.ends_with?(normalize_path(path), "/new") ->
        action_permission(path, :create)

      Regex.match?(~r"/\d+/(?:edit|transfer)/?$", normalize_path(path)) ->
        action_permission(path, :update)

      true ->
        action_permission(path, :update)
    end
  end

  def permission_for_event(_event, _path, _live_action), do: nil

  def can?(_user, nil), do: true
  def can?(nil, _permission), do: false

  def can?(%{role_id: role_id}, permission) do
    role_id
    |> RoleService.get_role()
    |> role_can?(permission)
  end

  def can?(_user, _permission), do: false

  def role_can?(nil, _permission), do: false

  def role_can?(role, permission) do
    active_role?(role) and
      (enabled?(role.rights, permission) or
         (admin_role?(role) and permission not in @explicit_permissions))
  end

  def admin?(nil), do: false
  def admin?(user), do: user |> Map.get(:role_id) |> RoleService.get_role() |> admin_role?()

  def system_access?(nil), do: false

  def system_access?(user) do
    case user |> Map.get(:role_id) |> RoleService.get_role() do
      %{status: status, rights: rights}
      when status in ["A", "active", "Active"] and is_map(rights) ->
        Enum.any?(rights, fn
          {"is_stuff", _value} -> false
          {_permission, value} -> enabled_value?(value)
        end)

      _role ->
        false
    end
  end

  def landing_path(user) do
    Enum.find_value(@landing_paths, "/#login", fn {permission, path} ->
      if can?(user, permission), do: path
    end)
  end

  defp admin_role?(nil), do: false

  defp admin_role?(role) do
    enabled_value?(role.is_stuff) or enabled?(role.rights, "is_stuff")
  end

  defp active_role?(role), do: role.status in ["A", "active", "Active"]

  defp enabled?(rights, permission) when is_map(rights) do
    rights
    |> Map.get(permission)
    |> enabled_value?()
  end

  defp enabled?(_rights, _permission), do: false

  defp enabled_value?(value) do
    value
    |> to_string()
    |> String.trim()
    |> String.downcase()
    |> Kernel.in(["true", "yes", "1"])
  end

  defp action_permission(path, action) do
    path = normalize_path(path)

    case table_for_path(path) do
      nil -> utility_action_permission(action)
      table -> table_permission(table, action)
    end
  end

  defp table_permission(table, action) when action in [:create, :update, :delete],
    do: "#{action}_#{table}"

  defp table_permission(table, _action), do: "view_#{table}"

  defp path_action(path) do
    cond do
      String.ends_with?(path, "/new") -> :create
      Regex.match?(~r"/(?:\d+/)?(?:edit|transfer|reject|print-setup)/?$", path) -> :update
      true -> :view
    end
  end

  defp table_for_path(path) do
    Enum.find_value(@managed_tables, fn {table, pattern} ->
      if Regex.match?(pattern, path), do: table
    end)
  end

  defp utility_action_permission(:create), do: "create_any_utility"
  defp utility_action_permission(:update), do: "update_any_utility"
  defp utility_action_permission(:delete), do: "delete_any_utility"
  defp utility_action_permission(_action), do: "view_any_utility"

  defp matches_any?(path, patterns), do: Enum.any?(patterns, &Regex.match?(&1, path))

  defp normalize_path(path) do
    path |> to_string() |> String.split("?") |> List.first()
  end
end
