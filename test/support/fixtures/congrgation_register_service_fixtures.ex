defmodule NacApp.CongrgationRegisterServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.CongrgationRegisterService` context.
  """

  @doc """
  Generate a congrgation_register.
  """
  def congrgation_register_fixture(attrs \\ %{}) do
    {:ok, congrgation_register} =
      attrs
      |> Enum.into(%{
        choir_category: "some choir_category",
        choir_group: "some choir_group",
        choir_level_id: 42,
        congregation_id: 42,
        created_by: 42,
        first_name: "some first_name",
        last_name: "some last_name",
        member_number: "some member_number",
        mobile_number: "some mobile_number",
        status: "some status",
        updated_by: 42
      })
      |> NacApp.CongrgationRegisterService.create_congrgation_register()

    congrgation_register
  end
end
