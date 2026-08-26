defmodule NacApp.TicketClassServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.TicketClassService` context.
  """

  @doc """
  Generate a ticket_class.
  """
  def ticket_class_fixture(attrs \\ %{}) do
    {:ok, ticket_class} =
      attrs
      |> Enum.into(%{
        class_name: "some class_name",
        created_by: 42,
        status: "some status",
        updated_by: 42
      })
      |> NacApp.TicketClassService.create_ticket_class()

    ticket_class
  end
end
