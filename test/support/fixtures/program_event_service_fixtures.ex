defmodule NacApp.ProgramEventServiceFixtures do
  def program_event_fixture(attrs \\ %{}) do
    sequence = System.unique_integer([:positive])

    {:ok, program_event} =
      attrs
      |> Enum.into(%{
        program_code: "EVENT-#{sequence}",
        program_name: "Program Event #{sequence}",
        created_by: 42,
        updated_by: 42,
        status: "D"
      })
      |> NacApp.ProgramEventService.create_program_event()

    program_event
  end
end
