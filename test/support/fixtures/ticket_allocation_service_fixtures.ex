defmodule NacApp.TicketAllocationServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.TicketAllocationService` context.
  """

  @doc """
  Generate a ticket_allocation.
  """
  def ticket_allocation_fixture(attrs \\ %{}) do
    {:ok, ticket_allocation} =
      attrs
      |> Enum.into(%{
        class_id: 42,
        created_by: 42,
        first_name: "some first_name",
        last_name: "some last_name",
        receipt_number: "some receipt_number",
        status: "some status",
        updated_by: 42
      })
      |> NacApp.TicketAllocationService.create_ticket_allocation()

    ticket_allocation
  end
end
