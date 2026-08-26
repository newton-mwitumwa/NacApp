defmodule NacAppWeb.UsersLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.UserFixtures

  setup %{conn: conn} do
    user = users_fixture()

    %{conn: init_test_session(conn, user_id: user.id), user: user}
  end

  @create_attrs %{
    status: "D",
    password: "Some@123",
    first_name: "some first_name",
    second_name: "some second_name",
    role_name: "some role_name",
    login_attempts: 42,
    role_id: 42,
    phone_number: 42,
    email: "some email",
    created_by: 42,
    updated_by: 42,
    ministerial_position: 42,
    church_district: 42,
    church_area: 42,
    church_sub_district: 42,
    congregation: 42
  }
  @update_attrs %{
    status: "D",
    password: "Updated@123",
    first_name: "some updated first_name",
    second_name: "some updated second_name",
    role_name: "some updated role_name",
    login_attempts: 43,
    role_id: 43,
    phone_number: 43,
    email: "some updated email",
    created_by: 43,
    updated_by: 43,
    ministerial_position: 43,
    church_district: 43,
    church_area: 43,
    church_sub_district: 43,
    congregation: 43
  }
  @invalid_attrs %{
    status: nil,
    password: nil,
    first_name: nil,
    second_name: nil,
    role_name: nil,
    login_attempts: nil,
    role_id: nil,
    phone_number: nil,
    email: nil,
    created_by: nil,
    updated_by: nil,
    ministerial_position: nil,
    church_district: nil,
    church_area: nil,
    church_sub_district: nil,
    congregation: nil
  }
  defp create_users(_) do
    users = users_fixture()

    %{users: users}
  end

  describe "Index" do
    setup [:create_users]

    test "lists all user", %{conn: conn, users: users} do
      {:ok, _index_live, html} = live(conn, ~p"/user")

      assert html =~ "Listing User"
      assert html =~ users.first_name
    end

    test "saves new users", %{conn: conn, user: user} do
      {:ok, index_live, _html} = live(conn, ~p"/user")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Users")
               |> render_click()
               |> follow_redirect(conn, ~p"/user/new")

      assert render(form_live) =~ "New Users"

      assert form_live
             |> form("#users-form", users: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#users-form", users: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/user")

      html = render(index_live)
      assert html =~ "Users created successfully"
      assert html =~ "some first_name"

      users =
        NacApp.User.list_user()
        |> Enum.find(&(&1.email == "some email"))

      assert users.created_by == user.id
      assert is_nil(users.updated_by)
    end

    test "updates users in listing", %{conn: conn, users: users, user: user} do
      {:ok, index_live, _html} = live(conn, ~p"/user")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#user-#{users.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/user/#{users}/edit")

      assert render(form_live) =~ "Edit Users"

      assert form_live
             |> form("#users-form", users: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#users-form", users: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/user")

      html = render(index_live)
      assert html =~ "Users updated successfully"
      assert html =~ "some updated first_name"

      users = NacApp.User.get_users!(users.id)
      assert users.created_by == 42
      assert users.updated_by == user.id
    end

    test "deletes users in listing", %{conn: conn, users: users} do
      {:ok, index_live, _html} = live(conn, ~p"/user")

      assert index_live |> element("#user-#{users.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#user-#{users.id}")
    end
  end

  describe "Show" do
    setup [:create_users]

    test "displays users", %{conn: conn, users: users} do
      {:ok, _show_live, html} = live(conn, ~p"/user/#{users}")

      assert html =~ "Show Users"
      assert html =~ users.first_name
    end

    test "updates users and returns to show", %{conn: conn, users: users, user: user} do
      {:ok, show_live, _html} = live(conn, ~p"/user/#{users}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/user/#{users}/edit?return_to=show")

      assert render(form_live) =~ "Edit Users"

      assert form_live
             |> form("#users-form", users: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#users-form", users: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/user/#{users}")

      html = render(show_live)
      assert html =~ "Users updated successfully"
      assert html =~ "some updated first_name"

      users = NacApp.User.get_users!(users.id)
      assert users.created_by == 42
      assert users.updated_by == user.id
    end
  end
end
