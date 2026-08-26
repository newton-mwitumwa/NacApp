defmodule NacApp.ChurchRegisterServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.ChurchRegisterService` context.
  """

  @doc """
  Generate a church_register.
  """
  def church_register_fixture(attrs \\ %{}) do
    {:ok, church_register} =
      attrs
      |> Enum.into(%{
        apostle_area_id: 42,
        apostle_district_id: 42,
        baptised_by: "some baptised_by",
        congregation_id: 42,
        created_by: 42,
        date_of_baptism: ~D[2026-05-06],
        date_of_birth: ~D[2026-05-06],
        first_name: "some first_name",
        holy_sealing_date: ~D[2026-05-06],
        last_name: "some last_name",
        member_number: "some member_number",
        sealed_by: "some sealed_by",
        status: "some status",
        updated_by: 42
      })
      |> NacApp.ChurchRegisterService.create_church_register()

    church_register
  end
end
