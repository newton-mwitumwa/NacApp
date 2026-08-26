defmodule NacApp.LogsServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.LogsService` context.
  """

  @doc """
  Generate a log.
  """
  def log_fixture(attrs \\ %{}) do
    {:ok, log} =
      attrs
      |> Enum.into(%{
        activity: "some activity",
        description: "some description",
        ip_address: "some ip_address",
        os_type: "some os_type",
        user_id: "some user_id"
      })
      |> NacApp.LogsService.create_log()

    log
  end
end
