defmodule NacAppWeb.ApostleareasLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.ApostleareaFixtures
  import NacApp.ApostleServiceFixtures
  import NacApp.UserFixtures

  setup %{conn: conn} do
    user = users_fixture()

    %{conn: init_test_session(conn, user_id: user.id), user: user}
  end

  @create_attrs %{
    status: "D",
    apostlearea_name: "some apostlearea_name",
    apostlearea_code: "some apostlearea_code",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    status: "D",
    apostlearea_name: "some updated apostlearea_name",
    apostlearea_code: "some updated apostlearea_code",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{
    status: nil,
    apostlearea_name: nil,
    apostlearea_code: nil,
    apostle_name: nil,
    created_by: nil,
    updated_by: nil
  }
  defp create_apostleareas(_) do
    apostle = apostle_fixture()
    apostleareas = apostleareas_fixture(%{apostle_name: apostle.id})

    %{apostleareas: apostleareas}
  end

  describe "Index" do
    setup [:create_apostleareas]

    test "lists all apostlearea", %{conn: conn, apostleareas: apostleareas} do
      {:ok, _index_live, html} = live(conn, ~p"/apostlearea")

      assert html =~ "Listing Apostle Area"
      assert html =~ apostleareas.apostlearea_name
    end

    test "saves new apostleareas", %{conn: conn, user: user} do
      apostle = apostle_fixture()
      create_attrs = Map.put(@create_attrs, :apostle_name, apostle.id)

      {:ok, index_live, _html} = live(conn, ~p"/apostlearea")

      assert index_live
             |> element("a", "New Apostle Area")
             |> render_click() =~ "Create Apostle Area"

      assert_patch(index_live, ~p"/apostlearea/new")

      assert index_live
             |> form("#apostleareas-form", apostleareas: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      index_live
      |> form("#apostleareas-form", apostleareas: create_attrs)
      |> render_submit()

      assert_patch(index_live, ~p"/apostlearea")

      html = render(index_live)
      assert html =~ "Apostle area created successfully"
      assert html =~ "some apostlearea_name"

      apostleareas =
        NacApp.Apostlearea.list_apostlearea()
        |> Enum.filter(&(&1.apostlearea_name == "some apostlearea_name"))
        |> Enum.max_by(& &1.id)

      assert apostleareas.created_by == user.id
      assert is_nil(apostleareas.updated_by)
    end

    test "updates apostleareas in listing", %{conn: conn, apostleareas: apostleareas, user: user} do
      apostle = apostle_fixture()
      update_attrs = Map.put(@update_attrs, :apostle_name, apostle.id)

      {:ok, index_live, _html} = live(conn, ~p"/apostlearea")

      assert index_live
             |> element("#apostlearea-#{apostleareas.id} a", "Edit")
             |> render_click() =~ "Edit Apostle Area"

      assert_patch(index_live, ~p"/apostlearea/#{apostleareas}/edit")

      assert index_live
             |> form("#apostleareas-form", apostleareas: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      index_live
      |> form("#apostleareas-form", apostleareas: update_attrs)
      |> render_submit()

      assert_patch(index_live, ~p"/apostlearea")

      html = render(index_live)
      assert html =~ "Apostle area updated successfully"
      assert html =~ "some updated apostlearea_name"

      apostleareas = NacApp.Apostlearea.get_apostleareas!(apostleareas.id)
      assert apostleareas.created_by == 42
      assert apostleareas.updated_by == user.id
    end

    test "deletes apostleareas in listing", %{conn: conn, apostleareas: apostleareas} do
      {:ok, index_live, _html} = live(conn, ~p"/apostlearea")

      assert index_live
             |> element("#apostlearea-#{apostleareas.id} a", "Delete")
             |> render_click()

      refute has_element?(index_live, "#apostlearea-#{apostleareas.id}")
    end
  end

  describe "Show" do
    setup [:create_apostleareas]

    test "displays apostleareas", %{conn: conn, apostleareas: apostleareas} do
      {:ok, _show_live, html} = live(conn, ~p"/apostlearea/#{apostleareas}")

      assert html =~ "Show Apostleareas"
      assert html =~ apostleareas.apostlearea_name
    end

    test "updates apostleareas and returns to show", %{
      conn: conn,
      apostleareas: apostleareas,
      user: user
    } do
      apostle = apostle_fixture()
      update_attrs = Map.put(@update_attrs, :apostle_name, apostle.id)

      {:ok, show_live, _html} = live(conn, ~p"/apostlearea/#{apostleareas}")

      assert {:ok, form_live, _} =
               show_live
               |> element(~s|a[href="/apostlearea/#{apostleareas.id}/edit?return_to=show"]|)
               |> render_click()
               |> follow_redirect(conn, ~p"/apostlearea/#{apostleareas}/edit?return_to=show")

      assert render(form_live) =~ "Edit Apostle Area"

      assert form_live
             |> form("#apostleareas-form", apostleareas: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      form_live
      |> form("#apostleareas-form", apostleareas: update_attrs)
      |> render_submit()

      assert_patch(form_live, ~p"/apostlearea")

      html = render(form_live)
      assert html =~ "Apostle area updated successfully"
      assert html =~ "some updated apostlearea_name"

      apostleareas = NacApp.Apostlearea.get_apostleareas!(apostleareas.id)
      assert apostleareas.created_by == 42
      assert apostleareas.updated_by == user.id
    end
  end
end
