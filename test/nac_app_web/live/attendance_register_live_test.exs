defmodule NacAppWeb.AttendanceRegisterLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.CongrgationRegisterServiceFixtures
  import NacApp.ProgramEventServiceFixtures
  import NacApp.RoleServiceFixtures
  import NacApp.UserFixtures

  alias NacApp.AttendanceRegisterService
  alias NacApp.OrchestraMemberService
  alias NacApp.SiteSettings

  test "lists one member's attendance summaries separately per program event", %{conn: conn} do
    role =
      role_fixture(
        is_stuff: "true",
        status: "A",
        rights: %{"view_attendance_register" => "true"}
      )

    user = users_fixture(role_id: role.id, status: "A")
    member = congrgation_register_fixture(member_number: "123456", status: "A")
    concert = program_event_fixture(program_name: "Choir Concert", status: "A")
    conference = program_event_fixture(program_name: "Youth Conference", status: "A")

    create_attendance!(member.id, concert.id, "2026-06-13", "present")
    create_attendance!(member.id, concert.id, "2026-06-14", "missed")
    create_attendance!(member.id, conference.id, "2026-06-15", "present")

    conn =
      init_test_session(conn,
        user_id: user.id,
        last_seen_at: System.system_time(:second)
      )

    {:ok, view, _html} = live(conn, ~p"/attendance_register")

    assert has_element?(
             view,
             "#attendance-registers tr[data-member-id='#{member.id}'][data-program-event-id='#{concert.id}']"
           )

    assert has_element?(
             view,
             "#attendance-registers tr[data-member-id='#{member.id}'][data-program-event-id='#{conference.id}']"
           )

    assert has_element?(view, "#attendance-total-#{member.id}-#{concert.id}", "2")
    assert has_element?(view, "#attendance-present-#{member.id}-#{concert.id}", "1")
    assert has_element?(view, "#attendance-missed-#{member.id}-#{concert.id}", "1")
    assert has_element?(view, "#attendance-total-#{member.id}-#{conference.id}", "1")
    assert has_element?(view, "#attendance-present-#{member.id}-#{conference.id}", "1")
    assert has_element?(view, "#attendance-missed-#{member.id}-#{conference.id}", "0")
  end

  test "admin can toggle the landing attendance QR code", %{conn: conn} do
    program_event = program_event_fixture(status: "A")

    role =
      role_fixture(
        is_stuff: "true",
        status: "A",
        rights: %{"view_attendance_register" => "true"}
      )

    user = users_fixture(role_id: role.id, status: "A")

    conn =
      init_test_session(conn,
        user_id: user.id,
        last_seen_at: System.system_time(:second)
      )

    {:ok, view, _html} = live(conn, ~p"/attendance_register")

    assert has_element?(view, "#landing-attendance-qr-config-form")
    assert has_element?(view, "#landing-attendance-qr-code-toggle")
    refute has_element?(view, "#admin-landing-attendance-qr-code")
    refute SiteSettings.landing_attendance_qr_code_enabled?()
    refute SiteSettings.landing_attendance_button_enabled?()

    {:ok, _settings} =
      SiteSettings.set_landing_attendance_qr_config(
        %{"program_event_id" => program_event.id, "practice_date" => "2026-05-14"},
        user.id
      )

    view
    |> element("#landing-attendance-qr-code-toggle")
    |> render_click()

    assert SiteSettings.landing_attendance_qr_code_enabled?()
    refute SiteSettings.landing_attendance_button_enabled?()
    assert has_element?(view, "#admin-landing-attendance-qr-code-button", "Print QR Code")
    refute has_element?(view, "#admin-landing-attendance-qr-modal")

    view
    |> element("#admin-landing-attendance-qr-code-button")
    |> render_click()

    assert has_element?(view, "#admin-landing-attendance-qr-modal")
    assert has_element?(view, "#admin-landing-attendance-qr-code")
    assert has_element?(view, "#admin-landing-attendance-qr-code-image")

    assert has_element?(
             view,
             "#admin-landing-attendance-qr-code-print[data-print-target='admin-landing-attendance-qr-code']"
           )

    view
    |> element("#admin-landing-attendance-qr-modal-close")
    |> render_click()

    refute has_element?(view, "#admin-landing-attendance-qr-modal")

    view
    |> element("#landing-attendance-toggle")
    |> render_click()

    assert SiteSettings.landing_attendance_qr_code_enabled?()
    assert SiteSettings.landing_attendance_button_enabled?()
  end

  test "captures practice attendance for choir and orchestra members", %{conn: conn} do
    role =
      role_fixture(
        is_stuff: "true",
        status: "A",
        rights: %{
          "view_attendance_register" => "true",
          "create_attendance_register" => "true"
        }
      )

    user = users_fixture(role_id: role.id, status: "A")
    choir_member = congrgation_register_fixture(member_number: "123456", status: "A")
    orchestra_member = orchestra_member_fixture(man_number: "987654", status: "A")
    program_event = program_event_fixture(status: "A")

    conn =
      init_test_session(conn,
        user_id: user.id,
        last_seen_at: System.system_time(:second)
      )

    {:ok, view, _html} = live(conn, ~p"/attendance_register/new")

    view
    |> form("#attendance-register-form",
      attendance_register: %{
        "program_event_id" => program_event.id,
        "register_scope" => "all",
        "practice_date" => "2026-05-13",
        "attendance_status" => "present",
        "notes" => "Practice register"
      }
    )
    |> render_submit()

    attendance = AttendanceRegisterService.list_attendance_registers()

    assert Enum.any?(attendance, &(&1.congrgation_register_id == choir_member.id))
    assert Enum.any?(attendance, &(&1.congrgation_register_id == -orchestra_member.id))
  end

  defp create_attendance!(member_id, program_event_id, practice_date, attendance_status) do
    attrs = %{
      "congrgation_register_id" => member_id,
      "program_event_id" => program_event_id,
      "practice_date" => practice_date,
      "attendance_status" => attendance_status,
      "created_by" => 42,
      "updated_by" => 42,
      "status" => "A"
    }

    attrs =
      if attendance_status == "missed",
        do: Map.put(attrs, "missed_reason", "Unavailable"),
        else: attrs

    {:ok, attendance} = AttendanceRegisterService.upsert_attendance_register(attrs)
    attendance
  end

  defp orchestra_member_fixture(attrs) do
    sequence = System.unique_integer([:positive])

    {:ok, orchestra_member} =
      attrs
      |> Enum.into(%{
        member_name: "Orchestra Member #{sequence}",
        phone_number: "260970000000",
        district_id: 42,
        congregation_id: 42,
        area_id: 42,
        instrument_name: "Violin",
        instrument_category: "Strings",
        assigned_to: "Violin",
        ownership: "church",
        status: "A",
        created_by: 42,
        updated_by: 42
      })
      |> OrchestraMemberService.create_orchestra_member()

    orchestra_member
  end
end
