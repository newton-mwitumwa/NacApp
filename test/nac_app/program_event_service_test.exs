defmodule NacApp.ProgramEventServiceTest do
  use NacApp.DataCase

  alias NacApp.ProgramEventService
  alias NacApp.ProgramEventService.ProgramEvent

  import NacApp.ProgramEventServiceFixtures

  test "creates and updates a program event" do
    assert {:ok, %ProgramEvent{} = event} =
             ProgramEventService.create_program_event(%{
               program_code: " sun-svc ",
               program_name: " Sunday Service ",
               created_by: 42,
               status: "D"
             })

    assert event.program_code == "SUN-SVC"
    assert event.program_name == "Sunday Service"

    assert {:ok, event} =
             ProgramEventService.update_program_event(event, %{program_name: "Divine Service"})

    assert event.program_name == "Divine Service"
  end

  test "program code must be unique" do
    event = program_event_fixture()

    assert {:error, changeset} =
             ProgramEventService.create_program_event(%{
               program_code: event.program_code,
               program_name: "Duplicate",
               created_by: 42,
               status: "D"
             })

    assert "has already been taken" in errors_on(changeset).program_code
  end

  test "activates, deactivates, and soft deletes a program event" do
    event = program_event_fixture()

    assert {:ok, event} = ProgramEventService.activate_program_event(event.id, 7)
    assert event.status == "A"
    assert event.updated_by == 7

    assert {:ok, event} = ProgramEventService.deactivate_program_event(event.id, 8)
    assert event.status == "D"

    assert {:ok, event} = ProgramEventService.soft_delete_program_event(event.id, 9)
    assert event.status == "DEL"
  end
end
