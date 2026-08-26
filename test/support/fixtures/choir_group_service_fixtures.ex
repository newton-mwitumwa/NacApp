defmodule NacApp.ChoirGroupServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.ChoirGroupService` context.
  """

  @doc """
  Generate a choir_group.
  """
  def choir_group_fixture(attrs \\ %{}) do
    {:ok, choir_group} =
      attrs
      |> Enum.into(%{
        created_by: 42,
        group_name: "some group_name",
        status: "some status",
        updated_by: 42
      })
      |> NacApp.ChoirGroupService.create_choir_group()

    choir_group
  end
end
