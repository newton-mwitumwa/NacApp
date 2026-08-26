defmodule NacAppWeb.CongrgationRegisterLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.ApostleSubdistrictServiceFixtures
  import NacApp.ApostleareaFixtures
  import NacApp.ApostledistrictServiceFixtures
  import NacApp.ChoirLevelRegisterServiceFixtures
  import NacApp.CongregationServiceFixtures
  import NacApp.CongrgationRegisterServiceFixtures
  import NacApp.RoleServiceFixtures
  import NacApp.UserFixtures

  alias NacApp.CongrgationRegisterService

  @create_attrs %{
    status: "some status",
    congregation_id: 42,
    first_name: "some first_name",
    last_name: "some last_name",
    mobile_number: "some mobile_number",
    choir_category: "some choir_category",
    choir_group: "some choir_group",
    choir_level_id: 42,
    member_number: "some member_number",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    status: "some updated status",
    congregation_id: 43,
    first_name: "some updated first_name",
    last_name: "some updated last_name",
    mobile_number: "some updated mobile_number",
    choir_category: "some updated choir_category",
    choir_group: "some updated choir_group",
    choir_level_id: 43,
    member_number: "some updated member_number",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{
    status: nil,
    congregation_id: nil,
    first_name: nil,
    last_name: nil,
    mobile_number: nil,
    choir_category: nil,
    choir_group: nil,
    choir_level_id: nil,
    member_number: nil,
    created_by: nil,
    updated_by: nil
  }
  defp create_congrgation_register(_) do
    congrgation_register = congrgation_register_fixture()

    %{congrgation_register: congrgation_register}
  end

  test "renders choir category and group options in the congregation register edit modal", %{
    conn: conn
  } do
    role =
      role_fixture(
        is_stuff: "true",
        status: "A",
        rights: %{
          "view_congregation_register" => "true",
          "update_congregation_register" => "true"
        }
      )

    user = users_fixture(role_id: role.id, status: "A")
    choir_level = choir_level_fixture(level_name: "Congregation", status: "A")
    area = apostleareas_fixture(apostlearea_name: "Transfer Area", status: "A")

    district =
      apostle_district_fixture(
        apostlearea_id: area.id,
        apostledistrict_name: "Transfer District",
        status: "A"
      )

    subdistrict = apostle_sub_district_fixture(district_id: district.id, status: "A")

    congregation =
      congregation_fixture(
        subdistrict_id: subdistrict.id,
        congrgation_name: "Transfer Congregation",
        status: "A"
      )

    register =
      congrgation_register_fixture(
        status: "A",
        congregation_id: congregation.id,
        choir_level_id: choir_level.id,
        choir_level_ids: Integer.to_string(choir_level.id)
      )

    conn =
      init_test_session(conn,
        user_id: user.id,
        last_seen_at: System.system_time(:second)
      )

    {:ok, view, _html} =
      live(conn, ~p"/apostle_congregation_register/#{register.id}/edit")

    assert has_element?(
             view,
             "#congregation-register-form select[name='congrgation_register[choir_category]']"
           )

    assert has_element?(
             view,
             "#congregation-register-form select[name='congrgation_register[choir_group]']"
           )
  end

  test "transfers a choir register member from the row action", %{conn: conn} do
    role =
      role_fixture(
        is_stuff: "true",
        status: "A",
        rights: %{
          "view_congregation_register" => "true",
          "update_congregation_register" => "true"
        }
      )

    user = users_fixture(role_id: role.id, status: "A")
    choir_level = choir_level_fixture(level_name: "Congregation", status: "A")
    area = apostleareas_fixture(apostlearea_name: "Transfer Area", status: "A")

    district =
      apostle_district_fixture(
        apostlearea_id: area.id,
        apostledistrict_name: "Transfer District",
        status: "A"
      )

    subdistrict = apostle_sub_district_fixture(district_id: district.id, status: "A")

    congregation =
      congregation_fixture(
        subdistrict_id: subdistrict.id,
        congrgation_name: "Transfer Congregation",
        status: "A"
      )

    destination_area = apostleareas_fixture(apostlearea_name: "Destination Area", status: "A")

    destination_district =
      apostle_district_fixture(
        apostlearea_id: destination_area.id,
        apostledistrict_name: "Destination District",
        status: "A"
      )

    destination_subdistrict =
      apostle_sub_district_fixture(district_id: destination_district.id, status: "A")

    destination_congregation =
      congregation_fixture(
        subdistrict_id: destination_subdistrict.id,
        congrgation_name: "Destination Congregation",
        status: "A"
      )

    register =
      congrgation_register_fixture(
        status: "A",
        congregation_id: congregation.id,
        choir_level_id: choir_level.id,
        choir_level_ids: Integer.to_string(choir_level.id)
      )

    conn =
      init_test_session(conn,
        user_id: user.id,
        last_seen_at: System.system_time(:second)
      )

    {:ok, view, _html} = live(conn, ~p"/apostle_congregation_register")

    assert has_element?(view, "#transfer-choir-register-#{register.id}")

    view
    |> element("#transfer-choir-register-#{register.id}")
    |> render_click()

    assert_patch(view, ~p"/apostle_congregation_register/#{register.id}/transfer")
    transfer_view = view

    assert has_element?(transfer_view, "#congregation-register-form")
    assert has_element?(transfer_view, "#transfer-area-id option[selected][value='#{area.id}']")

    assert has_element?(
             transfer_view,
             "#transfer-district-id option[selected][value='#{district.id}']"
           )

    render_change(transfer_view, "validate", %{
      "transfer" => %{"area_id" => destination_area.id, "district_id" => ""},
      "congrgation_register" => %{}
    })

    assert has_element?(
             transfer_view,
             "#transfer-district-id option[value='#{destination_district.id}']"
           )

    render_change(transfer_view, "validate", %{
      "transfer" => %{
        "area_id" => destination_area.id,
        "district_id" => destination_district.id
      },
      "congrgation_register" => %{}
    })

    assert has_element?(
             transfer_view,
             "select[name='congrgation_register[congregation_id]'] option[value='#{destination_congregation.id}']"
           )

    render_submit(transfer_view, "save", %{
      "congrgation_register" => %{
        "congregation_id" => destination_congregation.id,
        "first_name" => register.first_name,
        "last_name" => register.last_name,
        "mobile_number" => register.mobile_number,
        "choir_category" => "YPC",
        "choir_group" => register.choir_group,
        "status" => register.status
      }
    })

    assert render(transfer_view) =~ "Choir register member transferred successfully"

    transferred_register = CongrgationRegisterService.get_congrgation_register!(register.id)
    assert transferred_register.congregation_id == destination_congregation.id
    assert transferred_register.choir_category == "YPC"
    assert transferred_register.transfer_status == "transferred"
    assert has_element?(transfer_view, "#transfer-status-#{register.id}", "Transferred")

    assert has_element?(
             transfer_view,
             "#congregation-#{register.id}",
             destination_congregation.congrgation_name
           )
  end

  describe "Index" do
    setup [:create_congrgation_register]

    test "lists all congrgationregisters", %{
      conn: conn,
      congrgation_register: congrgation_register
    } do
      {:ok, _index_live, html} = live(conn, ~p"/congrgationregisters")

      assert html =~ "Listing Congrgationregisters"
      assert html =~ congrgation_register.first_name
    end

    test "saves new congrgation_register", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/congrgationregisters")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Congrgation register")
               |> render_click()
               |> follow_redirect(conn, ~p"/congrgationregisters/new")

      assert render(form_live) =~ "New Congrgation register"

      assert form_live
             |> form("#congrgation_register-form", congrgation_register: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#congrgation_register-form", congrgation_register: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/congrgationregisters")

      html = render(index_live)
      assert html =~ "Congrgation register created successfully"
      assert html =~ "some first_name"
    end

    test "updates congrgation_register in listing", %{
      conn: conn,
      congrgation_register: congrgation_register
    } do
      {:ok, index_live, _html} = live(conn, ~p"/congrgationregisters")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#congrgationregisters-#{congrgation_register.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/congrgationregisters/#{congrgation_register}/edit")

      assert render(form_live) =~ "Edit Congrgation register"

      assert form_live
             |> form("#congrgation_register-form", congrgation_register: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#congrgation_register-form", congrgation_register: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/congrgationregisters")

      html = render(index_live)
      assert html =~ "Congrgation register updated successfully"
      assert html =~ "some updated first_name"
    end

    test "deletes congrgation_register in listing", %{
      conn: conn,
      congrgation_register: congrgation_register
    } do
      {:ok, index_live, _html} = live(conn, ~p"/congrgationregisters")

      assert index_live
             |> element("#congrgationregisters-#{congrgation_register.id} a", "Delete")
             |> render_click()

      refute has_element?(index_live, "#congrgationregisters-#{congrgation_register.id}")
    end
  end

  describe "Show" do
    setup [:create_congrgation_register]

    test "displays congrgation_register", %{
      conn: conn,
      congrgation_register: congrgation_register
    } do
      {:ok, _show_live, html} = live(conn, ~p"/congrgationregisters/#{congrgation_register}")

      assert html =~ "Show Congrgation register"
      assert html =~ congrgation_register.first_name
    end

    test "updates congrgation_register and returns to show", %{
      conn: conn,
      congrgation_register: congrgation_register
    } do
      {:ok, show_live, _html} = live(conn, ~p"/congrgationregisters/#{congrgation_register}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(
                 conn,
                 ~p"/congrgationregisters/#{congrgation_register}/edit?return_to=show"
               )

      assert render(form_live) =~ "Edit Congrgation register"

      assert form_live
             |> form("#congrgation_register-form", congrgation_register: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#congrgation_register-form", congrgation_register: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/congrgationregisters/#{congrgation_register}")

      html = render(show_live)
      assert html =~ "Congrgation register updated successfully"
      assert html =~ "some updated first_name"
    end
  end
end
