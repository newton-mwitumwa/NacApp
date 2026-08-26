defmodule NacAppWeb.ChoirLeaderLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.ChoirLeaderService
  alias NacApp.ChoirLeaderService.ChoirLeader

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage choir_leader records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="choir_leader-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:choir_group_id]} type="number" label="Choir group" />
        <.input field={@form[:apostle_area_id]} type="number" label="Apostle area" />
        <.input field={@form[:apostle_district_id]} type="number" label="Apostle district" />
        <.input field={@form[:congrgation_id]} type="number" label="Congrgation" />
        <.input field={@form[:first_name]} type="text" label="First name" />
        <.input field={@form[:last_name]} type="text" label="Last name" />
        <.input field={@form[:position]} type="text" label="Position" />
        <.input field={@form[:created_by]} type="number" label="Created by" />
        <.input field={@form[:updated_by]} type="number" label="Updated by" />
        <.input field={@form[:status]} type="text" label="Status" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Choir leader</.button>
          <.button navigate={return_path(@return_to, @choir_leader)}>Cancel</.button>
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
    choir_leader = ChoirLeaderService.get_choir_leader!(id)

    socket
    |> assign(:page_title, "Edit Choir leader")
    |> assign(:choir_leader, choir_leader)
    |> assign(:form, to_form(ChoirLeaderService.change_choir_leader(choir_leader)))
  end

  defp apply_action(socket, :new, _params) do
    choir_leader = %ChoirLeader{}

    socket
    |> assign(:page_title, "New Choir leader")
    |> assign(:choir_leader, choir_leader)
    |> assign(:form, to_form(ChoirLeaderService.change_choir_leader(choir_leader)))
  end

  @impl true
  def handle_event("validate", %{"choir_leader" => choir_leader_params}, socket) do
    changeset =
      ChoirLeaderService.change_choir_leader(socket.assigns.choir_leader, choir_leader_params)

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"choir_leader" => choir_leader_params}, socket) do
    save_choir_leader(socket, socket.assigns.live_action, choir_leader_params)
  end

  defp save_choir_leader(socket, :edit, choir_leader_params) do
    case ChoirLeaderService.update_choir_leader(socket.assigns.choir_leader, choir_leader_params) do
      {:ok, choir_leader} ->
        {:noreply,
         socket
         |> put_flash(:info, "Choir leader updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, choir_leader))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_choir_leader(socket, :new, choir_leader_params) do
    case ChoirLeaderService.create_choir_leader(choir_leader_params) do
      {:ok, choir_leader} ->
        {:noreply,
         socket
         |> put_flash(:info, "Choir leader created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, choir_leader))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _choir_leader), do: ~p"/choirleaders"
  defp return_path("show", choir_leader), do: ~p"/choirleaders/#{choir_leader}"
end
