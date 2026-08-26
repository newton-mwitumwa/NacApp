defmodule NacAppWeb.TicketClassLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.TicketClassService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Ticket class {@ticket_class.id}
        <:subtitle>This is a ticket_class record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/ticketclasses"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button
            variant="primary"
            navigate={~p"/ticketclasses/#{@ticket_class}/edit?return_to=show"}
          >
            <.icon name="hero-pencil-square" /> Edit ticket_class
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Class name">{@ticket_class.class_name}</:item>
        <:item title="Created by">{@ticket_class.created_by}</:item>
        <:item title="Updated by">{@ticket_class.updated_by}</:item>
        <:item title="Status">{@ticket_class.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Ticket class")
     |> assign(:ticket_class, TicketClassService.get_ticket_class!(id))}
  end
end
