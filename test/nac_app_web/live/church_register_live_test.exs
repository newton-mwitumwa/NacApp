defmodule NacAppWeb.ChurchRegisterLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.ApostleSubdistrictServiceFixtures
  import NacApp.ApostleareaFixtures
  import NacApp.ApostledistrictServiceFixtures
  import NacApp.ChurchRegisterServiceFixtures
  import NacApp.CongregationServiceFixtures
  import NacApp.RoleServiceFixtures
  import NacApp.UserFixtures

  alias NacApp.ChurchRegisterService

  @create_attrs %{
    status: "some status",
    apostle_area_id: 42,
    apostle_district_id: 42,
    congregation_id: 42,
    first_name: "some first_name",
    last_name: "some last_name",
    date_of_baptism: "2026-05-06",
    baptised_by: "some baptised_by",
    holy_sealing_date: "2026-05-06",
    sealed_by: "some sealed_by",
    date_of_birth: "2026-05-06",
    member_number: "some member_number",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    status: "some updated status",
    apostle_area_id: 43,
    apostle_district_id: 43,
    congregation_id: 43,
    first_name: "some updated first_name",
    last_name: "some updated last_name",
    date_of_baptism: "2026-05-07",
    baptised_by: "some updated baptised_by",
    holy_sealing_date: "2026-05-07",
    sealed_by: "some updated sealed_by",
    date_of_birth: "2026-05-07",
    member_number: "some updated member_number",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{
    status: nil,
    apostle_area_id: nil,
    apostle_district_id: nil,
    congregation_id: nil,
    first_name: nil,
    last_name: nil,
    date_of_baptism: nil,
    baptised_by: nil,
    holy_sealing_date: nil,
    sealed_by: nil,
    date_of_birth: nil,
    member_number: nil,
    created_by: nil,
    updated_by: nil
  }
  defp create_church_register(_) do
    church_register = church_register_fixture()

    %{church_register: church_register}
  end

  test "transfers a church register member to another location", %{conn: conn} do
    role =
      role_fixture(
        is_stuff: "true",
        status: "A",
        rights: %{
          "view_church_register" => "true",
          "update_church_register" => "true"
        }
      )

    user = users_fixture(role_id: role.id, status: "A")
    area = apostleareas_fixture(apostlearea_name: "Current Area", status: "A")

    district =
      apostle_district_fixture(
        apostlearea_id: area.id,
        apostledistrict_name: "Current District",
        status: "A"
      )

    subdistrict = apostle_sub_district_fixture(district_id: district.id, status: "A")

    congregation =
      congregation_fixture(
        subdistrict_id: subdistrict.id,
        congrgation_name: "Current Congregation",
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
      church_register_fixture(
        apostle_area_id: area.id,
        apostle_district_id: district.id,
        congregation_id: congregation.id,
        status: "A"
      )

    conn =
      init_test_session(conn,
        user_id: user.id,
        last_seen_at: System.system_time(:second)
      )

    {:ok, view, _html} = live(conn, ~p"/church_register")

    view
    |> element("#transfer-church-register-#{register.id}")
    |> render_click()

    assert_patch(view, ~p"/church_register/#{register.id}/transfer")

    render_change(view, "validate", %{
      "church_register" => %{
        "apostle_area_id" => destination_area.id,
        "apostle_district_id" => district.id
      }
    })

    assert has_element?(
             view,
             "select[name='church_register[apostle_district_id]'] option[value='#{destination_district.id}']"
           )

    render_change(view, "validate", %{
      "church_register" => %{
        "apostle_area_id" => destination_area.id,
        "apostle_district_id" => destination_district.id
      }
    })

    assert has_element?(
             view,
             "select[name='church_register[congregation_id]'] option[value='#{destination_congregation.id}']"
           )

    render_submit(view, "save", %{
      "church_register" => %{
        "apostle_area_id" => destination_area.id,
        "apostle_district_id" => destination_district.id,
        "congregation_id" => destination_congregation.id,
        "first_name" => register.first_name,
        "last_name" => register.last_name,
        "date_of_baptism" => register.date_of_baptism,
        "baptised_by" => register.baptised_by,
        "holy_sealing_date" => register.holy_sealing_date,
        "sealed_by" => register.sealed_by,
        "date_of_birth" => register.date_of_birth,
        "status" => register.status
      }
    })

    transferred_register = ChurchRegisterService.get_church_register!(register.id)
    assert transferred_register.apostle_area_id == destination_area.id
    assert transferred_register.apostle_district_id == destination_district.id
    assert transferred_register.congregation_id == destination_congregation.id
    assert transferred_register.transfer_status == "transferred"
    assert has_element?(view, "#church-transfer-status-#{register.id}", "Transferred")
  end

  describe "Index" do
    setup [:create_church_register]

    test "lists all churchregisters", %{conn: conn, church_register: church_register} do
      {:ok, _index_live, html} = live(conn, ~p"/churchregisters")

      assert html =~ "Listing Churchregisters"
      assert html =~ church_register.first_name
    end

    test "saves new church_register", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/churchregisters")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Church register")
               |> render_click()
               |> follow_redirect(conn, ~p"/churchregisters/new")

      assert render(form_live) =~ "New Church register"

      assert form_live
             |> form("#church_register-form", church_register: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#church_register-form", church_register: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/churchregisters")

      html = render(index_live)
      assert html =~ "Church register created successfully"
      assert html =~ "some first_name"
    end

    test "updates church_register in listing", %{conn: conn, church_register: church_register} do
      {:ok, index_live, _html} = live(conn, ~p"/churchregisters")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#churchregisters-#{church_register.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/churchregisters/#{church_register}/edit")

      assert render(form_live) =~ "Edit Church register"

      assert form_live
             |> form("#church_register-form", church_register: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#church_register-form", church_register: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/churchregisters")

      html = render(index_live)
      assert html =~ "Church register updated successfully"
      assert html =~ "some updated first_name"
    end

    test "deletes church_register in listing", %{conn: conn, church_register: church_register} do
      {:ok, index_live, _html} = live(conn, ~p"/churchregisters")

      assert index_live
             |> element("#churchregisters-#{church_register.id} a", "Delete")
             |> render_click()

      refute has_element?(index_live, "#churchregisters-#{church_register.id}")
    end
  end

  describe "Show" do
    setup [:create_church_register]

    test "displays church_register", %{conn: conn, church_register: church_register} do
      {:ok, _show_live, html} = live(conn, ~p"/churchregisters/#{church_register}")

      assert html =~ "Show Church register"
      assert html =~ church_register.first_name
    end

    test "updates church_register and returns to show", %{
      conn: conn,
      church_register: church_register
    } do
      {:ok, show_live, _html} = live(conn, ~p"/churchregisters/#{church_register}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(
                 conn,
                 ~p"/churchregisters/#{church_register}/edit?return_to=show"
               )

      assert render(form_live) =~ "Edit Church register"

      assert form_live
             |> form("#church_register-form", church_register: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#church_register-form", church_register: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/churchregisters/#{church_register}")

      html = render(show_live)
      assert html =~ "Church register updated successfully"
      assert html =~ "some updated first_name"
    end
  end
end
