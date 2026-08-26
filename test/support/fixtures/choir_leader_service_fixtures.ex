defmodule NacApp.ChoirLeaderServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.ChoirLeaderService` context.
  """

  @doc """
  Generate a choir_leader.
  """
  def choir_leader_fixture(attrs \\ %{}) do
    {:ok, choir_leader} =
      attrs
      |> Enum.into(%{
        apostle_area_id: 42,
        apostle_district_id: 42,
        choir_group_id: 42,
        congrgation_id: 42,
        created_by: 42,
        first_name: "some first_name",
        last_name: "some last_name",
        position: "some position",
        status: "some status",
        updated_by: 42
      })
      |> NacApp.ChoirLeaderService.create_choir_leader()

    choir_leader
  end
end
