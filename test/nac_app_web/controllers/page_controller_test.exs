defmodule NacAppWeb.PageControllerTest do
  use NacAppWeb.ConnCase

  import NacApp.AnnouncementsServiceFixtures
  import NacApp.ApostleSubdistrictServiceFixtures
  import NacApp.ApostleareaFixtures
  import NacApp.ApostledistrictServiceFixtures
  import NacApp.ChoirLevelRegisterServiceFixtures
  import NacApp.CongregationServiceFixtures
  import NacApp.CongrgationRegisterServiceFixtures
  import NacApp.ProgramEventServiceFixtures
  import NacApp.RoleServiceFixtures
  import NacApp.ThemeServiceFixtures
  import NacApp.UserFixtures

  alias NacApp.AttendanceRegisterService
  alias NacApp.AudioClassGroupService
  alias NacApp.AudioMusicService
  alias NacApp.CongrgationRegisterService
  alias NacApp.FeedBackService
  alias NacApp.HistoryService
  alias NacApp.OrchestraInstrumentService
  alias NacApp.Repo
  alias NacApp.SiteSettings

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert get_resp_header(conn, "cache-control") == [
             "no-store, no-cache, must-revalidate, private"
           ]

    assert document |> LazyHTML.query("#landing-page") |> Enum.any?()
    assert document |> LazyHTML.query("#hero") |> Enum.any?()
    assert document |> LazyHTML.query("#about-us") |> Enum.any?()
    assert document |> LazyHTML.query("#church-services") |> Enum.any?()
    assert document |> LazyHTML.query("#contact") |> Enum.any?()
    assert document |> LazyHTML.query("#get-started-button") |> Enum.any?()
    assert document |> LazyHTML.query("#landing-contact-form") |> Enum.any?()
    assert document |> LazyHTML.query("#login-form input[name='_csrf_token']") |> Enum.any?()
    refute document |> LazyHTML.query("#register-attendance-button") |> Enum.any?()
    refute document |> LazyHTML.query("#register-choir-member-button") |> Enum.any?()
  end

  test "GET / renders configured active history entries", %{conn: conn} do
    {:ok, active_entry} =
      HistoryService.create_history_entry(%{
        year_label: "2026",
        description: "A configurable landing-page milestone.",
        display_order: 1,
        status: "A"
      })

    {:ok, inactive_entry} =
      HistoryService.create_history_entry(%{
        year_label: "Hidden",
        description: "This milestone must not appear.",
        display_order: 2,
        status: "D"
      })

    conn = get(conn, ~p"/")
    document = conn |> html_response(200) |> LazyHTML.from_document()

    assert document |> LazyHTML.query("#history") |> Enum.any?()
    assert document |> LazyHTML.query("a[href='#history']") |> Enum.any?()
    assert document |> LazyHTML.query("#history-entry-#{active_entry.id}") |> Enum.any?()
    refute document |> LazyHTML.query("#history-entry-#{inactive_entry.id}") |> Enum.any?()
  end

  test "GET / hides history section when all history entries are inactive", %{conn: conn} do
    Repo.update_all(NacApp.HistoryService.HistoryEntry, set: [status: "D"])

    {:ok, inactive_entry} =
      HistoryService.create_history_entry(%{
        year_label: "Hidden",
        description: "Disabled landing-page milestone.",
        display_order: 1,
        status: "D"
      })

    conn = get(conn, ~p"/")
    document = conn |> html_response(200) |> LazyHTML.from_document()

    refute document |> LazyHTML.query("#history") |> Enum.any?()
    refute document |> LazyHTML.query("#history-entry-#{inactive_entry.id}") |> Enum.any?()
    refute document |> LazyHTML.query("a[href='#history']") |> Enum.any?()
  end

  test "GET / renders active audio music PDF and audio files on landing page", %{conn: conn} do
    {:ok, category} =
      AudioClassGroupService.create_audio_class_group(%{
        "category_type" => "Choir Practice",
        "created_by" => 1,
        "updated_by" => 1,
        "status" => "A"
      })

    {:ok, active_audio} =
      AudioMusicService.create_audio_music(%{
        "category_type_id" => category.id,
        "pdf_file" => "/uploads/audio_music/pdf/active.pdf",
        "audio_file" => "/uploads/audio_music/audio/active.mp3",
        "video_file" => "/uploads/audio_music/video/active.mp4",
        "created_by" => 1,
        "updated_by" => 1,
        "status" => "A"
      })

    {:ok, hidden_audio} =
      AudioMusicService.create_audio_music(%{
        "category_type_id" => category.id,
        "pdf_file" => "/uploads/audio_music/pdf/hidden.pdf",
        "audio_file" => "/uploads/audio_music/audio/hidden.mp3",
        "video_file" => "/uploads/audio_music/video/hidden.mp4",
        "created_by" => 1,
        "updated_by" => 1,
        "status" => "D"
      })

    conn = get(conn, ~p"/")
    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert document |> LazyHTML.query("#music-library") |> Enum.any?()
    assert document |> LazyHTML.query("#landing-audio-music-#{active_audio.id}") |> Enum.any?()

    assert document
           |> LazyHTML.query("#landing-audio-music-pdf-#{active_audio.id}")
           |> Enum.any?()

    assert document
           |> LazyHTML.query("#landing-audio-music-audio-#{active_audio.id}")
           |> Enum.any?()

    refute document |> LazyHTML.query("#landing-audio-music-#{hidden_audio.id}") |> Enum.any?()
    assert html =~ "/uploads/audio_music/pdf/active.pdf"
    assert html =~ "/uploads/audio_music/audio/active.mp3"
    refute html =~ "/uploads/audio_music/pdf/hidden.pdf"
    refute html =~ "/uploads/audio_music/audio/hidden.mp3"
  end

  test "GET / hides active audio music when its category is hidden", %{conn: conn} do
    {:ok, category} =
      AudioClassGroupService.create_audio_class_group(%{
        "category_type" => "Hidden Category",
        "created_by" => 1,
        "updated_by" => 1,
        "status" => "D"
      })

    {:ok, audio_music} =
      AudioMusicService.create_audio_music(%{
        "category_type_id" => category.id,
        "pdf_file" => "/uploads/audio_music/pdf/category-hidden.pdf",
        "audio_file" => "/uploads/audio_music/audio/category-hidden.mp3",
        "video_file" => "/uploads/audio_music/video/category-hidden.mp4",
        "created_by" => 1,
        "updated_by" => 1,
        "status" => "A"
      })

    conn = get(conn, ~p"/")
    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    refute document |> LazyHTML.query("#landing-audio-music-#{audio_music.id}") |> Enum.any?()
    refute html =~ "/uploads/audio_music/pdf/category-hidden.pdf"
    refute html =~ "/uploads/audio_music/audio/category-hidden.mp3"
  end

  test "GET / renders register attendance button when enabled", %{conn: conn} do
    {:ok, _setting} = SiteSettings.set_landing_attendance_button_enabled(true, 42)

    conn = get(conn, ~p"/")
    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert document |> LazyHTML.query("#register-attendance-button") |> Enum.any?()
    assert html =~ "Register Attendance"
  end

  test "GET / renders printable attendance QR code when enabled", %{conn: conn} do
    program_event = program_event_fixture(status: "A")

    {:ok, _settings} =
      SiteSettings.set_landing_attendance_qr_config(
        %{"program_event_id" => program_event.id, "practice_date" => "2026-05-14"},
        42
      )

    {:ok, _setting} = SiteSettings.set_landing_attendance_qr_code_enabled(true, 42)

    conn = get(conn, ~p"/")
    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert document |> LazyHTML.query("#landing-attendance-qr-code") |> Enum.any?()
    assert document |> LazyHTML.query("#landing-attendance-qr-code-image") |> Enum.any?()
    refute document |> LazyHTML.query("#landing-attendance-qr-code-open") |> Enum.any?()
    refute document |> LazyHTML.query("#landing-attendance-qr-code-print") |> Enum.any?()
    assert html =~ ~p"/qr_attendance/code.svg"
    assert html =~ "http://www.example.com" <> ~p"/qr_attendance"
  end

  test "GET /qr_attendance/code.svg renders QR image when configured", %{conn: conn} do
    program_event = program_event_fixture(status: "A")

    {:ok, _settings} =
      SiteSettings.set_landing_attendance_qr_config(
        %{"program_event_id" => program_event.id, "practice_date" => "2026-05-14"},
        42
      )

    {:ok, _setting} = SiteSettings.set_landing_attendance_qr_code_enabled(true, 42)

    conn = get(conn, ~p"/qr_attendance/code.svg")

    assert response(conn, 200) =~ "<svg"
    assert get_resp_header(conn, "content-type") == ["image/svg+xml; charset=utf-8"]
  end

  test "GET / hides attendance QR code until program and date are configured", %{conn: conn} do
    {:ok, _setting} = SiteSettings.set_landing_attendance_qr_code_enabled(true, 42)

    conn = get(conn, ~p"/")
    document = conn |> html_response(200) |> LazyHTML.from_document()

    refute document |> LazyHTML.query("#landing-attendance-qr-code") |> Enum.any?()
  end

  test "GET /qr_attendance renders QR man number form when configured", %{conn: conn} do
    program_event = program_event_fixture(program_name: "Practice", status: "A")

    {:ok, _settings} =
      SiteSettings.set_landing_attendance_qr_config(
        %{"program_event_id" => program_event.id, "practice_date" => "2026-05-14"},
        42
      )

    {:ok, _setting} = SiteSettings.set_landing_attendance_qr_code_enabled(true, 42)

    conn = get(conn, ~p"/qr_attendance")
    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert document |> LazyHTML.query("#qr-attendance-popup") |> Enum.any?()
    assert document |> LazyHTML.query("#qr-attendance-form") |> Enum.any?()
    assert document |> LazyHTML.query("input[name='qr_attendance[man_number]']") |> Enum.any?()
    assert document |> LazyHTML.query("input[name='qr_attendance_token']") |> Enum.any?()
    assert qr_attendance_token_from_html(html)
  end

  test "GET / renders register choir member button when enabled", %{conn: conn} do
    {:ok, _setting} = SiteSettings.set_landing_choir_register_button_enabled(true, 42)

    conn = get(conn, ~p"/")
    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert document |> LazyHTML.query("#register-choir-member-button") |> Enum.any?()
    assert html =~ "Register Choir Member"
  end

  test "GET /register_choir_member renders choir member popup when enabled", %{conn: conn} do
    congregation_fixture(congrgation_name: "Central Congregation")
    choir_level_fixture(level_name: "Area", status: "A")
    {:ok, _setting} = SiteSettings.set_landing_choir_register_button_enabled(true, 42)

    conn = get(conn, ~p"/register_choir_member")
    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert document |> LazyHTML.query("#choir-register-popup") |> Enum.any?()
    assert document |> LazyHTML.query("#public-choir-register-form") |> Enum.any?()

    assert document
           |> LazyHTML.query("select[name='choir_member[congregation_id]']")
           |> Enum.any?()

    assert document |> LazyHTML.query("input[name='choir_member[first_name]']") |> Enum.any?()

    assert document
           |> LazyHTML.query("input[name='choir_member[choir_level_ids_list][]']")
           |> Enum.any?()

    assert html =~ "Create Choir Register Member"
    assert html =~ "Central Congregation"
  end

  test "POST /register_choir_member creates pending choir member when enabled", %{conn: conn} do
    congregation = congregation_fixture(congrgation_name: "Central Congregation")
    choir_level = choir_level_fixture(level_name: "Area", status: "A")
    {:ok, _setting} = SiteSettings.set_landing_choir_register_button_enabled(true, 42)

    conn =
      post(conn, ~p"/register_choir_member", %{
        "choir_member" => %{
          "congregation_id" => Integer.to_string(congregation.id),
          "first_name" => "Mary",
          "last_name" => "Singer",
          "mobile_number" => "0970000000",
          "choir_category" => "Main Choir",
          "choir_group" => "Soprano",
          "choir_level_ids_list" => [Integer.to_string(choir_level.id)]
        }
      })

    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    [register] = CongrgationRegisterService.list_congrgationregisters()
    assert register.first_name == "Mary"
    assert register.last_name == "Singer"
    assert register.status == "D"
    assert register.created_by == 0
    assert register.member_number =~ ~r/^\d{6}$/
    assert register.choir_level_id == choir_level.id

    assert document |> LazyHTML.query("#public-choir-register-success") |> Enum.any?()
    assert document |> LazyHTML.query("#generated-member-number") |> Enum.any?()
    refute document |> LazyHTML.query("#public-choir-register-form") |> Enum.any?()
    assert html =~ register.member_number
    refute html =~ "Create Choir Register Member"
    refute html =~ "Add a choir member without leaving the register."
  end

  test "GET /register_attendance renders attendance popup when enabled", %{conn: conn} do
    choir_level = choir_level_fixture(level_name: "Region", status: "A")
    program_event = program_event_fixture(status: "A")

    {:ok, _setting} =
      SiteSettings.set_landing_attendance_button_enabled(
        true,
        42,
        "choir_level:#{choir_level.id}"
      )

    {:ok, _settings} =
      SiteSettings.set_landing_attendance_qr_config(
        %{"program_event_id" => program_event.id, "practice_date" => "2026-05-14"},
        42
      )

    conn = get(conn, ~p"/register_attendance")
    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert document |> LazyHTML.query("#attendance-popup") |> Enum.any?()
    assert document |> LazyHTML.query("#public-attendance-form") |> Enum.any?()
    assert document |> LazyHTML.query("#attendance-selected-config") |> Enum.any?()
    assert document |> LazyHTML.query("#attendance-selected-program-event") |> Enum.any?()
    assert document |> LazyHTML.query("#attendance-selected-practice-date") |> Enum.any?()
    refute document |> LazyHTML.query("#attendance-selected-choir-group") |> Enum.any?()
    assert document |> LazyHTML.query("input[name='attendance[member_number]']") |> Enum.any?()
    assert html =~ program_event.program_name
    assert html =~ "14 May 2026"

    refute document
           |> LazyHTML.query("select[name='attendance[program_event_id]']")
           |> Enum.any?()

    refute document |> LazyHTML.query("input[name='attendance[practice_date]']") |> Enum.any?()
    refute document |> LazyHTML.query("select[name='attendance[register_scope]']") |> Enum.any?()
  end

  test "POST /register_attendance saves public attendance", %{conn: conn} do
    choir_level = choir_level_fixture(level_name: "Region", status: "A")
    program_event = program_event_fixture(status: "A")

    {:ok, _setting} =
      SiteSettings.set_landing_attendance_button_enabled(
        true,
        42,
        "choir_level:#{choir_level.id}"
      )

    {:ok, _settings} =
      SiteSettings.set_landing_attendance_qr_config(
        %{"program_event_id" => program_event.id, "practice_date" => "2026-05-14"},
        42
      )

    member =
      congrgation_register_fixture(
        member_number: "123456",
        choir_level_id: choir_level.id,
        choir_level_ids: Integer.to_string(choir_level.id),
        status: "A"
      )

    conn =
      post(conn, ~p"/register_attendance", %{
        "attendance" => %{
          "member_number" => member.member_number,
          "attendance_status" => "present",
          "missed_reason" => "",
          "notes" => "Submitted from landing page"
        }
      })

    assert redirected_to(conn) == ~p"/"
    [attendance] = AttendanceRegisterService.list_attendance_registers()
    assert attendance.congrgation_register_id == member.id
    assert attendance.program_event_id == program_event.id
    assert attendance.practice_date == ~D[2026-05-14]
    assert attendance.attendance_status == "present"
    assert attendance.register_scope == "choir_level:#{choir_level.id}"
    assert attendance.choir_level_id == choir_level.id
    assert attendance.region_id == choir_level.id
    assert attendance.notes == "Submitted from landing page"
  end

  test "POST /qr_attendance marks attendance from man number", %{conn: conn} do
    choir_level = choir_level_fixture(level_name: "Region", status: "A")
    program_event = program_event_fixture(program_name: "Practice", status: "A")
    next_program_event = program_event_fixture(program_name: "Next Practice", status: "A")

    {:ok, _setting} =
      SiteSettings.set_landing_attendance_button_enabled(
        true,
        42,
        "choir_level:#{choir_level.id}"
      )

    {:ok, _settings} =
      SiteSettings.set_landing_attendance_qr_config(
        %{"program_event_id" => program_event.id, "practice_date" => "2026-05-15"},
        42
      )

    {:ok, _setting} = SiteSettings.set_landing_attendance_qr_code_enabled(true, 42)

    member =
      congrgation_register_fixture(
        member_number: "777001",
        first_name: "Grace",
        last_name: "Singer",
        choir_level_id: choir_level.id,
        choir_level_ids: Integer.to_string(choir_level.id),
        status: "A"
      )

    form_conn = get(conn, ~p"/qr_attendance")
    qr_attendance_token = form_conn |> html_response(200) |> qr_attendance_token_from_html()

    conn =
      post(form_conn, ~p"/qr_attendance", %{
        "qr_attendance_token" => qr_attendance_token,
        "qr_attendance" => %{"man_number" => member.member_number}
      })

    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert document |> LazyHTML.query("#qr-attendance-success") |> Enum.any?()
    assert html =~ "Grace Singer"

    [attendance] = AttendanceRegisterService.list_attendance_registers()
    assert attendance.congrgation_register_id == member.id
    assert attendance.program_event_id == program_event.id
    assert attendance.practice_date == ~D[2026-05-15]
    assert attendance.attendance_status == "present"
    assert attendance.register_scope == "choir_level:#{choir_level.id}"
    assert attendance.choir_level_id == choir_level.id
    assert attendance.region_id == choir_level.id
    assert attendance.notes == "Submitted from QR attendance"

    duplicate_conn =
      build_conn()
      |> post(~p"/qr_attendance", %{
        "qr_attendance_token" => qr_attendance_token,
        "qr_attendance" => %{"man_number" => member.member_number}
      })

    html = html_response(duplicate_conn, 409)

    assert html =~ "Attendance is already marked for this day."
    assert [_attendance] = AttendanceRegisterService.list_attendance_registers()

    conn = get(conn, ~p"/qr_attendance")
    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert document |> LazyHTML.query("#qr-attendance-already-marked") |> Enum.any?()
    refute document |> LazyHTML.query("#qr-attendance-form") |> Enum.any?()

    {:ok, _settings} =
      SiteSettings.set_landing_attendance_qr_config(
        %{"program_event_id" => next_program_event.id, "practice_date" => "2026-05-15"},
        42
      )

    conn = get(conn, ~p"/qr_attendance")
    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert document |> LazyHTML.query("#qr-attendance-already-marked") |> Enum.any?()
    refute document |> LazyHTML.query("#qr-attendance-form") |> Enum.any?()

    conn =
      post(conn, ~p"/qr_attendance", %{
        "qr_attendance_token" => qr_attendance_token,
        "qr_attendance" => %{"man_number" => member.member_number}
      })

    html = html_response(conn, 409)
    document = LazyHTML.from_document(html)

    assert document |> LazyHTML.query("#qr-attendance-already-marked") |> Enum.any?()
    assert [_attendance] = AttendanceRegisterService.list_attendance_registers()
  end

  test "POST /qr_attendance rejects missing QR form token", %{conn: conn} do
    choir_level = choir_level_fixture(level_name: "Region", status: "A")
    program_event = program_event_fixture(program_name: "Practice", status: "A")

    {:ok, _setting} =
      SiteSettings.set_landing_attendance_button_enabled(
        true,
        42,
        "choir_level:#{choir_level.id}"
      )

    {:ok, _settings} =
      SiteSettings.set_landing_attendance_qr_config(
        %{"program_event_id" => program_event.id, "practice_date" => "2026-05-15"},
        42
      )

    {:ok, _setting} = SiteSettings.set_landing_attendance_qr_code_enabled(true, 42)

    member =
      congrgation_register_fixture(
        member_number: "777001",
        first_name: "Grace",
        last_name: "Singer",
        choir_level_id: choir_level.id,
        choir_level_ids: Integer.to_string(choir_level.id),
        status: "A"
      )

    conn =
      post(conn, ~p"/qr_attendance", %{
        "qr_attendance" => %{"man_number" => member.member_number}
      })

    html = html_response(conn, 403)
    document = LazyHTML.from_document(html)

    assert document |> LazyHTML.query("#qr-attendance-popup") |> Enum.any?()
    assert html =~ "This QR attendance form has expired"
    assert AttendanceRegisterService.list_attendance_registers() == []
  end

  test "POST /qr_attendance rejects member marked for a different program event on QR date", %{
    conn: conn
  } do
    choir_level = choir_level_fixture(level_name: "Region", status: "A")
    qr_program_event = program_event_fixture(program_name: "QR Practice", status: "A")
    other_program_event = program_event_fixture(program_name: "Other Practice", status: "A")

    {:ok, _setting} =
      SiteSettings.set_landing_attendance_button_enabled(
        true,
        42,
        "choir_level:#{choir_level.id}"
      )

    {:ok, _settings} =
      SiteSettings.set_landing_attendance_qr_config(
        %{"program_event_id" => qr_program_event.id, "practice_date" => "2026-05-15"},
        42
      )

    {:ok, _setting} = SiteSettings.set_landing_attendance_qr_code_enabled(true, 42)

    member =
      congrgation_register_fixture(
        member_number: "777002",
        first_name: "Grace",
        last_name: "Singer",
        choir_level_id: choir_level.id,
        choir_level_ids: Integer.to_string(choir_level.id),
        status: "A"
      )

    {:ok, _attendance} =
      AttendanceRegisterService.create_attendance_register(%{
        "congrgation_register_id" => member.id,
        "program_event_id" => other_program_event.id,
        "practice_date" => ~D[2026-05-15],
        "attendance_status" => "present",
        "register_scope" => "choir_level:#{choir_level.id}",
        "choir_mode" => "region",
        "choir_level_id" => choir_level.id,
        "congregation_id" => member.congregation_id,
        "created_by" => 0,
        "updated_by" => 0,
        "status" => "A"
      })

    form_conn = get(conn, ~p"/qr_attendance")
    qr_attendance_token = form_conn |> html_response(200) |> qr_attendance_token_from_html()

    conn =
      post(form_conn, ~p"/qr_attendance", %{
        "qr_attendance_token" => qr_attendance_token,
        "qr_attendance" => %{"man_number" => member.member_number}
      })

    html = html_response(conn, 409)

    assert html =~ "program event not matching"
    assert [_attendance] = AttendanceRegisterService.list_attendance_registers()
  end

  test "POST /register_attendance uses all scope when all groups are enabled", %{
    conn: conn
  } do
    choir_level = choir_level_fixture(level_name: "Area", status: "A")
    program_event = program_event_fixture(status: "A")
    {:ok, _setting} = SiteSettings.set_landing_attendance_button_enabled(true, 42, "all")

    {:ok, _settings} =
      SiteSettings.set_landing_attendance_qr_config(
        %{"program_event_id" => program_event.id, "practice_date" => "2026-05-14"},
        42
      )

    member =
      congrgation_register_fixture(
        member_number: "654321",
        choir_level_id: choir_level.id,
        choir_level_ids: Integer.to_string(choir_level.id),
        status: "A"
      )

    conn =
      post(conn, ~p"/register_attendance", %{
        "attendance" => %{
          "member_number" => member.member_number,
          "attendance_status" => "present"
        }
      })

    assert redirected_to(conn) == ~p"/"
    [attendance] = AttendanceRegisterService.list_attendance_registers()
    assert attendance.program_event_id == program_event.id
    assert attendance.practice_date == ~D[2026-05-14]
    assert attendance.register_scope == "all"
    assert attendance.choir_mode == "all"
    assert is_nil(attendance.choir_level_id)
  end

  test "POST /contact redirects back to landing contact section", %{conn: conn} do
    conn =
      post(conn, ~p"/contact", %{
        "contact" => %{
          "name" => "Grace Mumba",
          "email" => "grace@example.com",
          "message" => "I need service details.",
          "spam_answer" => "12",
          "consent" => "true"
        }
      })

    assert redirected_to(conn) == ~p"/#contact"
    assert Phoenix.Flash.get(conn.assigns.flash, :info) =~ "received"

    [feed_back] = FeedBackService.list_feedback()
    assert feed_back.reporter_name == "Grace Mumba"
    assert feed_back.reporter_email == "grace@example.com"
    assert feed_back.message == "I need service details."
    assert feed_back.protection_value == "12"
    assert feed_back.isagree == true
    assert feed_back.status == "A"
  end

  test "POST /contact does not save feedback with incorrect spam answer", %{conn: conn} do
    conn =
      post(conn, ~p"/contact", %{
        "contact" => %{
          "name" => "Grace Mumba",
          "email" => "grace@example.com",
          "message" => "I need service details.",
          "spam_answer" => "11",
          "consent" => "true"
        }
      })

    assert redirected_to(conn) == ~p"/#contact"
    assert Phoenix.Flash.get(conn.assigns.flash, :info) =~ "spam protection"
    assert FeedBackService.list_feedback() == []
  end

  test "GET / renders active announcements from the database", %{conn: conn} do
    active_announcement =
      announcement_fixture(%{
        announcement: "District choir practice",
        announcement_type: "Choir",
        date_and_time: ~N[2026-05-12 17:30:00],
        description: "All choir members should attend.",
        status: "A",
        venue: "Main church hall"
      })

    inactive_announcement =
      announcement_fixture(%{
        announcement: "Hidden announcement",
        status: "D"
      })

    conn = get(conn, ~p"/")
    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert document
           |> LazyHTML.query("#landing-announcement-#{active_announcement.id}")
           |> Enum.any?()

    refute document
           |> LazyHTML.query("#landing-announcement-#{inactive_announcement.id}")
           |> Enum.any?()
  end

  test "GET / renders active theme from the database", %{conn: conn} do
    active_theme =
      theme_fixture(%{
        theme: "Christ is our future",
        bible_verse: "John 14:6",
        status: "A"
      })

    inactive_theme =
      theme_fixture(%{
        theme: "Hidden theme",
        bible_verse: "Hidden verse",
        status: "D"
      })

    conn = get(conn, ~p"/")
    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert document
           |> LazyHTML.query("#landing-theme-title")
           |> Enum.any?()

    assert document
           |> LazyHTML.query("#landing-theme-verse")
           |> Enum.any?()

    assert html =~ active_theme.theme
    assert html =~ active_theme.bible_verse
    refute html =~ inactive_theme.theme
    refute html =~ inactive_theme.bible_verse
  end

  test "GET / does not render inactive yearly theme on landing page", %{conn: conn} do
    inactive_theme =
      theme_fixture(%{
        theme: "Inactive yearly theme",
        bible_verse: "Inactive yearly verse",
        status: "D"
      })

    conn = get(conn, ~p"/")
    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    refute document
           |> LazyHTML.query("#landing-theme-title")
           |> Enum.any?()

    refute document
           |> LazyHTML.query("#landing-theme-verse")
           |> Enum.any?()

    refute html =~ inactive_theme.theme
    refute html =~ inactive_theme.bible_verse
  end

  test "GET /dashboard renders the logged-in user's name", %{conn: conn} do
    role = role_fixture(is_stuff: "true", status: "A", rights: %{"dashboard" => "true"})
    user = users_fixture(first_name: "Grace", second_name: "Mumba", role_id: role.id, status: "A")

    conn =
      conn
      |> init_test_session(user_id: user.id)
      |> get(~p"/dashboard")

    assert html_response(conn, 200) =~ "Welcome Back, Grace Mumba"
  end

  test "GET /dashboard renders instrument location charts", %{conn: conn} do
    role =
      role_fixture(
        is_stuff: "true",
        status: "A",
        rights: %{"view_dashboard_choir_analytics" => "true"}
      )

    user = users_fixture(role_id: role.id, status: "A")
    area = apostleareas_fixture(apostlearea_name: "Copperbelt Area", status: "A")

    district =
      apostle_district_fixture(
        apostlearea_id: area.id,
        apostledistrict_name: "Ndola District",
        status: "A"
      )

    subdistrict =
      apostle_sub_district_fixture(%{
        district_id: district.id,
        subdistrict_name: "Ndola Central",
        status: "A"
      })

    congregation =
      congregation_fixture(
        subdistrict_id: subdistrict.id,
        congrgation_name: "Central Congregation",
        status: "A"
      )

    orchestra_instrument_fixture(%{
      congregation_id: congregation.id,
      instrument_name: "Violin",
      asset_tag: "VLN-001",
      status: "A"
    })

    conn =
      conn
      |> init_test_session(user_id: user.id)
      |> get(~p"/dashboard")

    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert document |> LazyHTML.query("#dashboard-instrument-location-charts") |> Enum.any?()
    refute document |> LazyHTML.query("#dashboard-instruments-per-orchestra-area") |> Enum.any?()
    assert document |> LazyHTML.query("#dashboard-instruments-per-area") |> Enum.any?()
    assert document |> LazyHTML.query("#dashboard-instruments-per-district") |> Enum.any?()
    assert html =~ "Copperbelt Area"
    assert html =~ "Ndola District"
    assert html =~ "1"
    refute document |> LazyHTML.query("#dashboard-ministers-table") |> Enum.any?()
  end

  test "GET /dashboard returns users with no permissions to login", %{conn: conn} do
    role = role_fixture(is_stuff: "true", status: "A", rights: %{})
    user = users_fixture(role_id: role.id, status: "A")

    conn =
      conn
      |> init_test_session(user_id: user.id)
      |> get(~p"/dashboard")

    assert redirected_to(conn) == "/#login"
    refute get_session(conn, :user_id)

    assert Phoenix.Flash.get(conn.assigns.flash, :error) ==
             "You are not authorized to access the system."
  end

  test "GET /dashboard shows allowed table links and widgets", %{conn: conn} do
    role =
      role_fixture(
        is_stuff: "true",
        status: "A",
        rights: %{
          "view_region" => "true",
          "view_minister" => "true",
          "view_church_register" => "true",
          "view_congregation_register" => "true",
          "view_choir_leader" => "true",
          "view_dashboard_totals" => "true",
          "view_dashboard_choir_analytics" => "true",
          "view_dashboard_ministers_table" => "true"
        }
      )

    user = users_fixture(role_id: role.id, status: "A")

    conn =
      conn
      |> init_test_session(user_id: user.id)
      |> get(~p"/dashboard")

    document = conn |> html_response(200) |> LazyHTML.from_document()

    assert document |> LazyHTML.query("#dashboard-region-link") |> Enum.any?()
    assert document |> LazyHTML.query("#layout-ministers-menu") |> Enum.any?()
    assert document |> LazyHTML.query("#dashboard-church-members-total") |> Enum.any?()
    assert document |> LazyHTML.query("#dashboard-choir-members-total") |> Enum.any?()
    assert document |> LazyHTML.query("#dashboard-choir-leaders-total") |> Enum.any?()
    assert document |> LazyHTML.query("#dashboard-choir-analytics") |> Enum.any?()
    assert document |> LazyHTML.query("#membership-analysis-form") |> Enum.any?()
    assert document |> LazyHTML.query("#membership-analysis-level") |> Enum.any?()
    assert document |> LazyHTML.query("#dashboard-instrument-location-charts") |> Enum.any?()
  end

  test "GET /dashboard shows only the selected membership analysis level", %{conn: conn} do
    role =
      role_fixture(
        is_stuff: "true",
        status: "A",
        rights: %{
          "view_congregation_register" => "true",
          "view_dashboard_choir_analytics" => "true"
        }
      )

    user = users_fixture(role_id: role.id, status: "A")
    area = apostleareas_fixture(apostlearea_name: "Selected Area", status: "A")

    district =
      apostle_district_fixture(
        apostlearea_id: area.id,
        apostledistrict_name: "Selected District",
        status: "A"
      )

    subdistrict = apostle_sub_district_fixture(district_id: district.id, status: "A")

    congregation =
      congregation_fixture(
        subdistrict_id: subdistrict.id,
        congrgation_name: "Selected Congregation",
        status: "A"
      )

    congrgation_register_fixture(congregation_id: congregation.id, status: "A")

    conn =
      conn
      |> init_test_session(user_id: user.id)
      |> get(~p"/dashboard", %{"membership_analysis" => %{"level" => "district"}})

    html = html_response(conn, 200)
    document = LazyHTML.from_document(html)

    assert document
           |> LazyHTML.query("#membership-location-district-#{district.id}")
           |> Enum.any?()

    assert html =~ "Selected District"
    refute html =~ "Selected Area"
    refute html =~ "Selected Congregation"
  end

  test "GET /dashboard hides widgets when dashboard visibility rights are no", %{conn: conn} do
    role =
      role_fixture(
        is_stuff: "true",
        status: "A",
        rights: %{
          "view_minister" => "true",
          "view_church_register" => "true",
          "view_congregation_register" => "true",
          "view_choir_leader" => "true"
        }
      )

    user = users_fixture(role_id: role.id, status: "A")

    conn =
      conn
      |> init_test_session(user_id: user.id)
      |> get(~p"/dashboard")

    document = conn |> html_response(200) |> LazyHTML.from_document()

    assert document |> LazyHTML.query("#layout-ministers-menu") |> Enum.any?()
    refute document |> LazyHTML.query("#dashboard-totals") |> Enum.any?()
    refute document |> LazyHTML.query("#dashboard-choir-analytics") |> Enum.any?()
    refute document |> LazyHTML.query("#dashboard-ministers-table") |> Enum.any?()
    refute document |> LazyHTML.query("#dashboard-search-button") |> Enum.any?()
    refute document |> LazyHTML.query("#dashboard-notifications-button") |> Enum.any?()
  end

  test "GET /dashboard shows search and notifications when allowed", %{conn: conn} do
    role =
      role_fixture(
        is_stuff: "true",
        status: "A",
        rights: %{
          "view_dashboard_search" => "true",
          "view_dashboard_notifications" => "true"
        }
      )

    user = users_fixture(role_id: role.id, status: "A")

    conn =
      conn
      |> init_test_session(user_id: user.id)
      |> get(~p"/dashboard")

    document = conn |> html_response(200) |> LazyHTML.from_document()

    assert document |> LazyHTML.query("#dashboard-search-button") |> Enum.any?()
    assert document |> LazyHTML.query("#dashboard-notifications-button") |> Enum.any?()
  end

  test "GET /dashboard visibility permissions show widgets without management-page rights", %{
    conn: conn
  } do
    role =
      role_fixture(
        role_name: "Read Only",
        status: "A",
        rights: %{
          "dashboard" => "true",
          "view_dashboard_totals" => "true",
          "view_dashboard_choir_analytics" => "true",
          "view_dashboard_ministers_table" => "true"
        }
      )

    user = users_fixture(role_id: role.id, status: "A")

    conn =
      conn
      |> init_test_session(user_id: user.id)
      |> get(~p"/dashboard")

    document = conn |> html_response(200) |> LazyHTML.from_document()

    assert document |> LazyHTML.query("#dashboard-totals") |> Enum.any?()
    assert document |> LazyHTML.query("#dashboard-choir-analytics") |> Enum.any?()
    assert document |> LazyHTML.query("#dashboard-instrument-location-charts") |> Enum.any?()
    refute document |> LazyHTML.query("#layout-ministers-menu") |> Enum.any?()
  end

  test "GET /dashboard only shows reports menu when reports permission is enabled", %{conn: conn} do
    without_reports = role_fixture(status: "A", rights: %{"dashboard" => "true"})
    user = users_fixture(role_id: without_reports.id, status: "A")

    conn =
      conn
      |> init_test_session(user_id: user.id)
      |> get(~p"/dashboard")

    refute conn
           |> html_response(200)
           |> LazyHTML.from_document()
           |> LazyHTML.query("#dashboard-reports-menu")
           |> Enum.any?()

    with_reports =
      role_fixture(status: "A", rights: %{"dashboard" => "true", "reports" => "true"})

    user = users_fixture(role_id: with_reports.id, status: "A")

    conn =
      build_conn()
      |> init_test_session(user_id: user.id)
      |> get(~p"/dashboard")

    assert conn
           |> html_response(200)
           |> LazyHTML.from_document()
           |> LazyHTML.query("#dashboard-reports-menu")
           |> Enum.any?()
  end

  test "GET /dashboard keeps reports sidebar menu distinct from pdf music menu", %{conn: conn} do
    role =
      role_fixture(
        status: "A",
        rights: %{
          "dashboard" => "true",
          "reports" => "true",
          "view_pdf_music" => "true"
        }
      )

    user = users_fixture(role_id: role.id, status: "A")

    document =
      conn
      |> init_test_session(user_id: user.id)
      |> get(~p"/dashboard")
      |> html_response(200)
      |> LazyHTML.from_document()

    assert document
           |> LazyHTML.query("#dashboard-reports-menu[data-sidebar-menu='reports']")
           |> Enum.any?()

    assert document
           |> LazyHTML.query("#dashboard-reports-menu a[href='/choir_reports']")
           |> Enum.any?()

    assert document
           |> LazyHTML.query("#dashboard-pdf-music-menu[data-sidebar-menu='pdf_music']")
           |> Enum.any?()
  end

  defp qr_attendance_token_from_html(html) do
    case Regex.run(~r/name="qr_attendance_token" value="([^"]+)"/, html) do
      [_match, token] -> token
      nil -> nil
    end
  end

  defp orchestra_instrument_fixture(attrs) do
    sequence = System.unique_integer([:positive])

    {:ok, orchestra_instrument} =
      attrs
      |> Enum.into(%{
        asset_tag: "Instrument #{sequence}",
        instrument_name: "Violin",
        condition: "Good",
        congregation_id: 42,
        department: "Orchestra",
        ownership: "church",
        status: "A",
        created_by: 42
      })
      |> OrchestraInstrumentService.create_orchestra_instrument()

    orchestra_instrument
  end
end
