defmodule NacApp.ApostleSubdistrictServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.ApostleSubdistrictService` context.
  """

  @doc """
  Generate a apostle_sub_district.
  """
  def apostle_sub_district_fixture(attrs \\ %{}) do
    {:ok, apostle_sub_district} =
      attrs
      |> Enum.into(%{
        created_by: 42,
        district_id: 42,
        status: "some status",
        subdistrict_name: "some subdistrict_name",
        updated_by: 42
      })
      |> NacApp.ApostleSubdistrictService.create_apostle_sub_district()

    apostle_sub_district
  end
end
