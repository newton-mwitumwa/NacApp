defmodule NacApp.TicketAllocationServiceTest do
  use NacApp.DataCase

  alias NacApp.TicketAllocationService

  describe "ticketallocation" do
    alias NacApp.TicketAllocationService.TicketAllocation

    import NacApp.TicketAllocationServiceFixtures

    @invalid_attrs %{
      status: nil,
      class_id: nil,
      receipt_number: nil,
      first_name: nil,
      last_name: nil,
      created_by: nil,
      updated_by: nil
    }

    test "list_ticketallocation/0 returns all ticketallocation" do
      ticket_allocation = ticket_allocation_fixture()
      assert TicketAllocationService.list_ticketallocation() == [ticket_allocation]
    end

    test "get_ticket_allocation!/1 returns the ticket_allocation with given id" do
      ticket_allocation = ticket_allocation_fixture()

      assert TicketAllocationService.get_ticket_allocation!(ticket_allocation.id) ==
               ticket_allocation
    end

    test "create_ticket_allocation/1 with valid data creates a ticket_allocation" do
      valid_attrs = %{
        status: "some status",
        class_id: 42,
        receipt_number: "some receipt_number",
        first_name: "some first_name",
        last_name: "some last_name",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %TicketAllocation{} = ticket_allocation} =
               TicketAllocationService.create_ticket_allocation(valid_attrs)

      assert ticket_allocation.status == "some status"
      assert ticket_allocation.class_id == 42
      assert ticket_allocation.receipt_number == "some receipt_number"
      assert ticket_allocation.first_name == "some first_name"
      assert ticket_allocation.last_name == "some last_name"
      assert ticket_allocation.created_by == 42
      assert ticket_allocation.updated_by == 42
    end

    test "create_ticket_allocation/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} =
               TicketAllocationService.create_ticket_allocation(@invalid_attrs)
    end

    test "update_ticket_allocation/2 with valid data updates the ticket_allocation" do
      ticket_allocation = ticket_allocation_fixture()

      update_attrs = %{
        status: "some updated status",
        class_id: 43,
        receipt_number: "some updated receipt_number",
        first_name: "some updated first_name",
        last_name: "some updated last_name",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %TicketAllocation{} = ticket_allocation} =
               TicketAllocationService.update_ticket_allocation(ticket_allocation, update_attrs)

      assert ticket_allocation.status == "some updated status"
      assert ticket_allocation.class_id == 43
      assert ticket_allocation.receipt_number == "some updated receipt_number"
      assert ticket_allocation.first_name == "some updated first_name"
      assert ticket_allocation.last_name == "some updated last_name"
      assert ticket_allocation.created_by == 43
      assert ticket_allocation.updated_by == 43
    end

    test "update_ticket_allocation/2 with invalid data returns error changeset" do
      ticket_allocation = ticket_allocation_fixture()

      assert {:error, %Ecto.Changeset{}} =
               TicketAllocationService.update_ticket_allocation(ticket_allocation, @invalid_attrs)

      assert ticket_allocation ==
               TicketAllocationService.get_ticket_allocation!(ticket_allocation.id)
    end

    test "delete_ticket_allocation/1 deletes the ticket_allocation" do
      ticket_allocation = ticket_allocation_fixture()

      assert {:ok, %TicketAllocation{}} =
               TicketAllocationService.delete_ticket_allocation(ticket_allocation)

      assert_raise Ecto.NoResultsError, fn ->
        TicketAllocationService.get_ticket_allocation!(ticket_allocation.id)
      end
    end

    test "change_ticket_allocation/1 returns a ticket_allocation changeset" do
      ticket_allocation = ticket_allocation_fixture()

      assert %Ecto.Changeset{} =
               TicketAllocationService.change_ticket_allocation(ticket_allocation)
    end
  end
end
