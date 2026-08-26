defmodule NacAppWeb.MinisterLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.MinisterServiceFixtures
  import NacApp.UserFixtures

  @create_attrs %{
    status: "some status",
    ministry_name: "some ministry_name",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    status: "some updated status",
    ministry_name: "some updated ministry_name",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{status: nil, ministry_name: nil, created_by: nil, updated_by: nil}
  defp create_minister(_) do
    minister = minister_fixture()

    %{minister: minister}
  end

  defp log_in(%{conn: conn}) do
    user = users_fixture()

    conn =
      conn
      |> Plug.Test.init_test_session(%{})
      |> Plug.Conn.put_session(:user_id, user.id)

    %{conn: conn, current_user: user}
  end

  describe "Index" do
    setup [:log_in, :create_minister]

    test "lists all ministers", %{conn: conn, minister: minister} do
      {:ok, _index_live, html} = live(conn, ~p"/ministers")

      assert html =~ "Ministerial Maintenance"
      assert html =~ minister.ministry_name
    end

    test "saves new minister", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/ministers")

      index_live
      |> element("a", "New Minister")
      |> render_click()

      assert_patch(index_live, ~p"/ministers/new")
      assert render(index_live) =~ "Create Ministerial Position"

      assert index_live
             |> form("#minister-form", minister: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      index_live
      |> form("#minister-form", minister: @create_attrs)
      |> render_submit()

      assert_patch(index_live, ~p"/ministers")

      html = render(index_live)
      assert html =~ "Ministerial position created successfully"
      assert html =~ "some ministry_name"
    end

    test "updates minister in listing", %{conn: conn, minister: minister} do
      {:ok, index_live, _html} = live(conn, ~p"/ministers")

      index_live
      |> element("#ministers-#{minister.id} a", "Edit")
      |> render_click()

      assert_patch(index_live, ~p"/ministers/#{minister}/edit")
      assert render(index_live) =~ "Edit Ministerial Position"

      assert index_live
             |> form("#minister-form", minister: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      index_live
      |> form("#minister-form", minister: @update_attrs)
      |> render_submit()

      assert_patch(index_live, ~p"/ministers")

      html = render(index_live)
      assert html =~ "Ministerial position updated successfully"
      assert html =~ "some updated ministry_name"
    end

    test "views minister in listing", %{conn: conn, minister: minister} do
      {:ok, index_live, _html} = live(conn, ~p"/ministers")

      index_live
      |> element("#ministers-#{minister.id} a", "View")
      |> render_click()

      assert_patch(index_live, ~p"/ministers/#{minister}/view")
      assert render(index_live) =~ "View Ministerial Position"
      assert render(index_live) =~ minister.ministry_name
    end

    test "activates and deactivates minister in listing", %{conn: conn, minister: minister} do
      {:ok, index_live, _html} = live(conn, ~p"/ministers")

      assert index_live
             |> element("#ministers-#{minister.id} a", "Activate")
             |> render_click()

      html = render(index_live)
      assert html =~ "Ministerial position activated successfully"
      assert html =~ "Deactivate"

      assert index_live
             |> element("#ministers-#{minister.id} a", "Deactivate")
             |> render_click()

      html = render(index_live)
      assert html =~ "Ministerial position deactivated successfully"
      assert html =~ "Activate"
    end

    test "deletes minister in listing", %{conn: conn, minister: minister} do
      {:ok, index_live, _html} = live(conn, ~p"/ministers")

      assert index_live |> element("#ministers-#{minister.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#ministers-#{minister.id}")
    end
  end

  describe "Show" do
    setup [:log_in, :create_minister]

    test "displays minister", %{conn: conn, minister: minister} do
      {:ok, _show_live, html} = live(conn, ~p"/ministers/#{minister}")

      assert html =~ "Show Minister"
      assert html =~ minister.ministry_name
    end

    test "updates minister and returns to show", %{conn: conn, minister: minister} do
      {:ok, show_live, _html} = live(conn, ~p"/ministers/#{minister}")

      assert {:error, {:live_redirect, %{to: path}}} =
               show_live
               |> element("a", "Edit")
               |> render_click()

      assert path == ~p"/ministers/#{minister}/edit?return_to=show"

      {:ok, index_live, _html} = live(conn, path)

      assert render(index_live) =~ "Edit Ministerial Position"

      assert index_live
             |> form("#minister-form", minister: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      index_live
      |> form("#minister-form", minister: @update_attrs)
      |> render_submit()

      assert_patch(index_live, ~p"/ministers")

      html = render(index_live)
      assert html =~ "Ministerial position updated successfully"
      assert html =~ "some updated ministry_name"
    end
  end
end
