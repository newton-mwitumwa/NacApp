defmodule NacAppWeb.TicketAllocationLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.TicketAllocationService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Ticket allocation {@ticket_allocation.id}
        <:subtitle>This is a ticket_allocation record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/ticketallocation"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button
            variant="primary"
            navigate={~p"/ticketallocation/#{@ticket_allocation}/edit?return_to=show"}
          >
            <.icon name="hero-pencil-square" /> Edit ticket_allocation
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Class">{@ticket_allocation.class_id}</:item>
        <:item title="Receipt number">{@ticket_allocation.receipt_number}</:item>
        <:item title="First name">{@ticket_allocation.first_name}</:item>
        <:item title="Last name">{@ticket_allocation.last_name}</:item>
        <:item title="Created by">{@ticket_allocation.created_by}</:item>
        <:item title="Updated by">{@ticket_allocation.updated_by}</:item>
        <:item title="Status">{@ticket_allocation.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Ticket allocation")
     |> assign(:ticket_allocation, TicketAllocationService.get_ticket_allocation!(id))}
  end
end
