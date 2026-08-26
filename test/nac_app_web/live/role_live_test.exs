defmodule NacAppWeb.RoleLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.RoleServiceFixtures

  @create_attrs %{
    status: "some status",
    rights: %{},
    role: "some role",
    is_stuff: "some is_stuff",
    role_name: "some role_name",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    status: "some updated status",
    rights: %{},
    role: "some updated role",
    is_stuff: "some updated is_stuff",
    role_name: "some updated role_name",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{
    status: nil,
    rights: nil,
    role: nil,
    is_stuff: nil,
    role_name: nil,
    created_by: nil,
    updated_by: nil
  }
  defp create_role(_) do
    role = role_fixture()

    %{role: role}
  end

  describe "Index" do
    setup [:create_role]

    test "lists all roles", %{conn: conn, role: role} do
      {:ok, _index_live, html} = live(conn, ~p"/roles")

      assert html =~ "Listing Roles"
      assert html =~ role.is_stuff
    end

    test "saves new role", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/roles")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Role")
               |> render_click()
               |> follow_redirect(conn, ~p"/roles/new")

      assert render(form_live) =~ "New Role"

      assert form_live
             |> form("#role-form", role: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#role-form", role: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/roles")

      html = render(index_live)
      assert html =~ "Role created successfully"
      assert html =~ "some is_stuff"
    end

    test "updates role in listing", %{conn: conn, role: role} do
      {:ok, index_live, _html} = live(conn, ~p"/roles")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#roles-#{role.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/roles/#{role}/edit")

      assert render(form_live) =~ "Edit Role"

      assert form_live
             |> form("#role-form", role: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#role-form", role: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/roles")

      html = render(index_live)
      assert html =~ "Role updated successfully"
      assert html =~ "some updated is_stuff"
    end

    test "deletes role in listing", %{conn: conn, role: role} do
      {:ok, index_live, _html} = live(conn, ~p"/roles")

      assert index_live |> element("#roles-#{role.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#roles-#{role.id}")
    end
  end

  describe "Show" do
    setup [:create_role]

    test "displays role", %{conn: conn, role: role} do
      {:ok, _show_live, html} = live(conn, ~p"/roles/#{role}")

      assert html =~ "Show Role"
      assert html =~ role.is_stuff
    end

    test "updates role and returns to show", %{conn: conn, role: role} do
      {:ok, show_live, _html} = live(conn, ~p"/roles/#{role}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/roles/#{role}/edit?return_to=show")

      assert render(form_live) =~ "Edit Role"

      assert form_live
             |> form("#role-form", role: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#role-form", role: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/roles/#{role}")

      html = render(show_live)
      assert html =~ "Role updated successfully"
      assert html =~ "some updated is_stuff"
    end
  end
end
