defmodule NacApp.CongregationServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.CongregationService` context.
  """

  @doc """
  Generate a congregation.
  """
  def congregation_fixture(attrs \\ %{}) do
    {:ok, congregation} =
      attrs
      |> Enum.into(%{
        congrgation_name: "some congrgation_name",
        created_by: 42,
        status: "some status",
        subdistrict_id: 42,
        updated_by: 42
      })
      |> NacApp.CongregationService.create_congregation()

    congregation
  end
end
