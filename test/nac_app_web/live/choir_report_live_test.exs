defmodule NacAppWeb.ChoirReportLiveTest do
  use NacAppWeb.ConnCase

  import NacApp.CongrgationRegisterServiceFixtures
  import NacApp.ChoirLeaderServiceFixtures
  import NacApp.CongregationServiceFixtures
  import NacApp.ProgramEventServiceFixtures
  import NacApp.RoleServiceFixtures
  import NacApp.UserFixtures
  import Phoenix.LiveViewTest

  alias NacApp.AttendanceRegisterService
  alias NacApp.DownloadedPdfReportService
  alias NacApp.RehearsalPlanService

  defp log_in(%{conn: conn}) do
    role = role_fixture(status: "A", rights: %{"reports" => "true"})
    user = users_fixture(role_id: role.id, status: "A")

    conn =
      conn
      |> Plug.Test.init_test_session(%{})
      |> Plug.Conn.put_session(:user_id, user.id)

    %{conn: conn, current_user: user}
  end

  defp create_report_data(_) do
    program_event =
      program_event_fixture(
        program_code: "CHOIR-2026",
        program_name: "District Choir Practice",
        status: "A"
      )

    {:ok, _plan} =
      RehearsalPlanService.create_rehearsal_plan(%{
        program_event_id: program_event.id,
        date: ~D[2026-06-20],
        rehearsal_plan: "Hymn 102\nHymn 205"
      })

    {:ok, _other_plan} =
      RehearsalPlanService.create_rehearsal_plan(%{
        program_event_id: program_event.id,
        date: ~D[2026-06-21],
        rehearsal_plan: "Hymn 999"
      })

    soprano =
      congrgation_register_fixture(
        first_name: "Mary",
        last_name: "Sakala",
        choir_category: "Main Choir",
        choir_group: "Soprano",
        status: "A"
      )

    alto =
      congrgation_register_fixture(
        first_name: "Ruth",
        last_name: "Banda",
        choir_category: "Youth Choir",
        choir_group: "Alto",
        status: "A"
      )

    tenor =
      congrgation_register_fixture(
        first_name: "John",
        last_name: "Phiri",
        choir_category: "Main Choir",
        choir_group: "Tenor",
        status: "A"
      )

    create_attendance(soprano, program_event, "present", notes: "Worked on blend")
    create_attendance(alto, program_event, "present")
    create_attendance(tenor, program_event, "missed", missed_reason: "Work commitment")

    create_attendance(soprano, program_event, "present",
      practice_date: "2026-06-21",
      notes: "Other date note"
    )

    conductor =
      choir_leader_fixture(
        first_name: "Grace",
        last_name: "Mumba",
        position: "Conductor",
        status: "A"
      )

    assistant =
      choir_leader_fixture(
        first_name: "Peter",
        last_name: "Zulu",
        position: "Assistant",
        status: "A"
      )

    venue =
      congregation_fixture(
        congrgation_name: "Main church hall",
        status: "A"
      )

    %{program_event: program_event, conductor: conductor, assistant: assistant, venue: venue}
  end

  describe "Index" do
    setup [:log_in, :create_report_data]

    test "renders the choir rehearsal report template", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/choir_reports")

      assert has_element?(view, "#choir-report-page")
      assert has_element?(view, "#choir-report-filter-form")
      assert has_element?(view, "#report_filter_practice_date")
      assert has_element?(view, "#report_filter_rehearsal_time_duration")
      assert has_element?(view, "#report_filter_venue")
      assert has_element?(view, "#report_filter_apology_view")
      assert has_element?(view, "#report-filter-conducted-by-dropdown")
      assert has_element?(view, "#report-filter-conducted-by-options")
      assert has_element?(view, "#report_filter_conducted_by_other")
      assert has_element?(view, "#report-filter-assisted-by-dropdown")
      assert has_element?(view, "#report-filter-assisted-by-options")
      assert has_element?(view, "#report_filter_assisted_by_other")
      assert has_element?(view, "#report-filter-music-leaders-present-dropdown")
      assert has_element?(view, "#report-filter-music-leaders-present-options")
      assert has_element?(view, "#report_filter_music_leader_present_other")
      assert has_element?(view, "#report_filter_comments")
      assert has_element?(view, "#report_filter_announcements")
      assert has_element?(view, "#choir-report-empty-state")
      assert has_element?(view, "#choir-rehearsal-report")
    end

    test "renders reports sidebar separately from pdf music management", %{conn: conn} do
      {:ok, _view, html} = live(conn, ~p"/choir_reports")
      document = LazyHTML.from_fragment(html)

      assert document
             |> LazyHTML.query("#dashboard-reports-menu[data-sidebar-menu='reports']")
             |> Enum.any?()

      assert document
             |> LazyHTML.query("#dashboard-reports-menu a[href='/choir_reports']")
             |> Enum.any?()

      refute document
             |> LazyHTML.query("#dashboard-reports-menu a[href='/pdf_music_management']")
             |> Enum.any?()
    end

    test "prints report details from the selected program event and attendance", %{
      conn: conn,
      program_event: program_event,
      conductor: conductor,
      assistant: assistant,
      venue: venue
    } do
      {:ok, view, _html} = live(conn, ~p"/choir_reports")

      html =
        view
        |> form("#choir-report-filter-form",
          report_filter: %{
            program_event_id: Integer.to_string(program_event.id),
            practice_date: "2026-06-20",
            apology_view: "details",
            conducted_by_ids: [Integer.to_string(conductor.id)],
            conducted_by_other: "Guest Conductor",
            assisted_by_ids: [Integer.to_string(assistant.id)],
            assisted_by_other: "Local Assistant",
            music_leader_present_ids: [Integer.to_string(conductor.id)],
            music_leader_present_other: "Visiting Leader",
            rehearsal_time_duration: "18:00 - 20:00",
            venue: Integer.to_string(venue.id),
            comments: "Improve dynamics next week",
            announcements: "Full choir rehearsal on Saturday"
          }
        )
        |> render_change()

      assert html =~ "District Choir Practice"
      assert html =~ "CHOIR-2026"
      assert html =~ "20 Jun 2026"
      assert html =~ "18:00 - 20:00"
      assert html =~ "Main church hall"
      assert html =~ "Hymn 102"
      assert html =~ "Hymn 205"
      refute html =~ "Hymn 999"
      assert html =~ "Grace Mumba, Guest Conductor"
      assert html =~ "Peter Zulu, Local Assistant"
      assert html =~ "Grace Mumba (Conductor)"
      assert html =~ "Visiting Leader"
      assert html =~ "Improve dynamics next week"
      assert html =~ "Full choir rehearsal on Saturday"
      assert html =~ "2 present"
      refute html =~ "Mary Sakala: Worked on blend"
      assert html =~ "John Phiri: Work commitment"
      refute html =~ "Other date note"
      assert has_element?(view, "#choir-report-attendance")
      assert has_element?(view, "#choir-report-voice-parts-table")
      assert has_element?(view, "#choir-report-soprano-count", "1")
      assert has_element?(view, "#choir-report-alto-count", "1")
      assert has_element?(view, "#choir-report-tenor-count", "0")
      assert has_element?(view, "#choir-report-bass-count", "0")
      assert has_element?(view, "#choir-report-choir-groups-table")
      assert has_element?(view, "#choir-report-group-main-choir", "Main Choir")
      assert has_element?(view, "#choir-report-group-main-choir", "1")
      assert has_element?(view, "#choir-report-group-youth-choir", "Youth Choir")
      assert has_element?(view, "#choir-report-group-youth-choir", "1")
      assert has_element?(view, "#choir-report-overall-total", "2")

      total_html =
        view
        |> form("#choir-report-filter-form",
          report_filter: %{
            program_event_id: Integer.to_string(program_event.id),
            practice_date: "2026-06-20",
            apology_view: "total"
          }
        )
        |> render_change()

      assert total_html =~ "Total apologies: 1"
      refute total_html =~ "John Phiri: Work commitment"

      blank_comments_html =
        view
        |> form("#choir-report-filter-form",
          report_filter: %{
            program_event_id: Integer.to_string(program_event.id),
            practice_date: "2026-06-20",
            apology_view: "details",
            comments: ""
          }
        )
        |> render_change()

      assert blank_comments_html =~ "Not captured"
      refute blank_comments_html =~ "Mary Sakala: Worked on blend"
    end

    test "records downloaded PDF report when print is clicked", %{
      conn: conn,
      current_user: current_user
    } do
      {:ok, view, _html} = live(conn, ~p"/choir_reports")

      view
      |> element("#choir-report-print")
      |> render_click()

      [downloaded_report] = DownloadedPdfReportService.list_downloaded_pdf_reports()

      assert downloaded_report.downloaded_by_id == current_user.id
      assert downloaded_report.downloaded_by_name == "some first_name some second_name"
      assert downloaded_report.pdf_report == "Choir Rehearsal Report"
      assert downloaded_report.report_path == "/choir_reports"
    end
  end

  defp create_attendance(member, program_event, status, opts \\ []) do
    attrs = %{
      "congrgation_register_id" => member.id,
      "program_event_id" => program_event.id,
      "practice_date" => "2026-06-20",
      "attendance_status" => status,
      "created_by" => 42,
      "updated_by" => 42,
      "status" => "A"
    }

    attrs =
      opts
      |> Enum.into(%{})
      |> Enum.reduce(attrs, fn {key, value}, attrs -> Map.put(attrs, to_string(key), value) end)

    {:ok, attendance} = AttendanceRegisterService.create_attendance_register(attrs)
    attendance
  end
end
