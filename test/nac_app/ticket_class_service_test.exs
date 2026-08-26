defmodule NacApp.TicketClassServiceTest do
  use NacApp.DataCase

  alias NacApp.TicketClassService

  describe "ticketclasses" do
    alias NacApp.TicketClassService.TicketClass

    import NacApp.TicketClassServiceFixtures

    @invalid_attrs %{status: nil, class_name: nil, created_by: nil, updated_by: nil}

    test "list_ticketclasses/0 returns all ticketclasses" do
      ticket_class = ticket_class_fixture()
      assert TicketClassService.list_ticketclasses() == [ticket_class]
    end

    test "get_ticket_class!/1 returns the ticket_class with given id" do
      ticket_class = ticket_class_fixture()
      assert TicketClassService.get_ticket_class!(ticket_class.id) == ticket_class
    end

    test "create_ticket_class/1 with valid data creates a ticket_class" do
      valid_attrs = %{
        status: "some status",
        class_name: "some class_name",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %TicketClass{} = ticket_class} =
               TicketClassService.create_ticket_class(valid_attrs)

      assert ticket_class.status == "some status"
      assert ticket_class.class_name == "some class_name"
      assert ticket_class.created_by == 42
      assert ticket_class.updated_by == 42
    end

    test "create_ticket_class/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = TicketClassService.create_ticket_class(@invalid_attrs)
    end

    test "update_ticket_class/2 with valid data updates the ticket_class" do
      ticket_class = ticket_class_fixture()

      update_attrs = %{
        status: "some updated status",
        class_name: "some updated class_name",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %TicketClass{} = ticket_class} =
               TicketClassService.update_ticket_class(ticket_class, update_attrs)

      assert ticket_class.status == "some updated status"
      assert ticket_class.class_name == "some updated class_name"
      assert ticket_class.created_by == 43
      assert ticket_class.updated_by == 43
    end

    test "update_ticket_class/2 with invalid data returns error changeset" do
      ticket_class = ticket_class_fixture()

      assert {:error, %Ecto.Changeset{}} =
               TicketClassService.update_ticket_class(ticket_class, @invalid_attrs)

      assert ticket_class == TicketClassService.get_ticket_class!(ticket_class.id)
    end

    test "delete_ticket_class/1 deletes the ticket_class" do
      ticket_class = ticket_class_fixture()
      assert {:ok, %TicketClass{}} = TicketClassService.delete_ticket_class(ticket_class)

      assert_raise Ecto.NoResultsError, fn ->
        TicketClassService.get_ticket_class!(ticket_class.id)
      end
    end

    test "change_ticket_class/1 returns a ticket_class changeset" do
      ticket_class = ticket_class_fixture()
      assert %Ecto.Changeset{} = TicketClassService.change_ticket_class(ticket_class)
    end
  end
end
