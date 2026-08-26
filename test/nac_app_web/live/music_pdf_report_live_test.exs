defmodule NacAppWeb.MusicPdfReportLiveTest do
  use NacAppWeb.ConnCase

  import NacApp.PdfMusicServiceFixtures
  import NacApp.RoleServiceFixtures
  import NacApp.UserFixtures
  import Phoenix.LiveViewTest

  alias NacApp.DownloadedPdfReportService
  alias NacApp.LogsService

  defp log_in(%{conn: conn}) do
    role = role_fixture(status: "A", rights: %{"reports" => "true"})
    user = users_fixture(role_id: role.id, status: "A")

    conn =
      conn
      |> Plug.Test.init_test_session(%{})
      |> Plug.Conn.put_session(:user_id, user.id)

    %{conn: conn, current_user: user}
  end

  defp create_pdf_music_report_data(_) do
    approved =
      pdf_music_fixture(
        province: "Copperbelt",
        hymn_title: "Hymn 102",
        pdf_music_copy: "/uploads/pdf_music/hymn-102.pdf",
        status: "approved"
      )

    pending =
      pdf_music_fixture(
        province: "Lusaka",
        hymn_title: "Hymn 205",
        pdf_music_copy: "/uploads/pdf_music/hymn-205.pdf",
        status: "pending"
      )

    referred =
      pdf_music_fixture(
        province: "Copperbelt",
        hymn_title: "Hymn 999",
        pdf_music_copy: "/uploads/pdf_music/hymn-999.pdf",
        status: "referred"
      )

    %{approved: approved, pending: pending, referred: referred}
  end

  describe "Index" do
    setup [:log_in, :create_pdf_music_report_data]

    test "renders music PDF report from pdf music management records", %{conn: conn} do
      {:ok, view, html} = live(conn, ~p"/music_pdf_reports")

      assert html =~ "Music PDF Report"
      assert has_element?(view, "#music-pdf-report-page")
      assert has_element?(view, "#music-pdf-report-filter-form")
      assert has_element?(view, "#music_pdf_report_q")
      assert has_element?(view, "#music_pdf_report_status")
      assert has_element?(view, "#music_pdf_report_province")
      assert has_element?(view, "#music-pdf-report-export")
      assert has_element?(view, "#music-pdf-report-print")
      assert has_element?(view, "#music-pdf-report-table")
      assert has_element?(view, "#music-pdf-report-total", "3")
      assert html =~ "Hymn 102"
      assert html =~ "Hymn 205"
      assert html =~ "Hymn 999"

      refute Enum.any?(LogsService.list_logs(), &(&1.activity == "page_view"))
    end

    test "filters music PDF report by status and province", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/music_pdf_reports")

      html =
        view
        |> form("#music-pdf-report-filter-form",
          music_pdf_report: %{
            q: "",
            status: "approved",
            province: "Copperbelt",
            from_date: "",
            to_date: ""
          }
        )
        |> render_change()

      assert html =~ "Hymn 102"
      refute html =~ "Hymn 205"
      refute html =~ "Hymn 999"
      assert has_element?(view, "#music-pdf-report-total", "1")
    end

    test "records downloaded PDF report when print is clicked", %{
      conn: conn,
      current_user: current_user
    } do
      {:ok, view, _html} = live(conn, ~p"/music_pdf_reports")

      view
      |> element("#music-pdf-report-print")
      |> render_click()

      [downloaded_report] = DownloadedPdfReportService.list_downloaded_pdf_reports()

      assert downloaded_report.downloaded_by_id == current_user.id
      assert downloaded_report.downloaded_by_name == "some first_name some second_name"
      assert downloaded_report.pdf_report == "Music PDF Report"
      assert downloaded_report.report_path == "/music_pdf_reports"
    end
  end
end
