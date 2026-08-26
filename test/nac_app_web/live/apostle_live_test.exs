defmodule NacAppWeb.ApostleLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.ApostleServiceFixtures
  import NacApp.ApostleareaFixtures
  import NacApp.UserFixtures

  @create_attrs %{
    status: "some status",
    apostle_area_id: 42,
    apostle_first_name: "some apostle_first_name",
    apostle_last_name: "some apostle_last_name",
    apostle_man_number: "some apostle_man_number",
    mobile_number: "some mobile_number",
    created_by: 42,
    updated_by: 42,
    islead: true
  }
  @update_attrs %{
    status: "some updated status",
    apostle_area_id: 43,
    apostle_first_name: "some updated apostle_first_name",
    apostle_last_name: "some updated apostle_last_name",
    apostle_man_number: "some updated apostle_man_number",
    mobile_number: "some updated mobile_number",
    created_by: 43,
    updated_by: 43,
    islead: false
  }
  @invalid_attrs %{
    status: nil,
    apostle_area_id: nil,
    apostle_first_name: nil,
    apostle_last_name: nil,
    apostle_man_number: nil,
    mobile_number: nil,
    created_by: nil,
    updated_by: nil,
    islead: false
  }
  defp create_apostle(%{apostlearea: apostlearea}) do
    apostle = apostle_fixture(%{apostle_area_id: apostlearea.id, status: "A"})

    %{apostle: apostle}
  end

  defp create_apostlearea(_) do
    apostlearea = apostleareas_fixture(%{status: "A"})

    %{apostlearea: apostlearea}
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
    setup [:log_in, :create_apostlearea, :create_apostle]

    test "lists all apostles", %{conn: conn, apostle: apostle} do
      {:ok, _index_live, html} = live(conn, ~p"/apostles")

      assert html =~ "Listing Ministers"
      assert html =~ apostle.apostle_first_name
    end

    test "saves new apostle", %{conn: conn, apostlearea: apostlearea} do
      {:ok, index_live, _html} = live(conn, ~p"/apostles")

      index_live
      |> element("a", "New Apostle")
      |> render_click()

      assert_patch(index_live, ~p"/apostles/new")

      assert render(index_live) =~ "Create Minister"

      assert index_live
             |> form("#apostle-form", apostle: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      index_live
      |> form("#apostle-form", apostle: Map.put(@create_attrs, :apostle_area_id, apostlearea.id))
      |> render_submit()

      assert_patch(index_live, ~p"/apostles")

      html = render(index_live)
      assert html =~ "Apostle created successfully"
      assert html =~ "some apostle_first_name"
    end

    test "updates apostle in listing", %{conn: conn, apostle: apostle, apostlearea: apostlearea} do
      {:ok, index_live, _html} = live(conn, ~p"/apostles")

      index_live
      |> element("#apostles-#{apostle.id} a", "Edit")
      |> render_click()

      assert_patch(index_live, ~p"/apostles/#{apostle}/edit")
      assert render(index_live) =~ "Edit Apostle"

      assert index_live
             |> form("#apostle-form", apostle: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      index_live
      |> form("#apostle-form", apostle: Map.put(@update_attrs, :apostle_area_id, apostlearea.id))
      |> render_submit()

      assert_patch(index_live, ~p"/apostles")

      html = render(index_live)
      assert html =~ "Apostle updated successfully"
      assert html =~ "some updated apostle_first_name"
    end

    test "deletes apostle in listing", %{conn: conn, apostle: apostle} do
      {:ok, index_live, _html} = live(conn, ~p"/apostles")

      assert index_live |> element("#apostles-#{apostle.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#apostles-#{apostle.id}")
    end
  end

  describe "Show" do
    setup [:log_in, :create_apostlearea, :create_apostle]

    test "displays apostle", %{conn: conn, apostle: apostle} do
      {:ok, _show_live, html} = live(conn, ~p"/apostles/#{apostle}")

      assert html =~ "Show Apostle"
      assert html =~ apostle.apostle_first_name
    end

    test "updates apostle and returns to show", %{
      conn: conn,
      apostle: apostle,
      apostlearea: apostlearea
    } do
      {:ok, show_live, _html} = live(conn, ~p"/apostles/#{apostle}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/apostles/#{apostle}/edit")

      assert render(form_live) =~ "Edit Apostle"

      assert form_live
             |> form("#apostle-form", apostle: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      form_live
      |> form("#apostle-form", apostle: Map.put(@update_attrs, :apostle_area_id, apostlearea.id))
      |> render_submit()

      assert_patch(form_live, ~p"/apostles")

      html = render(form_live)
      assert html =~ "Apostle updated successfully"
      assert html =~ "some updated apostle_first_name"
    end
  end
end
