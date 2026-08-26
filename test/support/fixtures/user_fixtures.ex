defmodule NacApp.UserFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.User` context.
  """

  @doc """
  Generate a unique users email.
  """
  def unique_users_email, do: "some email#{System.unique_integer([:positive])}"

  @doc """
  Generate a users.
  """
  def users_fixture(attrs \\ %{}) do
    {:ok, users} =
      attrs
      |> Enum.into(%{
        church_area: 42,
        church_district: 42,
        church_sub_district: 42,
        congregation: 42,
        created_by: 42,
        email: unique_users_email(),
        first_name: "some first_name",
        login_attempts: 42,
        ministerial_position: 42,
        password: "Some@123",
        phone_number: 42,
        role_id: 42,
        role_name: "some role_name",
        second_name: "some second_name",
        status: "D",
        updated_by: 42
      })
      |> NacApp.User.create_users()

    users
  end
end
