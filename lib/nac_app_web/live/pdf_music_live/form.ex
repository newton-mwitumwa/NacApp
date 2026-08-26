defmodule NacAppWeb.PdfMusicLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.PdfMusicService
  alias NacApp.PdfMusicService.PdfMusic

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage pdf_music records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="pdf_music-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:province]} type="text" label="Province" />
        <.input field={@form[:pdf_music_copy]} type="text" label="Pdf music copy" />
        <.input field={@form[:hymn_title]} type="text" label="Hymn title" />
        <.input field={@form[:rejection_reason]} type="text" label="Referral reason" />
        <.input field={@form[:created_by]} type="number" label="Created by" />
        <.input field={@form[:updated_by]} type="number" label="Updated by" />
        <.input field={@form[:status]} type="text" label="Status" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Pdf music</.button>
          <.button navigate={return_path(@return_to, @pdf_music)}>Cancel</.button>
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
    pdf_music = PdfMusicService.get_pdf_music!(id)

    socket
    |> assign(:page_title, "Edit Pdf music")
    |> assign(:pdf_music, pdf_music)
    |> assign(:form, to_form(PdfMusicService.change_pdf_music(pdf_music)))
  end

  defp apply_action(socket, :new, _params) do
    pdf_music = %PdfMusic{}

    socket
    |> assign(:page_title, "New Pdf music")
    |> assign(:pdf_music, pdf_music)
    |> assign(:form, to_form(PdfMusicService.change_pdf_music(pdf_music)))
  end

  @impl true
  def handle_event("validate", %{"pdf_music" => pdf_music_params}, socket) do
    changeset = PdfMusicService.change_pdf_music(socket.assigns.pdf_music, pdf_music_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"pdf_music" => pdf_music_params}, socket) do
    save_pdf_music(socket, socket.assigns.live_action, pdf_music_params)
  end

  defp save_pdf_music(socket, :edit, pdf_music_params) do
    case PdfMusicService.update_pdf_music(socket.assigns.pdf_music, pdf_music_params) do
      {:ok, pdf_music} ->
        {:noreply,
         socket
         |> put_flash(:info, "Pdf music updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, pdf_music))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_pdf_music(socket, :new, pdf_music_params) do
    case PdfMusicService.create_pdf_music(pdf_music_params) do
      {:ok, pdf_music} ->
        {:noreply,
         socket
         |> put_flash(:info, "Pdf music created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, pdf_music))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _pdf_music), do: ~p"/pdfmusics"
  defp return_path("show", pdf_music), do: ~p"/pdfmusics/#{pdf_music}"
end
