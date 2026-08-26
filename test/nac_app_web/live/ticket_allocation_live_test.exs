defmodule NacAppWeb.TicketAllocationLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.TicketAllocationServiceFixtures

  @create_attrs %{
    status: "some status",
    class_id: 42,
    receipt_number: "some receipt_number",
    first_name: "some first_name",
    last_name: "some last_name",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    status: "some updated status",
    class_id: 43,
    receipt_number: "some updated receipt_number",
    first_name: "some updated first_name",
    last_name: "some updated last_name",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{
    status: nil,
    class_id: nil,
    receipt_number: nil,
    first_name: nil,
    last_name: nil,
    created_by: nil,
    updated_by: nil
  }
  defp create_ticket_allocation(_) do
    ticket_allocation = ticket_allocation_fixture()

    %{ticket_allocation: ticket_allocation}
  end

  describe "Index" do
    setup [:create_ticket_allocation]

    test "lists all ticketallocation", %{conn: conn, ticket_allocation: ticket_allocation} do
      {:ok, _index_live, html} = live(conn, ~p"/ticketallocation")

      assert html =~ "Listing Ticketallocation"
      assert html =~ ticket_allocation.receipt_number
    end

    test "saves new ticket_allocation", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/ticketallocation")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Ticket allocation")
               |> render_click()
               |> follow_redirect(conn, ~p"/ticketallocation/new")

      assert render(form_live) =~ "New Ticket allocation"

      assert form_live
             |> form("#ticket_allocation-form", ticket_allocation: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#ticket_allocation-form", ticket_allocation: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/ticketallocation")

      html = render(index_live)
      assert html =~ "Ticket allocation created successfully"
      assert html =~ "some receipt_number"
    end

    test "updates ticket_allocation in listing", %{
      conn: conn,
      ticket_allocation: ticket_allocation
    } do
      {:ok, index_live, _html} = live(conn, ~p"/ticketallocation")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#ticketallocation-#{ticket_allocation.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/ticketallocation/#{ticket_allocation}/edit")

      assert render(form_live) =~ "Edit Ticket allocation"

      assert form_live
             |> form("#ticket_allocation-form", ticket_allocation: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#ticket_allocation-form", ticket_allocation: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/ticketallocation")

      html = render(index_live)
      assert html =~ "Ticket allocation updated successfully"
      assert html =~ "some updated receipt_number"
    end

    test "deletes ticket_allocation in listing", %{
      conn: conn,
      ticket_allocation: ticket_allocation
    } do
      {:ok, index_live, _html} = live(conn, ~p"/ticketallocation")

      assert index_live
             |> element("#ticketallocation-#{ticket_allocation.id} a", "Delete")
             |> render_click()

      refute has_element?(index_live, "#ticketallocation-#{ticket_allocation.id}")
    end
  end

  describe "Show" do
    setup [:create_ticket_allocation]

    test "displays ticket_allocation", %{conn: conn, ticket_allocation: ticket_allocation} do
      {:ok, _show_live, html} = live(conn, ~p"/ticketallocation/#{ticket_allocation}")

      assert html =~ "Show Ticket allocation"
      assert html =~ ticket_allocation.receipt_number
    end

    test "updates ticket_allocation and returns to show", %{
      conn: conn,
      ticket_allocation: ticket_allocation
    } do
      {:ok, show_live, _html} = live(conn, ~p"/ticketallocation/#{ticket_allocation}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(
                 conn,
                 ~p"/ticketallocation/#{ticket_allocation}/edit?return_to=show"
               )

      assert render(form_live) =~ "Edit Ticket allocation"

      assert form_live
             |> form("#ticket_allocation-form", ticket_allocation: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#ticket_allocation-form", ticket_allocation: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/ticketallocation/#{ticket_allocation}")

      html = render(show_live)
      assert html =~ "Ticket allocation updated successfully"
      assert html =~ "some updated receipt_number"
    end
  end
end
