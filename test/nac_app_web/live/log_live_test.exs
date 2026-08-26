defmodule NacAppWeb.LogLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.LogsServiceFixtures

  @create_attrs %{
    os_type: "some os_type",
    description: "some description",
    user_id: "some user_id",
    activity: "some activity",
    ip_address: "some ip_address"
  }
  @update_attrs %{
    os_type: "some updated os_type",
    description: "some updated description",
    user_id: "some updated user_id",
    activity: "some updated activity",
    ip_address: "some updated ip_address"
  }
  @invalid_attrs %{os_type: nil, description: nil, user_id: nil, activity: nil, ip_address: nil}
  defp create_log(_) do
    log = log_fixture()

    %{log: log}
  end

  describe "Index" do
    setup [:create_log]

    test "lists all logs", %{conn: conn, log: log} do
      {:ok, _index_live, html} = live(conn, ~p"/logs")

      assert html =~ "Listing Logs"
      assert html =~ log.activity
    end

    test "saves new log", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/logs")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Log")
               |> render_click()
               |> follow_redirect(conn, ~p"/logs/new")

      assert render(form_live) =~ "New Log"

      assert form_live
             |> form("#log-form", log: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#log-form", log: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/logs")

      html = render(index_live)
      assert html =~ "Log created successfully"
      assert html =~ "some activity"
    end

    test "updates log in listing", %{conn: conn, log: log} do
      {:ok, index_live, _html} = live(conn, ~p"/logs")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#logs-#{log.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/logs/#{log}/edit")

      assert render(form_live) =~ "Edit Log"

      assert form_live
             |> form("#log-form", log: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#log-form", log: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/logs")

      html = render(index_live)
      assert html =~ "Log updated successfully"
      assert html =~ "some updated activity"
    end

    test "deletes log in listing", %{conn: conn, log: log} do
      {:ok, index_live, _html} = live(conn, ~p"/logs")

      assert index_live |> element("#logs-#{log.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#logs-#{log.id}")
    end
  end

  describe "Show" do
    setup [:create_log]

    test "displays log", %{conn: conn, log: log} do
      {:ok, _show_live, html} = live(conn, ~p"/logs/#{log}")

      assert html =~ "Show Log"
      assert html =~ log.activity
    end

    test "updates log and returns to show", %{conn: conn, log: log} do
      {:ok, show_live, _html} = live(conn, ~p"/logs/#{log}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/logs/#{log}/edit?return_to=show")

      assert render(form_live) =~ "Edit Log"

      assert form_live
             |> form("#log-form", log: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#log-form", log: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/logs/#{log}")

      html = render(show_live)
      assert html =~ "Log updated successfully"
      assert html =~ "some updated activity"
    end
  end
end
