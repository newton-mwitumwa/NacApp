defmodule NacAppWeb.DownloadedPdfReportLiveTest do
  use NacAppWeb.ConnCase

  import NacApp.RoleServiceFixtures
  import NacApp.UserFixtures
  import Phoenix.LiveViewTest

  alias NacApp.DownloadedPdfReportService

  defp log_in(%{conn: conn}) do
    role = role_fixture(status: "A", rights: %{"reports" => "true"})
    user = users_fixture(first_name: "Mary", second_name: "Banda", role_id: role.id, status: "A")

    conn =
      conn
      |> Plug.Test.init_test_session(%{})
      |> Plug.Conn.put_session(:user_id, user.id)

    %{conn: conn, current_user: user}
  end

  describe "Index" do
    setup [:log_in]

    test "renders downloaded PDF report rows", %{conn: conn, current_user: user} do
      {:ok, _report} =
        DownloadedPdfReportService.create_downloaded_pdf_report(%{
          downloaded_by_id: user.id,
          downloaded_by_name: "Mary Banda",
          pdf_report: "Music PDF Report",
          report_path: "/music_pdf_reports",
          date_downloaded: ~U[2026-07-09 08:30:00Z]
        })

      {:ok, view, html} = live(conn, ~p"/downloaded_pdf_reports")

      assert html =~ "Downloaded PDF Reports"
      assert has_element?(view, "#downloaded-pdf-report-page")
      assert has_element?(view, "#downloaded-pdf-report-table")
      assert html =~ "Mary Banda"
      assert html =~ "Music PDF Report"
      assert html =~ "09 Jul 2026 08:30"
      refute has_element?(view, "#downloaded-pdf-report-table a[href='/music_pdf_reports']")
    end
  end
end
