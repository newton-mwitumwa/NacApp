defmodule NacApp.AttendanceRegisterServiceTest do
  use NacApp.DataCase

  alias NacApp.AttendanceRegisterService
  alias NacApp.AttendanceRegisterService.AttendanceRegister

  import NacApp.CongrgationRegisterServiceFixtures
  import NacApp.ProgramEventServiceFixtures

  describe "attendance_registers" do
    test "upsert_attendance_register/1 creates then updates by member and practice date" do
      member = congrgation_register_fixture()
      program_event = program_event_fixture(status: "A")

      attrs = %{
        "congrgation_register_id" => Integer.to_string(member.id),
        "program_event_id" => program_event.id,
        "practice_date" => "2026-05-13",
        "attendance_status" => "present",
        "created_by" => 42,
        "updated_by" => 42,
        "status" => "A"
      }

      assert {:ok, %AttendanceRegister{} = attendance} =
               AttendanceRegisterService.upsert_attendance_register(attrs)

      update_attrs =
        attrs
        |> Map.put("attendance_status", "missed")
        |> Map.put("missed_reason", "Sick")
        |> Map.put("updated_by", 43)

      assert {:ok, %AttendanceRegister{} = updated_attendance} =
               AttendanceRegisterService.upsert_attendance_register(update_attrs)

      assert updated_attendance.id == attendance.id
      assert updated_attendance.attendance_status == "missed"
      assert updated_attendance.missed_reason == "Sick"
      assert updated_attendance.created_by == 42
      assert updated_attendance.updated_by == 43
      assert AttendanceRegisterService.list_attendance_registers() |> length() == 1
    end

    test "upsert_attendance_register/1 keeps separate records per choir level" do
      member = congrgation_register_fixture()
      program_event = program_event_fixture(status: "A")

      region_attrs = %{
        "congrgation_register_id" => Integer.to_string(member.id),
        "program_event_id" => program_event.id,
        "practice_date" => "2026-05-13",
        "attendance_status" => "present",
        "register_scope" => "choir_level:1",
        "choir_level_id" => 1,
        "region_id" => 1,
        "created_by" => 42,
        "updated_by" => 42,
        "status" => "A"
      }

      area_attrs =
        region_attrs
        |> Map.put("register_scope", "choir_level:2")
        |> Map.put("choir_level_id", 2)
        |> Map.delete("region_id")
        |> Map.put("area_id", 2)

      assert {:ok, %AttendanceRegister{} = region_attendance} =
               AttendanceRegisterService.upsert_attendance_register(region_attrs)

      assert {:ok, %AttendanceRegister{} = area_attendance} =
               AttendanceRegisterService.upsert_attendance_register(area_attrs)

      assert region_attendance.id != area_attendance.id
      assert region_attendance.choir_level_id == 1
      assert area_attendance.choir_level_id == 2
      assert AttendanceRegisterService.list_attendance_registers() |> length() == 2
    end

    test "upsert_attendance_register/1 keeps separate records per program event" do
      member = congrgation_register_fixture()
      first_program = program_event_fixture(status: "A")
      second_program = program_event_fixture(status: "A")

      attrs = %{
        "congrgation_register_id" => member.id,
        "program_event_id" => first_program.id,
        "practice_date" => "2026-05-13",
        "attendance_status" => "present",
        "created_by" => 42,
        "updated_by" => 42,
        "status" => "A"
      }

      assert {:ok, %AttendanceRegister{} = first_attendance} =
               AttendanceRegisterService.upsert_attendance_register(attrs)

      assert {:ok, %AttendanceRegister{} = second_attendance} =
               attrs
               |> Map.put("program_event_id", second_program.id)
               |> AttendanceRegisterService.upsert_attendance_register()

      assert first_attendance.id != second_attendance.id
      assert first_attendance.program_event_id == first_program.id
      assert second_attendance.program_event_id == second_program.id
    end
  end
end
