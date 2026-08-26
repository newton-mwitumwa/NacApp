defmodule NacAppWeb.ChoirLevelLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.ChoirLevelRegisterService
  alias NacApp.ChoirLevelRegisterService.ChoirLevel

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage choir_level records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="choir_level-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:level_name]} type="text" label="Level name" />
        <.input field={@form[:created_by]} type="number" label="Created by" />
        <.input field={@form[:updated_by]} type="number" label="Updated by" />
        <.input field={@form[:status]} type="text" label="Status" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Choir level</.button>
          <.button navigate={return_path(@return_to, @choir_level)}>Cancel</.button>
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
    choir_level = ChoirLevelRegisterService.get_choir_level!(id)

    socket
    |> assign(:page_title, "Edit Choir level")
    |> assign(:choir_level, choir_level)
    |> assign(:form, to_form(ChoirLevelRegisterService.change_choir_level(choir_level)))
  end

  defp apply_action(socket, :new, _params) do
    choir_level = %ChoirLevel{}

    socket
    |> assign(:page_title, "New Choir level")
    |> assign(:choir_level, choir_level)
    |> assign(:form, to_form(ChoirLevelRegisterService.change_choir_level(choir_level)))
  end

  @impl true
  def handle_event("validate", %{"choir_level" => choir_level_params}, socket) do
    changeset =
      ChoirLevelRegisterService.change_choir_level(socket.assigns.choir_level, choir_level_params)

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"choir_level" => choir_level_params}, socket) do
    save_choir_level(socket, socket.assigns.live_action, choir_level_params)
  end

  defp save_choir_level(socket, :edit, choir_level_params) do
    case ChoirLevelRegisterService.update_choir_level(
           socket.assigns.choir_level,
           choir_level_params
         ) do
      {:ok, choir_level} ->
        {:noreply,
         socket
         |> put_flash(:info, "Choir level updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, choir_level))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_choir_level(socket, :new, choir_level_params) do
    case ChoirLevelRegisterService.create_choir_level(choir_level_params) do
      {:ok, choir_level} ->
        {:noreply,
         socket
         |> put_flash(:info, "Choir level created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, choir_level))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _choir_level), do: ~p"/choirlevels"
  defp return_path("show", choir_level), do: ~p"/choirlevels/#{choir_level}"
end
