defmodule NacAppWeb.CongregationLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.CongregationServiceFixtures

  @create_attrs %{
    status: "some status",
    subdistrict_id: 42,
    congrgation_name: "some congrgation_name",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    status: "some updated status",
    subdistrict_id: 43,
    congrgation_name: "some updated congrgation_name",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{
    status: nil,
    subdistrict_id: nil,
    congrgation_name: nil,
    created_by: nil,
    updated_by: nil
  }
  defp create_congregation(_) do
    congregation = congregation_fixture()

    %{congregation: congregation}
  end

  describe "Index" do
    setup [:create_congregation]

    test "lists all congregations", %{conn: conn, congregation: congregation} do
      {:ok, _index_live, html} = live(conn, ~p"/congregations")

      assert html =~ "Listing Congregations"
      assert html =~ congregation.congrgation_name
    end

    test "saves new congregation", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/congregations")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Congregation")
               |> render_click()
               |> follow_redirect(conn, ~p"/congregations/new")

      assert render(form_live) =~ "New Congregation"

      assert form_live
             |> form("#congregation-form", congregation: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#congregation-form", congregation: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/congregations")

      html = render(index_live)
      assert html =~ "Congregation created successfully"
      assert html =~ "some congrgation_name"
    end

    test "updates congregation in listing", %{conn: conn, congregation: congregation} do
      {:ok, index_live, _html} = live(conn, ~p"/congregations")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#congregations-#{congregation.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/congregations/#{congregation}/edit")

      assert render(form_live) =~ "Edit Congregation"

      assert form_live
             |> form("#congregation-form", congregation: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#congregation-form", congregation: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/congregations")

      html = render(index_live)
      assert html =~ "Congregation updated successfully"
      assert html =~ "some updated congrgation_name"
    end

    test "deletes congregation in listing", %{conn: conn, congregation: congregation} do
      {:ok, index_live, _html} = live(conn, ~p"/congregations")

      assert index_live
             |> element("#congregations-#{congregation.id} a", "Delete")
             |> render_click()

      refute has_element?(index_live, "#congregations-#{congregation.id}")
    end
  end

  describe "Show" do
    setup [:create_congregation]

    test "displays congregation", %{conn: conn, congregation: congregation} do
      {:ok, _show_live, html} = live(conn, ~p"/congregations/#{congregation}")

      assert html =~ "Show Congregation"
      assert html =~ congregation.congrgation_name
    end

    test "updates congregation and returns to show", %{conn: conn, congregation: congregation} do
      {:ok, show_live, _html} = live(conn, ~p"/congregations/#{congregation}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/congregations/#{congregation}/edit?return_to=show")

      assert render(form_live) =~ "Edit Congregation"

      assert form_live
             |> form("#congregation-form", congregation: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#congregation-form", congregation: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/congregations/#{congregation}")

      html = render(show_live)
      assert html =~ "Congregation updated successfully"
      assert html =~ "some updated congrgation_name"
    end
  end
end
