defmodule NacAppWeb.ChoirGroupLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.ChoirGroupService
  alias NacApp.ChoirGroupService.ChoirGroup

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage choir_group records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="choir_group-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:group_name]} type="text" label="Group name" />
        <.input field={@form[:created_by]} type="number" label="Created by" />
        <.input field={@form[:updated_by]} type="number" label="Updated by" />
        <.input field={@form[:status]} type="text" label="Status" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Choir group</.button>
          <.button navigate={return_path(@return_to, @choir_group)}>Cancel</.button>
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
    choir_group = ChoirGroupService.get_choir_group!(id)

    socket
    |> assign(:page_title, "Edit Choir group")
    |> assign(:choir_group, choir_group)
    |> assign(:form, to_form(ChoirGroupService.change_choir_group(choir_group)))
  end

  defp apply_action(socket, :new, _params) do
    choir_group = %ChoirGroup{}

    socket
    |> assign(:page_title, "New Choir group")
    |> assign(:choir_group, choir_group)
    |> assign(:form, to_form(ChoirGroupService.change_choir_group(choir_group)))
  end

  @impl true
  def handle_event("validate", %{"choir_group" => choir_group_params}, socket) do
    changeset =
      ChoirGroupService.change_choir_group(socket.assigns.choir_group, choir_group_params)

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"choir_group" => choir_group_params}, socket) do
    save_choir_group(socket, socket.assigns.live_action, choir_group_params)
  end

  defp save_choir_group(socket, :edit, choir_group_params) do
    case ChoirGroupService.update_choir_group(socket.assigns.choir_group, choir_group_params) do
      {:ok, choir_group} ->
        {:noreply,
         socket
         |> put_flash(:info, "Choir group updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, choir_group))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_choir_group(socket, :new, choir_group_params) do
    case ChoirGroupService.create_choir_group(choir_group_params) do
      {:ok, choir_group} ->
        {:noreply,
         socket
         |> put_flash(:info, "Choir group created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, choir_group))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _choir_group), do: ~p"/choirgroups"
  defp return_path("show", choir_group), do: ~p"/choirgroups/#{choir_group}"
end
