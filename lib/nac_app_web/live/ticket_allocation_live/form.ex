defmodule NacAppWeb.TicketAllocationLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.TicketAllocationService
  alias NacApp.TicketAllocationService.TicketAllocation

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage ticket_allocation records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="ticket_allocation-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:class_id]} type="number" label="Class" />
        <.input field={@form[:receipt_number]} type="text" label="Receipt number" />
        <.input field={@form[:first_name]} type="text" label="First name" />
        <.input field={@form[:last_name]} type="text" label="Last name" />
        <.input field={@form[:created_by]} type="number" label="Created by" />
        <.input field={@form[:updated_by]} type="number" label="Updated by" />
        <.input field={@form[:status]} type="text" label="Status" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Ticket allocation</.button>
          <.button navigate={return_path(@return_to, @ticket_allocation)}>Cancel</.button>
        </footer>
      </.form>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> assign(:return_to, return_to(params["return_to"]))
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    ticket_allocation = TicketAllocationService.get_ticket_allocation!(id)

    socket
    |> assign(:page_title, "Edit Ticket allocation")
    |> assign(:ticket_allocation, ticket_allocation)
    |> assign(:form, to_form(TicketAllocationService.change_ticket_allocation(ticket_allocation)))
  end

  defp apply_action(socket, :new, _params) do
    ticket_allocation = %TicketAllocation{}

    socket
    |> assign(:page_title, "New Ticket allocation")
    |> assign(:ticket_allocation, ticket_allocation)
    |> assign(:form, to_form(TicketAllocationService.change_ticket_allocation(ticket_allocation)))
  end

  @impl true
  def handle_event("validate", %{"ticket_allocation" => ticket_allocation_params}, socket) do
    changeset =
      TicketAllocationService.change_ticket_allocation(
        socket.assigns.ticket_allocation,
        ticket_allocation_params
      )

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"ticket_allocation" => ticket_allocation_params}, socket) do
    save_ticket_allocation(socket, socket.assigns.live_action, ticket_allocation_params)
  end

  defp save_ticket_allocation(socket, :edit, ticket_allocation_params) do
    case TicketAllocationService.update_ticket_allocation(
           socket.assigns.ticket_allocation,
           ticket_allocation_params
         ) do
      {:ok, ticket_allocation} ->
        {:noreply,
         socket
         |> put_flash(:info, "Ticket allocation updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, ticket_allocation))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_ticket_allocation(socket, :new, ticket_allocation_params) do
    case TicketAllocationService.create_ticket_allocation(ticket_allocation_params) do
      {:ok, ticket_allocation} ->
        {:noreply,
         socket
         |> put_flash(:info, "Ticket allocation created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, ticket_allocation))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _ticket_allocation), do: ~p"/ticketallocation"
  defp return_path("show", ticket_allocation), do: ~p"/ticketallocation/#{ticket_allocation}"
end
