defmodule NacApp.MinisterServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.MinisterService` context.
  """

  @doc """
  Generate a minister.
  """
  def minister_fixture(attrs \\ %{}) do
    {:ok, minister} =
      attrs
      |> Enum.into(%{
        created_by: 42,
        ministry_name: "some ministry_name",
        status: "some status",
        updated_by: 42
      })
      |> NacApp.MinisterService.create_minister()

    minister
  end
end
