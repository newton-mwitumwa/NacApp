defmodule NacApp.ApostleServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.ApostleService` context.
  """

  @doc """
  Generate a apostle.
  """
  def apostle_fixture(attrs \\ %{}) do
    {:ok, apostle} =
      attrs
      |> Enum.into(%{
        apostle_area_id: 42,
        apostle_first_name: "some apostle_first_name",
        apostle_last_name: "some apostle_last_name",
        apostle_man_number: "some apostle_man_number",
        created_by: 42,
        islead: true,
        mobile_number: "some mobile_number",
        status: "some status",
        updated_by: 42
      })
      |> NacApp.ApostleService.create_apostle()

    apostle
  end
end
