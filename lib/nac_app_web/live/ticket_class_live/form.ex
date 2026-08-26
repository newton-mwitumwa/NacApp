defmodule NacAppWeb.TicketClassLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.TicketClassService
  alias NacApp.TicketClassService.TicketClass

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage ticket_class records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="ticket_class-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:class_name]} type="text" label="Class name" />
        <.input field={@form[:created_by]} type="number" label="Created by" />
        <.input field={@form[:updated_by]} type="number" label="Updated by" />
        <.input field={@form[:status]} type="text" label="Status" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Ticket class</.button>
          <.button navigate={return_path(@return_to, @ticket_class)}>Cancel</.button>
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
    ticket_class = TicketClassService.get_ticket_class!(id)

    socket
    |> assign(:page_title, "Edit Ticket class")
    |> assign(:ticket_class, ticket_class)
    |> assign(:form, to_form(TicketClassService.change_ticket_class(ticket_class)))
  end

  defp apply_action(socket, :new, _params) do
    ticket_class = %TicketClass{}

    socket
    |> assign(:page_title, "New Ticket class")
    |> assign(:ticket_class, ticket_class)
    |> assign(:form, to_form(TicketClassService.change_ticket_class(ticket_class)))
  end

  @impl true
  def handle_event("validate", %{"ticket_class" => ticket_class_params}, socket) do
    changeset =
      TicketClassService.change_ticket_class(socket.assigns.ticket_class, ticket_class_params)

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"ticket_class" => ticket_class_params}, socket) do
    save_ticket_class(socket, socket.assigns.live_action, ticket_class_params)
  end

  defp save_ticket_class(socket, :edit, ticket_class_params) do
    case TicketClassService.update_ticket_class(socket.assigns.ticket_class, ticket_class_params) do
      {:ok, ticket_class} ->
        {:noreply,
         socket
         |> put_flash(:info, "Ticket class updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, ticket_class))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_ticket_class(socket, :new, ticket_class_params) do
    case TicketClassService.create_ticket_class(ticket_class_params) do
      {:ok, ticket_class} ->
        {:noreply,
         socket
         |> put_flash(:info, "Ticket class created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, ticket_class))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _ticket_class), do: ~p"/ticketclasses"
  defp return_path("show", ticket_class), do: ~p"/ticketclasses/#{ticket_class}"
end
