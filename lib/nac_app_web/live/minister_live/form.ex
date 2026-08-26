defmodule NacAppWeb.MinisterLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.MinisterService
  alias NacApp.MinisterService.Minister

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage minister records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="minister-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:ministry_name]} type="text" label="Ministry name" />
        <.input field={@form[:created_by]} type="number" label="Created by" />
        <.input field={@form[:updated_by]} type="number" label="Updated by" />
        <.input field={@form[:status]} type="text" label="Status" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Minister</.button>
          <.button navigate={return_path(@return_to, @minister)}>Cancel</.button>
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
    minister = MinisterService.get_minister!(id)

    socket
    |> assign(:page_title, "Edit Minister")
    |> assign(:minister, minister)
    |> assign(:form, to_form(MinisterService.change_minister(minister)))
  end

  defp apply_action(socket, :new, _params) do
    minister = %Minister{}

    socket
    |> assign(:page_title, "New Minister")
    |> assign(:minister, minister)
    |> assign(:form, to_form(MinisterService.change_minister(minister)))
  end

  @impl true
  def handle_event("validate", %{"minister" => minister_params}, socket) do
    changeset = MinisterService.change_minister(socket.assigns.minister, minister_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"minister" => minister_params}, socket) do
    save_minister(socket, socket.assigns.live_action, minister_params)
  end

  defp save_minister(socket, :edit, minister_params) do
    case MinisterService.update_minister(socket.assigns.minister, minister_params) do
      {:ok, minister} ->
        {:noreply,
         socket
         |> put_flash(:info, "Minister updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, minister))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_minister(socket, :new, minister_params) do
    case MinisterService.create_minister(minister_params) do
      {:ok, minister} ->
        {:noreply,
         socket
         |> put_flash(:info, "Minister created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, minister))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _minister), do: ~p"/ministers"
  defp return_path("show", minister), do: ~p"/ministers/#{minister}"
end
