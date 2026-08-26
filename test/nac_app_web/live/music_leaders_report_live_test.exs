defmodule NacAppWeb.MusicLeadersReportLiveTest do
  use NacAppWeb.ConnCase

  import NacApp.ChoirLeaderServiceFixtures
  import NacApp.RoleServiceFixtures
  import NacApp.UserFixtures
  import Phoenix.LiveViewTest

  defp log_in(%{conn: conn}) do
    role =
      role_fixture(status: "A", rights: %{"reports" => "true", "view_choir_leader" => "true"})

    user = users_fixture(role_id: role.id, status: "A")

    conn =
      conn
      |> Plug.Test.init_test_session(%{})
      |> Plug.Conn.put_session(:user_id, user.id)

    %{conn: conn, current_user: user}
  end

  defp create_music_leaders_report_data(%{current_user: user}) do
    active =
      choir_leader_fixture(
        first_name: "Grace",
        last_name: "Mumba",
        position: "District Music Leader",
        status: "A",
        created_by: user.id,
        updated_by: user.id
      )

    inactive =
      choir_leader_fixture(
        first_name: "Peter",
        last_name: "Zulu",
        position: "Assistant Music Leader",
        status: "D",
        created_by: user.id,
        updated_by: user.id
      )

    deleted =
      choir_leader_fixture(
        first_name: "Deleted",
        last_name: "Leader",
        position: "Deleted Music Leader",
        status: "DEL",
        created_by: user.id,
        updated_by: user.id
      )

    %{active: active, inactive: inactive, deleted: deleted}
  end

  describe "Index" do
    setup [:log_in, :create_music_leaders_report_data]

    test "renders music leaders report from choir leader management records", %{conn: conn} do
      {:ok, view, html} = live(conn, ~p"/music_leaders_reports")

      assert html =~ "Music Leaders Reports"
      assert has_element?(view, "#music-leaders-report-page")
      assert has_element?(view, "#music-leaders-report-filter-form")
      assert has_element?(view, "#music_leaders_report_q")
      assert has_element?(view, "#music_leaders_report_status")
      assert has_element?(view, "#music-leaders-report-export")
      assert has_element?(view, "#music-leaders-report-print")
      assert has_element?(view, "#music-leaders-report-table")
      assert has_element?(view, "#music-leaders-report-total", "2")
      assert html =~ "Grace Mumba"
      assert html =~ "District Music Leader"
      assert html =~ "Peter Zulu"
      assert html =~ "Assistant Music Leader"
      refute html =~ "Deleted Music Leader"
    end

    test "filters music leaders report by status and search", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/music_leaders_reports")

      html =
        view
        |> form("#music-leaders-report-filter-form",
          music_leaders_report: %{
            q: "grace",
            status: "active",
            from_date: "",
            to_date: ""
          }
        )
        |> render_change()

      assert html =~ "Grace Mumba"
      refute html =~ "Peter Zulu"
      assert has_element?(view, "#music-leaders-report-total", "1")
    end
  end
end
