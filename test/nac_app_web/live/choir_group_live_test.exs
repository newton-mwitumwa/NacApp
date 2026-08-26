defmodule NacAppWeb.ChoirGroupLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.ChoirGroupServiceFixtures

  @create_attrs %{
    status: "some status",
    group_name: "some group_name",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    status: "some updated status",
    group_name: "some updated group_name",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{status: nil, group_name: nil, created_by: nil, updated_by: nil}
  defp create_choir_group(_) do
    choir_group = choir_group_fixture()

    %{choir_group: choir_group}
  end

  describe "Index" do
    setup [:create_choir_group]

    test "lists all choirgroups", %{conn: conn, choir_group: choir_group} do
      {:ok, _index_live, html} = live(conn, ~p"/choirgroups")

      assert html =~ "Listing Choirgroups"
      assert html =~ choir_group.group_name
    end

    test "saves new choir_group", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/choirgroups")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Choir group")
               |> render_click()
               |> follow_redirect(conn, ~p"/choirgroups/new")

      assert render(form_live) =~ "New Choir group"

      assert form_live
             |> form("#choir_group-form", choir_group: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#choir_group-form", choir_group: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/choirgroups")

      html = render(index_live)
      assert html =~ "Choir group created successfully"
      assert html =~ "some group_name"
    end

    test "updates choir_group in listing", %{conn: conn, choir_group: choir_group} do
      {:ok, index_live, _html} = live(conn, ~p"/choirgroups")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#choirgroups-#{choir_group.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/choirgroups/#{choir_group}/edit")

      assert render(form_live) =~ "Edit Choir group"

      assert form_live
             |> form("#choir_group-form", choir_group: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#choir_group-form", choir_group: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/choirgroups")

      html = render(index_live)
      assert html =~ "Choir group updated successfully"
      assert html =~ "some updated group_name"
    end

    test "deletes choir_group in listing", %{conn: conn, choir_group: choir_group} do
      {:ok, index_live, _html} = live(conn, ~p"/choirgroups")

      assert index_live |> element("#choirgroups-#{choir_group.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#choirgroups-#{choir_group.id}")
    end
  end

  describe "Show" do
    setup [:create_choir_group]

    test "displays choir_group", %{conn: conn, choir_group: choir_group} do
      {:ok, _show_live, html} = live(conn, ~p"/choirgroups/#{choir_group}")

      assert html =~ "Show Choir group"
      assert html =~ choir_group.group_name
    end

    test "updates choir_group and returns to show", %{conn: conn, choir_group: choir_group} do
      {:ok, show_live, _html} = live(conn, ~p"/choirgroups/#{choir_group}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/choirgroups/#{choir_group}/edit?return_to=show")

      assert render(form_live) =~ "Edit Choir group"

      assert form_live
             |> form("#choir_group-form", choir_group: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#choir_group-form", choir_group: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/choirgroups/#{choir_group}")

      html = render(show_live)
      assert html =~ "Choir group updated successfully"
      assert html =~ "some updated group_name"
    end
  end
end
