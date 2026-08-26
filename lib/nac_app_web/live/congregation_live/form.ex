defmodule NacAppWeb.CongregationLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.CongregationService
  alias NacApp.CongregationService.Congregation

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage congregation records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="congregation-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:subdistrict_id]} type="number" label="Subdistrict" />
        <.input field={@form[:congrgation_name]} type="text" label="Congrgation name" />
        <.input field={@form[:created_by]} type="number" label="Created by" />
        <.input field={@form[:updated_by]} type="number" label="Updated by" />
        <.input field={@form[:status]} type="text" label="Status" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Congregation</.button>
          <.button navigate={return_path(@return_to, @congregation)}>Cancel</.button>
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
    congregation = CongregationService.get_congregation!(id)

    socket
    |> assign(:page_title, "Edit Congregation")
    |> assign(:congregation, congregation)
    |> assign(:form, to_form(CongregationService.change_congregation(congregation)))
  end

  defp apply_action(socket, :new, _params) do
    congregation = %Congregation{}

    socket
    |> assign(:page_title, "New Congregation")
    |> assign(:congregation, congregation)
    |> assign(:form, to_form(CongregationService.change_congregation(congregation)))
  end

  @impl true
  def handle_event("validate", %{"congregation" => congregation_params}, socket) do
    changeset =
      CongregationService.change_congregation(socket.assigns.congregation, congregation_params)

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"congregation" => congregation_params}, socket) do
    save_congregation(socket, socket.assigns.live_action, congregation_params)
  end

  defp save_congregation(socket, :edit, congregation_params) do
    case CongregationService.update_congregation(socket.assigns.congregation, congregation_params) do
      {:ok, congregation} ->
        {:noreply,
         socket
         |> put_flash(:info, "Congregation updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, congregation))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_congregation(socket, :new, congregation_params) do
    case CongregationService.create_congregation(congregation_params) do
      {:ok, congregation} ->
        {:noreply,
         socket
         |> put_flash(:info, "Congregation created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, congregation))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _congregation), do: ~p"/congregations"
  defp return_path("show", congregation), do: ~p"/congregations/#{congregation}"
end
