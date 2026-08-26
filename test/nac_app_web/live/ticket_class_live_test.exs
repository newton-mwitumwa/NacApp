defmodule NacAppWeb.TicketClassLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.TicketClassServiceFixtures

  @create_attrs %{
    status: "some status",
    class_name: "some class_name",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    status: "some updated status",
    class_name: "some updated class_name",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{status: nil, class_name: nil, created_by: nil, updated_by: nil}
  defp create_ticket_class(_) do
    ticket_class = ticket_class_fixture()

    %{ticket_class: ticket_class}
  end

  describe "Index" do
    setup [:create_ticket_class]

    test "lists all ticketclasses", %{conn: conn, ticket_class: ticket_class} do
      {:ok, _index_live, html} = live(conn, ~p"/ticketclasses")

      assert html =~ "Listing Ticketclasses"
      assert html =~ ticket_class.class_name
    end

    test "saves new ticket_class", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/ticketclasses")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Ticket class")
               |> render_click()
               |> follow_redirect(conn, ~p"/ticketclasses/new")

      assert render(form_live) =~ "New Ticket class"

      assert form_live
             |> form("#ticket_class-form", ticket_class: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#ticket_class-form", ticket_class: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/ticketclasses")

      html = render(index_live)
      assert html =~ "Ticket class created successfully"
      assert html =~ "some class_name"
    end

    test "updates ticket_class in listing", %{conn: conn, ticket_class: ticket_class} do
      {:ok, index_live, _html} = live(conn, ~p"/ticketclasses")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#ticketclasses-#{ticket_class.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/ticketclasses/#{ticket_class}/edit")

      assert render(form_live) =~ "Edit Ticket class"

      assert form_live
             |> form("#ticket_class-form", ticket_class: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#ticket_class-form", ticket_class: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/ticketclasses")

      html = render(index_live)
      assert html =~ "Ticket class updated successfully"
      assert html =~ "some updated class_name"
    end

    test "deletes ticket_class in listing", %{conn: conn, ticket_class: ticket_class} do
      {:ok, index_live, _html} = live(conn, ~p"/ticketclasses")

      assert index_live
             |> element("#ticketclasses-#{ticket_class.id} a", "Delete")
             |> render_click()

      refute has_element?(index_live, "#ticketclasses-#{ticket_class.id}")
    end
  end

  describe "Show" do
    setup [:create_ticket_class]

    test "displays ticket_class", %{conn: conn, ticket_class: ticket_class} do
      {:ok, _show_live, html} = live(conn, ~p"/ticketclasses/#{ticket_class}")

      assert html =~ "Show Ticket class"
      assert html =~ ticket_class.class_name
    end

    test "updates ticket_class and returns to show", %{conn: conn, ticket_class: ticket_class} do
      {:ok, show_live, _html} = live(conn, ~p"/ticketclasses/#{ticket_class}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/ticketclasses/#{ticket_class}/edit?return_to=show")

      assert render(form_live) =~ "Edit Ticket class"

      assert form_live
             |> form("#ticket_class-form", ticket_class: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#ticket_class-form", ticket_class: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/ticketclasses/#{ticket_class}")

      html = render(show_live)
      assert html =~ "Ticket class updated successfully"
      assert html =~ "some updated class_name"
    end
  end
end
