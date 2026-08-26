defmodule NacAppWeb.ApostleSubDistrictLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.ApostleSubdistrictServiceFixtures

  @create_attrs %{
    status: "some status",
    district_id: 42,
    subdistrict_name: "some subdistrict_name",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    status: "some updated status",
    district_id: 43,
    subdistrict_name: "some updated subdistrict_name",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{
    status: nil,
    district_id: nil,
    subdistrict_name: nil,
    created_by: nil,
    updated_by: nil
  }
  defp create_apostle_sub_district(_) do
    apostle_sub_district = apostle_sub_district_fixture()

    %{apostle_sub_district: apostle_sub_district}
  end

  describe "Index" do
    setup [:create_apostle_sub_district]

    test "lists all apostlesubdistricts", %{
      conn: conn,
      apostle_sub_district: apostle_sub_district
    } do
      {:ok, _index_live, html} = live(conn, ~p"/apostlesubdistricts")

      assert html =~ "Listing Apostlesubdistricts"
      assert html =~ apostle_sub_district.subdistrict_name
    end

    test "saves new apostle_sub_district", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/apostlesubdistricts")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Apostle sub district")
               |> render_click()
               |> follow_redirect(conn, ~p"/apostlesubdistricts/new")

      assert render(form_live) =~ "New Apostle sub district"

      assert form_live
             |> form("#apostle_sub_district-form", apostle_sub_district: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#apostle_sub_district-form", apostle_sub_district: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/apostlesubdistricts")

      html = render(index_live)
      assert html =~ "Apostle sub district created successfully"
      assert html =~ "some subdistrict_name"
    end

    test "updates apostle_sub_district in listing", %{
      conn: conn,
      apostle_sub_district: apostle_sub_district
    } do
      {:ok, index_live, _html} = live(conn, ~p"/apostlesubdistricts")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#apostlesubdistricts-#{apostle_sub_district.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/apostlesubdistricts/#{apostle_sub_district}/edit")

      assert render(form_live) =~ "Edit Apostle sub district"

      assert form_live
             |> form("#apostle_sub_district-form", apostle_sub_district: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#apostle_sub_district-form", apostle_sub_district: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/apostlesubdistricts")

      html = render(index_live)
      assert html =~ "Apostle sub district updated successfully"
      assert html =~ "some updated subdistrict_name"
    end

    test "deletes apostle_sub_district in listing", %{
      conn: conn,
      apostle_sub_district: apostle_sub_district
    } do
      {:ok, index_live, _html} = live(conn, ~p"/apostlesubdistricts")

      assert index_live
             |> element("#apostlesubdistricts-#{apostle_sub_district.id} a", "Delete")
             |> render_click()

      refute has_element?(index_live, "#apostlesubdistricts-#{apostle_sub_district.id}")
    end
  end

  describe "Show" do
    setup [:create_apostle_sub_district]

    test "displays apostle_sub_district", %{
      conn: conn,
      apostle_sub_district: apostle_sub_district
    } do
      {:ok, _show_live, html} = live(conn, ~p"/apostlesubdistricts/#{apostle_sub_district}")

      assert html =~ "Show Apostle sub district"
      assert html =~ apostle_sub_district.subdistrict_name
    end

    test "updates apostle_sub_district and returns to show", %{
      conn: conn,
      apostle_sub_district: apostle_sub_district
    } do
      {:ok, show_live, _html} = live(conn, ~p"/apostlesubdistricts/#{apostle_sub_district}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(
                 conn,
                 ~p"/apostlesubdistricts/#{apostle_sub_district}/edit?return_to=show"
               )

      assert render(form_live) =~ "Edit Apostle sub district"

      assert form_live
             |> form("#apostle_sub_district-form", apostle_sub_district: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#apostle_sub_district-form", apostle_sub_district: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/apostlesubdistricts/#{apostle_sub_district}")

      html = render(show_live)
      assert html =~ "Apostle sub district updated successfully"
      assert html =~ "some updated subdistrict_name"
    end
  end
end
