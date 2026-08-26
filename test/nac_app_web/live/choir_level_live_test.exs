defmodule NacAppWeb.ChoirLevelLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.ChoirLevelRegisterServiceFixtures

  @create_attrs %{
    status: "some status",
    level_name: "some level_name",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    status: "some updated status",
    level_name: "some updated level_name",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{status: nil, level_name: nil, created_by: nil, updated_by: nil}
  defp create_choir_level(_) do
    choir_level = choir_level_fixture()

    %{choir_level: choir_level}
  end

  describe "Index" do
    setup [:create_choir_level]

    test "lists all choirlevels", %{conn: conn, choir_level: choir_level} do
      {:ok, _index_live, html} = live(conn, ~p"/choirlevels")

      assert html =~ "Listing Choirlevels"
      assert html =~ choir_level.level_name
    end

    test "saves new choir_level", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/choirlevels")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Choir level")
               |> render_click()
               |> follow_redirect(conn, ~p"/choirlevels/new")

      assert render(form_live) =~ "New Choir level"

      assert form_live
             |> form("#choir_level-form", choir_level: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#choir_level-form", choir_level: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/choirlevels")

      html = render(index_live)
      assert html =~ "Choir level created successfully"
      assert html =~ "some level_name"
    end

    test "updates choir_level in listing", %{conn: conn, choir_level: choir_level} do
      {:ok, index_live, _html} = live(conn, ~p"/choirlevels")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#choirlevels-#{choir_level.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/choirlevels/#{choir_level}/edit")

      assert render(form_live) =~ "Edit Choir level"

      assert form_live
             |> form("#choir_level-form", choir_level: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#choir_level-form", choir_level: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/choirlevels")

      html = render(index_live)
      assert html =~ "Choir level updated successfully"
      assert html =~ "some updated level_name"
    end

    test "deletes choir_level in listing", %{conn: conn, choir_level: choir_level} do
      {:ok, index_live, _html} = live(conn, ~p"/choirlevels")

      assert index_live |> element("#choirlevels-#{choir_level.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#choirlevels-#{choir_level.id}")
    end
  end

  describe "Show" do
    setup [:create_choir_level]

    test "displays choir_level", %{conn: conn, choir_level: choir_level} do
      {:ok, _show_live, html} = live(conn, ~p"/choirlevels/#{choir_level}")

      assert html =~ "Show Choir level"
      assert html =~ choir_level.level_name
    end

    test "updates choir_level and returns to show", %{conn: conn, choir_level: choir_level} do
      {:ok, show_live, _html} = live(conn, ~p"/choirlevels/#{choir_level}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/choirlevels/#{choir_level}/edit?return_to=show")

      assert render(form_live) =~ "Edit Choir level"

      assert form_live
             |> form("#choir_level-form", choir_level: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#choir_level-form", choir_level: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/choirlevels/#{choir_level}")

      html = render(show_live)
      assert html =~ "Choir level updated successfully"
      assert html =~ "some updated level_name"
    end
  end
end
