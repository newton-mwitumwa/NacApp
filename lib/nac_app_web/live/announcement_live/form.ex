defmodule NacAppWeb.AnnouncementLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.AnnouncementsService
  alias NacApp.AnnouncementsService.Announcement

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage announcement records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="announcement-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:announcement]} type="text" label="Announcement" />
        <.input field={@form[:announcement_type]} type="text" label="Announcement type" />
        <.input field={@form[:duration]} type="text" label="Duration" />
        <.input field={@form[:date_and_time]} type="datetime-local" label="Date and time" />
        <.input field={@form[:venue]} type="text" label="Venue" />
        <.input field={@form[:description]} type="text" label="Description" />
        <.input field={@form[:created_by]} type="number" label="Created by" />
        <.input field={@form[:updated_by]} type="number" label="Updated by" />
        <.input field={@form[:status]} type="text" label="Status" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Announcement</.button>
          <.button navigate={return_path(@return_to, @announcement)}>Cancel</.button>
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
    announcement = AnnouncementsService.get_announcement!(id)

    socket
    |> assign(:page_title, "Edit Announcement")
    |> assign(:announcement, announcement)
    |> assign(:form, to_form(AnnouncementsService.change_announcement(announcement)))
  end

  defp apply_action(socket, :new, _params) do
    announcement = %Announcement{}

    socket
    |> assign(:page_title, "New Announcement")
    |> assign(:announcement, announcement)
    |> assign(:form, to_form(AnnouncementsService.change_announcement(announcement)))
  end

  @impl true
  def handle_event("validate", %{"announcement" => announcement_params}, socket) do
    changeset =
      AnnouncementsService.change_announcement(socket.assigns.announcement, announcement_params)

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"announcement" => announcement_params}, socket) do
    save_announcement(socket, socket.assigns.live_action, announcement_params)
  end

  defp save_announcement(socket, :edit, announcement_params) do
    case AnnouncementsService.update_announcement(
           socket.assigns.announcement,
           announcement_params
         ) do
      {:ok, announcement} ->
        {:noreply,
         socket
         |> put_flash(:info, "Announcement updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, announcement))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_announcement(socket, :new, announcement_params) do
    case AnnouncementsService.create_announcement(announcement_params) do
      {:ok, announcement} ->
        {:noreply,
         socket
         |> put_flash(:info, "Announcement created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, announcement))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _announcement), do: ~p"/announcements"
  defp return_path("show", announcement), do: ~p"/announcements/#{announcement}"
end
