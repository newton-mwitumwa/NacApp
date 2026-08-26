defmodule NacAppWeb.PageController do
  use NacAppWeb, :controller

  import Phoenix.Component, only: [to_form: 2]

  alias NacApp.ApostleService
  alias NacApp.AnnouncementsService
  alias NacApp.AudioMusicService
  alias NacApp.AttendanceRegisterService
  alias NacApp.ChoirLevelRegisterService
  alias NacApp.ChoirLeaderService
  alias NacApp.ChurchRegisterService
  alias NacApp.CongregationService
  alias NacApp.CongrgationRegisterService
  alias NacApp.FeedBackService
  alias NacApp.HistoryService
  alias NacApp.OrchestraInstrumentService
  alias NacApp.OrchestraMemberService
  alias NacApp.ProgramEventService
  alias NacApp.RehearsalPlanService
  alias NacApp.SiteSettings
  alias NacApp.ThemeService
  alias NacAppWeb.RoleAccess
  alias NacAppWeb.QRCode

  @qr_attendance_token_salt "qr attendance"
  @qr_attendance_token_max_age 12 * 60 * 60
  @qr_attendance_session_key "qr_attendance_marked"

  @choir_category_options [
    "Main Choir",
    "YPC",
    "Children's Choir",
    "Sign Language Choir",
    "Orchestra"
  ]
  @choir_group_options ["Soprano", "Alto", "Tenor", "Bass", "Instrumentalist", "Leader"]
  def home(conn, _params) do
    landing_rehearsal_plans = RehearsalPlanService.list_dashboard_rehearsal_plans()
    attendance_register_url = public_request_base_url(conn) <> ~p"/qr_attendance"
    show_attendance_button = SiteSettings.landing_attendance_button_enabled?()
    show_attendance_qr_code = qr_attendance_ready?()

    render(conn, :home,
      announcements: AnnouncementsService.list_active_announcements(),
      audio_music_entries: AudioMusicService.list_landing_audio_musics(),
      history_entries: HistoryService.list_active_history_entries(),
      hero_theme: ThemeService.latest_active_theme(),
      show_attendance_button: show_attendance_button,
      show_attendance_qr_code: show_attendance_qr_code,
      attendance_register_url: attendance_register_url,
      attendance_qr_code_uri: ~p"/qr_attendance/code.svg",
      show_choir_register_button: SiteSettings.landing_choir_register_button_enabled?(),
      district_apostle_name: ApostleService.district_apostle_name(),
      chief_apostle_name: ApostleService.chief_apostle_name(),
      landing_rehearsal_plans: landing_rehearsal_plans,
      landing_rehearsal_plan_event_names:
        landing_rehearsal_plans
        |> Enum.map(& &1.program_event_id)
        |> ProgramEventService.program_event_name_map()
    )
  end

  def chrome_devtools_config(conn, _params) do
    send_resp(conn, 204, "")
  end

  def attendance_register(conn, _params) do
    if SiteSettings.landing_attendance_button_enabled?() do
      render_attendance_register(conn)
    else
      conn
      |> put_flash(:error, "Attendance registration is not open right now.")
      |> redirect(to: ~p"/")
    end
  end

  def submit_attendance_register(conn, %{"attendance" => attendance_params}) do
    if SiteSettings.landing_attendance_button_enabled?() do
      save_public_attendance(conn, attendance_params)
    else
      conn
      |> put_flash(:error, "Attendance registration is not open right now.")
      |> redirect(to: ~p"/")
    end
  end

  def qr_attendance(conn, _params) do
    if qr_attendance_ready?() do
      render_qr_attendance(conn)
    else
      conn
      |> put_flash(:error, "QR attendance is not open right now.")
      |> redirect(to: ~p"/")
    end
  end

  def qr_attendance_code(conn, _params) do
    if qr_attendance_ready?() do
      attendance_register_url = public_request_base_url(conn) <> ~p"/qr_attendance"

      conn
      |> put_resp_content_type("image/svg+xml")
      |> put_resp_header("cache-control", "no-store")
      |> send_resp(200, QRCode.svg(attendance_register_url))
    else
      conn
      |> put_resp_content_type("text/plain")
      |> send_resp(404, "QR attendance is not available.")
    end
  end

  def submit_qr_attendance(conn, %{"qr_attendance" => qr_attendance_params}) do
    if qr_attendance_ready?() do
      cond do
        qr_attendance_already_marked?(conn) ->
          conn
          |> put_status(:conflict)
          |> put_flash(:error, "Attendance has already been marked from this device.")
          |> render_qr_attendance(qr_attendance_params)

        verify_qr_attendance_token(conn.params["qr_attendance_token"]) == :error ->
          conn
          |> put_status(:forbidden)
          |> put_flash(:error, "This QR attendance form has expired. Scan the QR code again.")
          |> render_qr_attendance(qr_attendance_params)

        true ->
          save_qr_attendance(conn, qr_attendance_params)
      end
    else
      conn
      |> put_flash(:error, "QR attendance is not open right now.")
      |> redirect(to: ~p"/")
    end
  end

  def choir_member_register(conn, _params) do
    if SiteSettings.landing_choir_register_button_enabled?() do
      render_choir_member_register(conn)
    else
      conn
      |> put_flash(:error, "Choir member registration is not open right now.")
      |> redirect(to: ~p"/")
    end
  end

  def submit_choir_member_register(conn, %{"choir_member" => choir_member_params}) do
    if SiteSettings.landing_choir_register_button_enabled?() do
      save_public_choir_member(conn, choir_member_params)
    else
      conn
      |> put_flash(:error, "Choir member registration is not open right now.")
      |> redirect(to: ~p"/")
    end
  end

  def contact_message(conn, %{"contact" => contact_params}) do
    message =
      case contact_params do
        %{"spam_answer" => "12"} ->
          case FeedBackService.create_contact_feedback(contact_params) do
            {:ok, _feed_back} -> "Thank you. Your message has been received."
            {:error, _changeset} -> "Please complete the contact form and try again."
          end

        _params ->
          "Please answer the spam protection question correctly."
      end

    conn
    |> put_flash(:info, message)
    |> redirect(to: ~p"/#contact")
  end

  def dashboard(conn, params) do
    current_user = conn.assigns.current_user
    show_region? = RoleAccess.can?(current_user, "view_region")
    show_ministers? = RoleAccess.can?(current_user, "view_minister")
    show_church_members? = RoleAccess.can?(current_user, "view_church_register")
    show_choir_members? = RoleAccess.can?(current_user, "view_congregation_register")
    show_choir_leaders? = RoleAccess.can?(current_user, "view_choir_leader")
    show_dashboard_totals? = RoleAccess.can?(current_user, "view_dashboard_totals")

    show_dashboard_choir_analytics? =
      RoleAccess.can?(current_user, "view_dashboard_choir_analytics")

    membership_analysis_level = membership_analysis_level(params)

    membership_location_counts =
      if show_dashboard_choir_analytics?,
        do: CongrgationRegisterService.membership_counts_by_location(membership_analysis_level),
        else: []

    instrument_location_charts =
      if show_dashboard_choir_analytics?,
        do: instrument_location_charts(),
        else: []

    render(conn, :dashboard,
      username: username(current_user),
      user_initials: user_initials(current_user),
      current_user_id: current_user_id(current_user),
      current_user: current_user,
      show_region?: show_region?,
      show_ministers?: show_ministers?,
      show_church_members?: show_church_members?,
      show_choir_members?: show_choir_members?,
      show_choir_leaders?: show_choir_leaders?,
      show_dashboard_search?: RoleAccess.can?(current_user, "view_dashboard_search"),
      show_dashboard_notifications?:
        RoleAccess.can?(current_user, "view_dashboard_notifications"),
      show_dashboard_choir_analytics?: show_dashboard_choir_analytics?,
      show_dashboard_totals?: show_dashboard_totals?,
      total_ministers:
        if(show_dashboard_totals?,
          do: format_count(ApostleService.count_visible_apostles()),
          else: "0"
        ),
      total_church_members:
        if(show_dashboard_totals?,
          do: format_count(ChurchRegisterService.count_visible_churchregisters()),
          else: "0"
        ),
      total_choir_members:
        if(show_dashboard_totals?,
          do: format_count(CongrgationRegisterService.count_visible_congrgationregisters()),
          else: "0"
        ),
      total_choir_leaders:
        if(show_dashboard_totals?,
          do: format_count(ChoirLeaderService.count_visible_choirleaders()),
          else: "0"
        ),
      membership_analysis_level: membership_analysis_level,
      membership_analysis_label: membership_analysis_label(membership_analysis_level),
      membership_analysis_form:
        to_form(%{"level" => membership_analysis_level}, as: :membership_analysis),
      membership_location_counts: membership_location_counts,
      membership_location_total: total_membership_location_count(membership_location_counts),
      membership_location_gradient: membership_location_gradient(membership_location_counts),
      membership_location_colors: membership_location_colors(),
      membership_location_chart: membership_location_chart(membership_location_counts),
      instrument_location_charts: instrument_location_charts
    )
  end

  defp current_user_id(%{id: id}), do: id
  defp current_user_id(_current_user), do: nil

  defp public_request_base_url(conn) do
    request_base_url(conn, public_request_host(conn.host))
  end

  defp request_base_url(conn, host) do
    scheme = conn.scheme |> to_string()

    default_port? =
      (conn.scheme == :http and conn.port == 80) or (conn.scheme == :https and conn.port == 443)

    port = if default_port?, do: "", else: ":#{conn.port}"

    "#{scheme}://#{host}#{port}"
  end

  defp public_request_host(host) when host in ["localhost", "127.0.0.1", "::1"] do
    if Mix.env() == :dev do
      local_private_ipv4() || host
    else
      host
    end
  end

  defp public_request_host(host), do: host

  defp local_private_ipv4 do
    with {:ok, interfaces} <- :inet.getifaddrs() do
      interfaces
      |> Enum.flat_map(fn {_name, options} -> Keyword.get_values(options, :addr) end)
      |> Enum.find(&private_ipv4?/1)
      |> case do
        nil -> nil
        address -> address |> :inet.ntoa() |> to_string()
      end
    else
      _error -> nil
    end
  end

  defp private_ipv4?({10, _b, _c, _d}), do: true
  defp private_ipv4?({172, b, _c, _d}) when b in 16..31, do: true
  defp private_ipv4?({192, 168, _c, _d}), do: true
  defp private_ipv4?(_address), do: false

  defp render_choir_member_register(conn, params \\ %{}, opts \\ []) do
    render(conn, :choir_register,
      choir_member_form: to_form(params, as: :choir_member),
      congregation_options: public_congregation_options(),
      choir_level_options: public_choir_level_options(),
      choir_category_options: @choir_category_options,
      choir_group_options: @choir_group_options,
      generated_member_number: Keyword.get(opts, :generated_member_number)
    )
  end

  defp save_public_choir_member(conn, choir_member_params) do
    attrs =
      choir_member_params
      |> Map.take([
        "congregation_id",
        "first_name",
        "last_name",
        "mobile_number",
        "choir_category",
        "choir_group",
        "choir_level_ids_list"
      ])
      |> Map.put("created_by", 0)
      |> Map.put("updated_by", 0)
      |> Map.put("status", "D")

    case CongrgationRegisterService.create_congrgation_register(attrs) do
      {:ok, register} ->
        conn
        |> put_flash(:info, "Choir member registration submitted successfully.")
        |> render_choir_member_register(%{}, generated_member_number: register.member_number)

      {:error, _changeset} ->
        conn
        |> put_flash(:error, "Please complete the choir member form and try again.")
        |> render_choir_member_register(choir_member_params)
    end
  end

  defp public_congregation_options do
    options =
      CongregationService.list_congregations()
      |> Enum.reject(&deleted_status?(&1.status))
      |> Enum.sort_by(&normalize(&1.congrgation_name))
      |> Enum.map(&{&1.congrgation_name, &1.id})

    if options == [], do: [{"No congregations configured", ""}], else: options
  end

  defp public_choir_level_options do
    ChoirLevelRegisterService.list_active_choirlevels()
    |> Enum.sort_by(&normalize(&1.level_name))
    |> Enum.map(&{&1.level_name, &1.id})
  end

  defp deleted_status?(status), do: status in ["DEL", "deleted", "Deleted"]

  defp normalize(value) do
    value
    |> to_string()
    |> String.downcase()
  end

  defp render_attendance_register(conn, params \\ %{}) do
    render(conn, :attendance_register,
      attendance_form: to_form(params, as: :attendance),
      attendance_status_options: [{"Present", "present"}, {"Missed", "missed"}],
      program_event_name:
        SiteSettings.landing_attendance_qr_program_event_id()
        |> ProgramEventService.get_active_program_event()
        |> program_event_name(),
      practice_date: SiteSettings.landing_attendance_qr_practice_date()
    )
  end

  defp render_qr_attendance(conn, params \\ %{}, opts \\ []) do
    program_event_id = SiteSettings.landing_attendance_qr_program_event_id()
    program_event = ProgramEventService.get_active_program_event(program_event_id)
    practice_date = SiteSettings.landing_attendance_qr_practice_date()

    render(conn, :qr_attendance,
      qr_attendance_form: to_form(params, as: :qr_attendance),
      qr_attendance_token: qr_attendance_token(program_event_id, practice_date),
      qr_attendance_already_marked: qr_attendance_already_marked?(conn),
      program_event_name: program_event_name(program_event),
      practice_date: practice_date,
      marked_member_name: Keyword.get(opts, :marked_member_name)
    )
  end

  defp qr_attendance_token(program_event_id, practice_date) do
    Phoenix.Token.sign(
      NacAppWeb.Endpoint,
      @qr_attendance_token_salt,
      qr_attendance_token_payload(program_event_id, practice_date)
    )
  end

  defp verify_qr_attendance_token(nil), do: :error
  defp verify_qr_attendance_token(""), do: :error

  defp verify_qr_attendance_token(token) do
    current_payload =
      qr_attendance_token_payload(
        SiteSettings.landing_attendance_qr_program_event_id(),
        SiteSettings.landing_attendance_qr_practice_date()
      )

    case Phoenix.Token.verify(NacAppWeb.Endpoint, @qr_attendance_token_salt, token,
           max_age: @qr_attendance_token_max_age
         ) do
      {:ok, ^current_payload} -> :ok
      _other -> :error
    end
  end

  defp qr_attendance_token_payload(program_event_id, practice_date) do
    %{
      "program_event_id" => program_event_id,
      "practice_date" => if(practice_date, do: Date.to_iso8601(practice_date), else: nil),
      "scope" => active_public_qr_scope()
    }
  end

  defp qr_attendance_already_marked?(conn) do
    get_session(conn, @qr_attendance_session_key) == current_qr_attendance_session_value()
  end

  defp mark_qr_attendance_session(conn) do
    put_session(conn, @qr_attendance_session_key, current_qr_attendance_session_value())
  end

  defp current_qr_attendance_session_value do
    case SiteSettings.landing_attendance_qr_practice_date() do
      nil -> nil
      practice_date -> %{"practice_date" => Date.to_iso8601(practice_date)}
    end
  end

  defp program_event_name(nil), do: "Configured program"

  defp program_event_name(program_event) do
    "#{program_event.program_code} - #{program_event.program_name}"
  end

  defp full_name(member) do
    cond do
      Map.has_key?(member, :member_name) ->
        member.member_name |> to_string() |> String.trim()

      true ->
        [member.first_name, member.last_name]
        |> Enum.map(&to_string/1)
        |> Enum.map(&String.trim/1)
        |> Enum.reject(&(&1 == ""))
        |> Enum.join(" ")
    end
  end

  defp save_qr_attendance(conn, qr_attendance_params) do
    man_number = qr_attendance_params |> Map.get("man_number", "") |> String.trim()

    case visible_qr_attendance_member_by_number(man_number) do
      nil ->
        conn
        |> put_flash(:error, "Man number was not found.")
        |> render_qr_attendance(qr_attendance_params)

      member ->
        save_qr_attendance_for_member(conn, qr_attendance_params, member)
    end
  end

  defp save_qr_attendance_for_member(conn, qr_attendance_params, member) do
    scope = active_public_qr_scope()
    program_event_id = SiteSettings.landing_attendance_qr_program_event_id()
    practice_date = SiteSettings.landing_attendance_qr_practice_date()

    cond do
      is_nil(program_event_id) or
          is_nil(ProgramEventService.get_active_program_event(program_event_id)) ->
        conn
        |> put_flash(:error, "QR attendance program is not configured.")
        |> render_qr_attendance(qr_attendance_params)

      is_nil(practice_date) ->
        conn
        |> put_flash(:error, "QR attendance date is not configured.")
        |> render_qr_attendance(qr_attendance_params)

      not qr_member_scope_allowed?(member, scope) ->
        conn
        |> put_flash(:error, "This member is not registered under the QR attendance group.")
        |> render_qr_attendance(qr_attendance_params)

      qr_attendance_program_event_mismatch?(member, program_event_id, practice_date) ->
        conn
        |> put_status(:conflict)
        |> put_flash(:error, "program event not matching")
        |> render_qr_attendance(qr_attendance_params)

      true ->
        attrs =
          member
          |> qr_attendance_attrs(scope, program_event_id, practice_date)

        if qr_attendance_registered?(attrs) do
          conn
          |> put_status(:conflict)
          |> put_flash(:error, "Attendance is already marked for this day.")
          |> render_qr_attendance(qr_attendance_params)
        else
          case AttendanceRegisterService.upsert_attendance_register(attrs) do
            {:ok, _attendance} ->
              conn
              |> mark_qr_attendance_session()
              |> put_flash(:info, "Attendance marked successfully.")
              |> render_qr_attendance(%{}, marked_member_name: full_name(member))

            {:error, _changeset} ->
              conn
              |> put_flash(:error, "Attendance could not be marked. Try again.")
              |> render_qr_attendance(qr_attendance_params)
          end
        end
    end
  end

  defp qr_attendance_registered?(attrs) do
    attendance =
      AttendanceRegisterService.get_attendance_register_by_member_date_and_scope(
        attrs["congrgation_register_id"],
        attrs["practice_date"],
        attrs["register_scope"],
        Map.get(attrs, "choir_level_id"),
        attrs["program_event_id"]
      )

    match?(%{status: status} when status != "DEL", attendance)
  end

  defp qr_attendance_program_event_mismatch?(member, program_event_id, practice_date) do
    member
    |> attendance_member_id()
    |> AttendanceRegisterService.get_visible_attendance_register_by_member_and_date(practice_date)
    |> case do
      nil -> false
      %{program_event_id: ^program_event_id} -> false
      _attendance -> true
    end
  end

  defp save_public_attendance(conn, attendance_params) do
    member_number = attendance_params |> Map.get("member_number", "") |> String.trim()
    active_scope = SiteSettings.active_landing_attendance_scope()
    program_event_id = SiteSettings.landing_attendance_qr_program_event_id()
    practice_date = SiteSettings.landing_attendance_qr_practice_date()

    cond do
      is_nil(active_scope) ->
        conn
        |> put_flash(:error, "Attendance registration is not open right now.")
        |> redirect(to: ~p"/")

      is_nil(program_event_id) or
          is_nil(ProgramEventService.get_active_program_event(program_event_id)) ->
        conn
        |> put_flash(:error, "Attendance program is not configured.")
        |> render_attendance_register(attendance_params)

      is_nil(practice_date) ->
        conn
        |> put_flash(:error, "Attendance date is not configured.")
        |> render_attendance_register(attendance_params)

      true ->
        save_public_attendance_for_member(
          conn,
          attendance_params,
          member_number,
          active_scope,
          program_event_id,
          practice_date
        )
    end
  end

  defp qr_attendance_ready? do
    program_event_id = SiteSettings.landing_attendance_qr_program_event_id()

    SiteSettings.landing_attendance_qr_code_enabled?() and
      not is_nil(program_event_id) and
      not is_nil(ProgramEventService.get_active_program_event(program_event_id)) and
      not is_nil(SiteSettings.landing_attendance_qr_practice_date())
  end

  defp active_public_qr_scope do
    SiteSettings.active_landing_attendance_scope() || "all"
  end

  defp qr_member_scope_allowed?(_member, "all"), do: true

  defp qr_member_scope_allowed?(%OrchestraMemberService.OrchestraMember{}, _scope), do: false

  defp qr_member_scope_allowed?(member, "choir_level:" <> id) do
    choir_level_id = parse_integer(id)
    not is_nil(choir_level_id) and member_in_choir_level?(member, choir_level_id)
  end

  defp qr_member_scope_allowed?(_member, _scope), do: false

  defp qr_attendance_attrs(member, "choir_level:" <> id, program_event_id, practice_date) do
    choir_level_id = parse_integer(id)

    %{
      "congrgation_register_id" => member.id,
      "program_event_id" => program_event_id,
      "practice_date" => practice_date,
      "attendance_status" => "present",
      "register_scope" => "choir_level:#{choir_level_id}",
      "choir_mode" => choir_mode_from_choir_level_id(choir_level_id),
      "choir_level_id" => choir_level_id,
      "congregation_id" => member.congregation_id,
      "notes" => "Submitted from QR attendance",
      "created_by" => 0,
      "updated_by" => 0,
      "status" => "A"
    }
    |> put_public_scope_group_id(choir_level_id)
  end

  defp qr_attendance_attrs(member, _scope, program_event_id, practice_date) do
    %{
      "congrgation_register_id" => attendance_member_id(member),
      "program_event_id" => program_event_id,
      "practice_date" => practice_date,
      "attendance_status" => "present",
      "register_scope" => "all",
      "choir_mode" => "all",
      "congregation_id" => member.congregation_id,
      "notes" => "Submitted from QR attendance",
      "created_by" => 0,
      "updated_by" => 0,
      "status" => "A"
    }
  end

  defp visible_qr_attendance_member_by_number(man_number) do
    CongrgationRegisterService.get_visible_congrgation_register_by_member_number(man_number) ||
      OrchestraMemberService.get_visible_orchestra_member_by_man_number(man_number)
  end

  defp attendance_member_id(%OrchestraMemberService.OrchestraMember{id: id}), do: -abs(id)
  defp attendance_member_id(member), do: member.id

  defp save_public_attendance_for_member(
         conn,
         attendance_params,
         member_number,
         scope,
         program_event_id,
         practice_date
       ) do
    case CongrgationRegisterService.get_visible_congrgation_register_by_member_number(
           member_number
         ) do
      nil ->
        conn
        |> put_flash(:error, "Member number was not found.")
        |> render_attendance_register(attendance_params)

      member ->
        save_public_attendance_for_scope(
          conn,
          attendance_params,
          member,
          scope,
          program_event_id,
          practice_date
        )
    end
  end

  defp save_public_attendance_for_scope(
         conn,
         attendance_params,
         member,
         "choir_level:" <> id,
         program_event_id,
         practice_date
       ) do
    choir_level_id = parse_integer(id)

    cond do
      is_nil(choir_level_id) ->
        conn
        |> put_flash(:error, "Select a valid choir group.")
        |> render_attendance_register(attendance_params)

      not member_in_choir_level?(member, choir_level_id) ->
        conn
        |> put_flash(:error, "This member is not registered under the selected choir group.")
        |> render_attendance_register(attendance_params)

      true ->
        attrs =
          attendance_params
          |> Map.take(["attendance_status", "missed_reason", "notes"])
          |> Map.put("congrgation_register_id", member.id)
          |> Map.put("program_event_id", program_event_id)
          |> Map.put("practice_date", practice_date)
          |> Map.put("register_scope", "choir_level:#{choir_level_id}")
          |> Map.put("choir_mode", choir_mode_from_choir_level_id(choir_level_id))
          |> Map.put("choir_level_id", choir_level_id)
          |> Map.put("congregation_id", member.congregation_id)
          |> put_public_scope_group_id(choir_level_id)
          |> Map.put("created_by", 0)
          |> Map.put("updated_by", 0)
          |> Map.put("status", "A")

        case AttendanceRegisterService.upsert_attendance_register(attrs) do
          {:ok, _attendance} ->
            conn
            |> put_flash(:info, "Attendance registered successfully.")
            |> redirect(to: ~p"/")

          {:error, _changeset} ->
            conn
            |> put_flash(:error, "Please complete the attendance form and try again.")
            |> render_attendance_register(attendance_params)
        end
    end
  end

  defp save_public_attendance_for_scope(
         conn,
         attendance_params,
         member,
         _scope,
         program_event_id,
         practice_date
       ) do
    attrs =
      attendance_params
      |> Map.take(["attendance_status", "missed_reason", "notes"])
      |> Map.put("congrgation_register_id", member.id)
      |> Map.put("program_event_id", program_event_id)
      |> Map.put("practice_date", practice_date)
      |> Map.put("register_scope", "all")
      |> Map.put("choir_mode", "all")
      |> Map.put("congregation_id", member.congregation_id)
      |> Map.put("created_by", 0)
      |> Map.put("updated_by", 0)
      |> Map.put("status", "A")

    case AttendanceRegisterService.upsert_attendance_register(attrs) do
      {:ok, _attendance} ->
        conn
        |> put_flash(:info, "Attendance registered successfully.")
        |> redirect(to: ~p"/")

      {:error, _changeset} ->
        conn
        |> put_flash(:error, "Please complete the attendance form and try again.")
        |> render_attendance_register(attendance_params)
    end
  end

  defp member_in_choir_level?(member, choir_level_id) do
    choir_level_id
    |> CongrgationRegisterService.list_visible_congrgationregisters_by_choir_level()
    |> Enum.any?(&(&1.id == member.id))
  end

  defp put_public_scope_group_id(attrs, choir_level_id) do
    case choir_level_scope_field(choir_level_id) do
      "region_id" -> Map.put(attrs, "region_id", choir_level_id)
      "area_id" -> Map.put(attrs, "area_id", choir_level_id)
      "district_id" -> Map.put(attrs, "district_id", choir_level_id)
      _field -> attrs
    end
  end

  defp choir_level_scope_field(choir_level_id) do
    [choir_level_id]
    |> ChoirLevelRegisterService.choir_level_name_map()
    |> Map.get(choir_level_id, "")
    |> normalize_group_name()
    |> cond_scope_field()
  end

  defp cond_scope_field(level_name) do
    cond do
      String.contains?(level_name, "region") -> "region_id"
      String.contains?(level_name, "district") -> "district_id"
      String.contains?(level_name, "area") -> "area_id"
      true -> nil
    end
  end

  defp choir_mode_from_choir_level_id(choir_level_id) do
    [choir_level_id]
    |> ChoirLevelRegisterService.choir_level_name_map()
    |> Map.get(choir_level_id, "")
    |> normalize_group_name()
    |> cond_choir_mode()
  end

  defp cond_choir_mode(level_name) do
    cond do
      String.contains?(level_name, "region") -> "region"
      String.contains?(level_name, "congregation") -> "congregation"
      String.contains?(level_name, "district") -> "district"
      String.contains?(level_name, "area") -> "area"
      true -> "member"
    end
  end

  defp normalize_group_name(value) do
    value
    |> to_string()
    |> String.downcase()
    |> String.replace(~r/\s+/, " ")
    |> String.trim()
  end

  defp parse_integer(value) do
    case Integer.parse(to_string(value)) do
      {integer, ""} -> integer
      _invalid -> nil
    end
  end

  defp format_count(count) when is_integer(count) do
    count
    |> Integer.to_string()
    |> String.graphemes()
    |> Enum.reverse()
    |> Enum.chunk_every(3)
    |> Enum.map(&Enum.join/1)
    |> Enum.join(",")
    |> String.reverse()
  end

  defp membership_analysis_level(params) do
    case get_in(params, ["membership_analysis", "level"]) do
      level when level in ["region", "area", "district", "congregation"] -> level
      _level -> "area"
    end
  end

  defp membership_analysis_label("region"), do: "Region"
  defp membership_analysis_label("district"), do: "District"
  defp membership_analysis_label("congregation"), do: "Congregation"
  defp membership_analysis_label(_level), do: "Area"

  defp total_membership_location_count(counts) do
    counts
    |> Enum.map(& &1.count)
    |> Enum.sum()
  end

  defp instrument_location_charts do
    [
      {"area", "area", "Instruments", "Area", "No instruments registered yet."},
      {"district", "district", "Instruments", "District", "No instruments registered yet."}
    ]
    |> Enum.map(fn {id, level, eyebrow, label, empty_message} ->
      counts = OrchestraInstrumentService.instrument_counts_by_location(level)
      max_count = counts |> Enum.map(& &1.count) |> Enum.max(fn -> 0 end)

      %{
        id: id,
        eyebrow: eyebrow,
        label: label,
        empty_message: empty_message,
        total: total_membership_location_count(counts),
        bars: instrument_location_bars(counts, max_count)
      }
    end)
  end

  defp instrument_location_bars(counts, max_count) do
    Enum.map(counts, fn location ->
      width =
        if max_count == 0 do
          0
        else
          max(8, round(location.count / max_count * 100))
        end

      Map.put(location, :width, width)
    end)
  end

  defp membership_location_gradient([]), do: "#edf1ff 0deg 360deg"

  defp membership_location_gradient(counts) do
    colors = membership_location_colors()
    total = total_membership_location_count(counts)

    counts
    |> Enum.with_index()
    |> Enum.reduce({[], 0.0}, fn {scope, index}, {segments, start_angle} ->
      angle = if total == 0, do: 0.0, else: scope.count / total * 360.0
      end_angle = start_angle + angle
      color = Enum.at(colors, rem(index, length(colors)))

      {["#{color} #{Float.round(start_angle, 2)}deg #{Float.round(end_angle, 2)}deg" | segments],
       end_angle}
    end)
    |> elem(0)
    |> Enum.reverse()
    |> Enum.join(",")
  end

  defp membership_location_colors do
    ["#25265d", "#ff9818", "#7b6cff", "#ff7a80", "#159a50", "#5261d6", "#d88400"]
  end

  defp membership_location_chart([]) do
    %{
      path: "",
      points: [],
      y_axis_labels: default_member_axis_labels(),
      width: 760,
      grid_x2: 730,
      tooltip_x: 270,
      tooltip_width: 150,
      view_box: "0 0 760 260"
    }
  end

  defp membership_location_chart(location_counts) do
    count = length(location_counts)
    point_gap = 112
    width = max(760, 80 + max(count - 1, 0) * point_gap + 40)
    grid_x2 = width - 30
    step = if count <= 1, do: 0, else: (grid_x2 - 40) / (count - 1)
    max_count = location_counts |> Enum.map(& &1.count) |> Enum.max(fn -> 0 end)

    points =
      location_counts
      |> Enum.with_index()
      |> Enum.map(fn {location, index} ->
        x = Float.round((40 + step * index) * 1.0, 2)
        y = Float.round(member_count_y(location.count, max_count), 2)

        %{
          x: x,
          y: y,
          label: short_location_label(location.name),
          name: location.name,
          count: location.count
        }
      end)

    path =
      points
      |> Enum.with_index()
      |> Enum.map(fn {point, index} ->
        command = if index == 0, do: "M", else: "L"
        "#{command}#{point.x} #{point.y}"
      end)
      |> Enum.join(" ")

    %{
      path: path,
      points: points,
      y_axis_labels: member_axis_labels(max_count),
      width: width,
      grid_x2: grid_x2,
      tooltip_x: max(70, div(width, 2) - 75),
      tooltip_width: 150,
      view_box: "0 0 #{width} 260"
    }
  end

  defp member_count_y(_count, 0), do: 195
  defp member_count_y(count, max_count), do: 195 - count / max_count * 160

  defp default_member_axis_labels do
    [
      %{x: 20, y: 39, label: "0"},
      %{x: 20, y: 79, label: "0"},
      %{x: 20, y: 119, label: "0"},
      %{x: 20, y: 159, label: "0"},
      %{x: 20, y: 199, label: "0"}
    ]
  end

  defp member_axis_labels(max_count) do
    [
      {1.0, 39},
      {0.75, 79},
      {0.5, 119},
      {0.25, 159},
      {0.0, 199}
    ]
    |> Enum.map(fn {ratio, y} ->
      label = round(max_count * ratio) |> format_count()
      %{x: axis_label_x(label), y: y, label: label}
    end)
  end

  defp axis_label_x(label) do
    case String.length(label) do
      length when length >= 4 -> 0
      length when length == 3 -> 7
      length when length == 2 -> 14
      _length -> 20
    end
  end

  defp short_location_label(nil), do: "-"

  defp short_location_label(name) do
    name
    |> to_string()
    |> String.trim()
    |> case do
      "" -> "-"
      value -> if String.length(value) > 12, do: String.slice(value, 0, 12) <> "...", else: value
    end
  end

  defp username(nil), do: "User"

  defp username(user) do
    [user.first_name, user.second_name]
    |> Enum.map(&(&1 |> to_string() |> String.trim()))
    |> Enum.reject(&(&1 == ""))
    |> Enum.join(" ")
    |> case do
      "" -> user.email || "User"
      name -> name
    end
  end

  defp user_initials(nil), do: "U"

  defp user_initials(user) do
    [user.first_name, user.second_name]
    |> Enum.map(fn name ->
      name
      |> to_string()
      |> String.trim()
      |> String.first()
    end)
    |> Enum.reject(&is_nil/1)
    |> Enum.join()
    |> String.upcase()
    |> case do
      "" -> "U"
      initials -> initials
    end
  end
end
