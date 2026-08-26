defmodule NacAppWeb.RoleAccessTest do
  use ExUnit.Case, async: true

  alias NacAppWeb.RoleAccess

  test "region paths require region rights" do
    assert RoleAccess.permission_for_path("/region") == "view_region"
    assert RoleAccess.permission_for_path("/region/new") == "create_region"
    assert RoleAccess.permission_for_path("/region/12/view") == "view_region"
    assert RoleAccess.permission_for_path("/region/12/edit") == "update_region"
  end

  test "minister paths require minister rights" do
    assert RoleAccess.permission_for_path("/minister_manage") == "view_minister"
    assert RoleAccess.permission_for_path("/ministers") == "view_minister"
    assert RoleAccess.permission_for_path("/ministers/new") == "create_minister"
    assert RoleAccess.permission_for_path("/ministers/12/view") == "view_minister"
    assert RoleAccess.permission_for_path("/ministers/12/edit") == "update_minister"
    assert RoleAccess.permission_for_path("/apostles") == "view_minister"
    assert RoleAccess.permission_for_path("/apostles/new") == "create_minister"
  end

  test "region and minister events require their action rights" do
    assert RoleAccess.permission_for_event("save", "/region/new", :region_new) == "create_region"
    assert RoleAccess.permission_for_event("delete", "/region", :region) == "delete_region"

    assert RoleAccess.permission_for_event("save", "/ministers/new", :new) == "create_minister"
    assert RoleAccess.permission_for_event("deactivate", "/apostles", :index) == "update_minister"

    assert RoleAccess.permission_for_event("delete", "/minister_manage", :index) ==
             "delete_minister"
  end

  test "broad utility rights do not grant region or minister access" do
    role = %{
      status: "A",
      is_stuff: "false",
      rights: %{"view_any_utility" => "true", "create_any_utility" => "true"}
    }

    refute RoleAccess.role_can?(role, "view_region")
    refute RoleAccess.role_can?(role, "create_region")
    refute RoleAccess.role_can?(role, "view_minister")
    refute RoleAccess.role_can?(role, "create_minister")
  end

  test "specific rights grant region and minister access" do
    role = %{
      status: "A",
      is_stuff: "false",
      rights: %{"view_region" => "true", "view_minister" => "true"}
    }

    assert RoleAccess.role_can?(role, "view_region")
    assert RoleAccess.role_can?(role, "view_minister")
    refute RoleAccess.role_can?(role, "update_region")
    refute RoleAccess.role_can?(role, "update_minister")
  end

  test "yes grants access and no denies access" do
    role = %{
      status: "A",
      is_stuff: "no",
      rights: %{"view_region" => "yes", "view_minister" => "no"}
    }

    assert RoleAccess.role_can?(role, "view_region")
    refute RoleAccess.role_can?(role, "view_minister")
  end

  test "administrator role still requires explicit region and minister rights" do
    role = %{status: "A", is_stuff: "yes", rights: %{}}

    refute RoleAccess.role_can?(role, "view_region")
    refute RoleAccess.role_can?(role, "view_minister")
    assert RoleAccess.role_can?(role, "view_any_utility")
  end

  test "every managed table has dedicated CRUD rights" do
    tables = [
      {"/user", "user"},
      {"/roles", "user_role"},
      {"/apostlearea", "apostle_area"},
      {"/apostledistricts", "apostle_district"},
      {"/apostlesubdistricts", "apostle_sub_district"},
      {"/congregations", "congregation"},
      {"/minister_manage", "minister"},
      {"/region", "region"},
      {"/attendance_register", "attendance_register"},
      {"/apostle_area_register", "apostle_area_register"},
      {"/apostle_district_register", "apostle_district_register"},
      {"/apostle_congregation_register", "congregation_register"},
      {"/choirlevels", "choir_level"},
      {"/church_register", "church_register"},
      {"/orchestra_members", "orchestra_member"},
      {"/orchestra_instruments", "orchestra_instrument"},
      {"/choir_group_management", "choir_group"},
      {"/choir_leader_management", "choir_leader"},
      {"/ticket_class", "ticket_class"},
      {"/ticket_allocation", "ticket_allocation"},
      {"/announcements", "announcement"},
      {"/themes", "theme"},
      {"/program_events", "program_event"},
      {"/rehearsal_plans", "rehearsal_plan"},
      {"/history_settings", "history_entry"},
      {"/logs", "log"},
      {"/pdf_music_management", "pdf_music"},
      {"/audio_class_group", "audio_class_group"},
      {"/audio_music_management", "audio_music"},
      {"/feedback", "feedback"}
    ]

    for {path, key} <- tables do
      assert RoleAccess.permission_for_path(path) == "view_#{key}"
      assert RoleAccess.permission_for_path(path <> "/new") == "create_#{key}"
      assert RoleAccess.permission_for_path(path <> "/12/edit") == "update_#{key}"
      assert RoleAccess.permission_for_event("delete", path, :index) == "delete_#{key}"
    end
  end

  test "report paths require reports rights" do
    assert RoleAccess.permission_for_path("/choir_reports") == "reports"
    assert RoleAccess.permission_for_path("/music_pdf_reports") == "reports"
  end

  test "administrator roles require explicit rights for every managed table" do
    role = %{status: "A", is_stuff: "yes", rights: %{}}

    refute RoleAccess.role_can?(role, "view_church_register")
    refute RoleAccess.role_can?(role, "view_ticket_allocation")
    refute RoleAccess.role_can?(role, "view_announcement")
    refute RoleAccess.role_can?(role, "view_log")
  end

  test "administrator roles require explicit dashboard visibility rights" do
    role = %{status: "A", is_stuff: "yes", rights: %{}}

    refute RoleAccess.role_can?(role, "view_dashboard_totals")
    refute RoleAccess.role_can?(role, "view_dashboard_choir_analytics")
    refute RoleAccess.role_can?(role, "view_dashboard_ministers_table")
    refute RoleAccess.role_can?(role, "view_dashboard_search")
    refute RoleAccess.role_can?(role, "view_dashboard_notifications")
  end

  test "landing path selects the first page the user can view" do
    assert RoleAccess.landing_path(%{role_id: nil}) == "/#login"
  end
end
