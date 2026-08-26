defmodule NacAppWeb.ChoirLeaderLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.ChoirLeaderServiceFixtures

  @create_attrs %{
    position: "some position",
    status: "some status",
    choir_group_id: 42,
    apostle_area_id: 42,
    apostle_district_id: 42,
    congrgation_id: 42,
    first_name: "some first_name",
    last_name: "some last_name",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    position: "some updated position",
    status: "some updated status",
    choir_group_id: 43,
    apostle_area_id: 43,
    apostle_district_id: 43,
    congrgation_id: 43,
    first_name: "some updated first_name",
    last_name: "some updated last_name",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{
    position: nil,
    status: nil,
    choir_group_id: nil,
    apostle_area_id: nil,
    apostle_district_id: nil,
    congrgation_id: nil,
    first_name: nil,
    last_name: nil,
    created_by: nil,
    updated_by: nil
  }
  defp create_choir_leader(_) do
    choir_leader = choir_leader_fixture()

    %{choir_leader: choir_leader}
  end

  describe "Index" do
    setup [:create_choir_leader]

    test "lists all choirleaders", %{conn: conn, choir_leader: choir_leader} do
      {:ok, _index_live, html} = live(conn, ~p"/choirleaders")

      assert html =~ "Listing Choirleaders"
      assert html =~ choir_leader.first_name
    end

    test "saves new choir_leader", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/choirleaders")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Choir leader")
               |> render_click()
               |> follow_redirect(conn, ~p"/choirleaders/new")

      assert render(form_live) =~ "New Choir leader"

      assert form_live
             |> form("#choir_leader-form", choir_leader: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#choir_leader-form", choir_leader: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/choirleaders")

      html = render(index_live)
      assert html =~ "Choir leader created successfully"
      assert html =~ "some first_name"
    end

    test "updates choir_leader in listing", %{conn: conn, choir_leader: choir_leader} do
      {:ok, index_live, _html} = live(conn, ~p"/choirleaders")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#choirleaders-#{choir_leader.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/choirleaders/#{choir_leader}/edit")

      assert render(form_live) =~ "Edit Choir leader"

      assert form_live
             |> form("#choir_leader-form", choir_leader: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#choir_leader-form", choir_leader: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/choirleaders")

      html = render(index_live)
      assert html =~ "Choir leader updated successfully"
      assert html =~ "some updated first_name"
    end

    test "deletes choir_leader in listing", %{conn: conn, choir_leader: choir_leader} do
      {:ok, index_live, _html} = live(conn, ~p"/choirleaders")

      assert index_live
             |> element("#choirleaders-#{choir_leader.id} a", "Delete")
             |> render_click()

      refute has_element?(index_live, "#choirleaders-#{choir_leader.id}")
    end
  end

  describe "Show" do
    setup [:create_choir_leader]

    test "displays choir_leader", %{conn: conn, choir_leader: choir_leader} do
      {:ok, _show_live, html} = live(conn, ~p"/choirleaders/#{choir_leader}")

      assert html =~ "Show Choir leader"
      assert html =~ choir_leader.first_name
    end

    test "updates choir_leader and returns to show", %{conn: conn, choir_leader: choir_leader} do
      {:ok, show_live, _html} = live(conn, ~p"/choirleaders/#{choir_leader}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/choirleaders/#{choir_leader}/edit?return_to=show")

      assert render(form_live) =~ "Edit Choir leader"

      assert form_live
             |> form("#choir_leader-form", choir_leader: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#choir_leader-form", choir_leader: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/choirleaders/#{choir_leader}")

      html = render(show_live)
      assert html =~ "Choir leader updated successfully"
      assert html =~ "some updated first_name"
    end
  end
end
