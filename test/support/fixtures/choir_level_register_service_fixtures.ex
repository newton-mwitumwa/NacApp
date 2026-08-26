defmodule NacApp.ChoirLevelRegisterServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.ChoirLevelRegisterService` context.
  """

  @doc """
  Generate a choir_level.
  """
  def choir_level_fixture(attrs \\ %{}) do
    {:ok, choir_level} =
      attrs
      |> Enum.into(%{
        created_by: 42,
        level_name: "some level_name",
        status: "some status",
        updated_by: 42
      })
      |> NacApp.ChoirLevelRegisterService.create_choir_level()

    choir_level
  end
end
