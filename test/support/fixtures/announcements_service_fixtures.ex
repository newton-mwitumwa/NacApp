defmodule NacApp.AnnouncementsServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.AnnouncementsService` context.
  """

  @doc """
  Generate a announcement.
  """
  def announcement_fixture(attrs \\ %{}) do
    {:ok, announcement} =
      attrs
      |> Enum.into(%{
        announcement: "some announcement",
        announcement_type: "some announcement_type",
        created_by: 42,
        date_and_time: ~N[2026-05-07 14:47:00],
        description: "some description",
        duration: "some duration",
        status: "some status",
        updated_by: 42,
        venue: "some venue"
      })
      |> NacApp.AnnouncementsService.create_announcement()

    announcement
  end
end
