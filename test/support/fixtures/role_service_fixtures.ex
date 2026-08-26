defmodule NacApp.RoleServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.RoleService` context.
  """

  @doc """
  Generate a role.
  """
  def role_fixture(attrs \\ %{}) do
    {:ok, role} =
      attrs
      |> Enum.into(%{
        created_by: 42,
        is_stuff: "some is_stuff",
        rights: %{},
        role: "some role",
        role_name: "some role_name",
        status: "some status",
        updated_by: 42
      })
      |> NacApp.RoleService.create_role()

    role
  end
end
