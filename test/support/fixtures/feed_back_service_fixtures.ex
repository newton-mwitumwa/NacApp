defmodule NacApp.FeedBackServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.FeedBackService` context.
  """

  @doc """
  Generate a feed_back.
  """
  def feed_back_fixture(attrs \\ %{}) do
    {:ok, feed_back} =
      attrs
      |> Enum.into(%{
        created_by: 42,
        isagree: true,
        message: "some message",
        protection_value: "some protection_value",
        reporter_email: "some reporter_email",
        reporter_name: "some reporter_name",
        status: "some status",
        updated_by: 42
      })
      |> NacApp.FeedBackService.create_feed_back()

    feed_back
  end
end
