defmodule NacAppWeb.ApostleDistrictLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.ApostledistrictServiceFixtures
  import NacApp.UserFixtures

  setup %{conn: conn} do
    user = users_fixture()

    %{conn: init_test_session(conn, user_id: user.id), user: user}
  end

  @create_attrs %{
    status: "D",
    apostlearea_id: 42,
    apostledistrict_name: "some apostledistrict_name",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    status: "D",
    apostlearea_id: 43,
    apostledistrict_name: "some updated apostledistrict_name",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{
    status: nil,
    apostlearea_id: nil,
    apostledistrict_name: nil,
    created_by: nil,
    updated_by: nil
  }
  defp create_apostle_district(_) do
    apostle_district = apostle_district_fixture()

    %{apostle_district: apostle_district}
  end

  describe "Index" do
    setup [:create_apostle_district]

    test "lists all apostledistricts", %{conn: conn, apostle_district: apostle_district} do
      {:ok, _index_live, html} = live(conn, ~p"/apostledistricts")

      assert html =~ "Listing Apostledistricts"
      assert html =~ apostle_district.apostledistrict_name
    end

    test "saves new apostle_district", %{conn: conn, user: user} do
      {:ok, index_live, _html} = live(conn, ~p"/apostledistricts")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Apostle district")
               |> render_click()
               |> follow_redirect(conn, ~p"/apostledistricts/new")

      assert render(form_live) =~ "New Apostle district"

      assert form_live
             |> form("#apostle_district-form", apostle_district: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#apostle_district-form", apostle_district: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/apostledistricts")

      html = render(index_live)
      assert html =~ "Apostle district created successfully"
      assert html =~ "some apostledistrict_name"

      apostle_district =
        NacApp.ApostledistrictService.list_apostledistricts()
        |> Enum.filter(&(&1.apostledistrict_name == "some apostledistrict_name"))
        |> Enum.max_by(& &1.id)

      assert apostle_district.created_by == user.id
      assert is_nil(apostle_district.updated_by)
    end

    test "updates apostle_district in listing", %{
      conn: conn,
      apostle_district: apostle_district,
      user: user
    } do
      {:ok, index_live, _html} = live(conn, ~p"/apostledistricts")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#apostledistricts-#{apostle_district.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/apostledistricts/#{apostle_district}/edit")

      assert render(form_live) =~ "Edit Apostle district"

      assert form_live
             |> form("#apostle_district-form", apostle_district: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#apostle_district-form", apostle_district: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/apostledistricts")

      html = render(index_live)
      assert html =~ "Apostle district updated successfully"
      assert html =~ "some updated apostledistrict_name"

      apostle_district =
        NacApp.ApostledistrictService.get_apostle_district!(apostle_district.id)

      assert apostle_district.created_by == 42
      assert apostle_district.updated_by == user.id
    end

    test "deletes apostle_district in listing", %{conn: conn, apostle_district: apostle_district} do
      {:ok, index_live, _html} = live(conn, ~p"/apostledistricts")

      assert index_live
             |> element("#apostledistricts-#{apostle_district.id} a", "Delete")
             |> render_click()

      refute has_element?(index_live, "#apostledistricts-#{apostle_district.id}")
    end
  end

  describe "Show" do
    setup [:create_apostle_district]

    test "displays apostle_district", %{conn: conn, apostle_district: apostle_district} do
      {:ok, _show_live, html} = live(conn, ~p"/apostledistricts/#{apostle_district}")

      assert html =~ "Show Apostle district"
      assert html =~ apostle_district.apostledistrict_name
    end

    test "updates apostle_district and returns to show", %{
      conn: conn,
      apostle_district: apostle_district,
      user: user
    } do
      {:ok, show_live, _html} = live(conn, ~p"/apostledistricts/#{apostle_district}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(
                 conn,
                 ~p"/apostledistricts/#{apostle_district}/edit?return_to=show"
               )

      assert render(form_live) =~ "Edit Apostle district"

      assert form_live
             |> form("#apostle_district-form", apostle_district: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#apostle_district-form", apostle_district: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/apostledistricts/#{apostle_district}")

      html = render(show_live)
      assert html =~ "Apostle district updated successfully"
      assert html =~ "some updated apostledistrict_name"

      apostle_district =
        NacApp.ApostledistrictService.get_apostle_district!(apostle_district.id)

      assert apostle_district.created_by == 42
      assert apostle_district.updated_by == user.id
    end
  end
end
