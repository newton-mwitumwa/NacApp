defmodule NacApp.ApostledistrictServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.ApostledistrictService` context.
  """

  @doc """
  Generate a apostle_district.
  """
  def apostle_district_fixture(attrs \\ %{}) do
    {:ok, apostle_district} =
      attrs
      |> Enum.into(%{
        apostlearea_id: 42,
        apostledistrict_name: "some apostledistrict_name",
        created_by: 42,
        status: "D",
        updated_by: 42
      })
      |> NacApp.ApostledistrictService.create_apostle_district()

    apostle_district
  end
end
