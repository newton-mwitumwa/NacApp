defmodule NacAppWeb.ApostleLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.ApostleService
  alias NacApp.ApostleService.Apostle
  alias NacApp.MinisterService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage apostle records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="apostle-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:apostle_area_id]} type="number" label="Apostle area" />
        <.input field={@form[:apostle_first_name]} type="text" label="Apostle first name" />
        <.input field={@form[:apostle_first_name]} type="text" label="Apostle first name" />
        <.input
          field={@form[:ministery_id]}
          type="select"
          label="Ministerial position"
          prompt="Select ministerial position"
          options={@ministry_options}
        />
        <div>
          <p class="mb-1 text-sm font-semibold">Man number</p>
          <p class="rounded border px-3 py-2 text-sm">
            {man_number_preview(@form[:apostle_man_number].value)}
          </p>
        </div>
        <.input field={@form[:mobile_number]} type="text" label="Mobile number" />
        <.input field={@form[:created_by]} type="number" label="Created by" />
        <.input field={@form[:updated_by]} type="number" label="Updated by" />
        <.input field={@form[:status]} type="text" label="Status" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Apostle</.button>
          <.button navigate={return_path(@return_to, @apostle)}>Cancel</.button>
        </footer>
      </.form>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> assign(:ministry_options, ministry_options())
     |> assign(:return_to, return_to(params["return_to"]))
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    apostle = ApostleService.get_apostle!(id)

    socket
    |> assign(:page_title, "Edit Apostle")
    |> assign(:apostle, apostle)
    |> assign(:form, to_form(ApostleService.change_apostle(apostle)))
  end

  defp apply_action(socket, :new, _params) do
    apostle = %Apostle{}

    socket
    |> assign(:page_title, "New Apostle")
    |> assign(:apostle, apostle)
    |> assign(:form, to_form(ApostleService.change_apostle(apostle)))
  end

  @impl true
  def handle_event("validate", %{"apostle" => apostle_params}, socket) do
    changeset = ApostleService.change_apostle(socket.assigns.apostle, apostle_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"apostle" => apostle_params}, socket) do
    save_apostle(socket, socket.assigns.live_action, apostle_params)
  end

  defp save_apostle(socket, :edit, apostle_params) do
    case ApostleService.update_apostle(socket.assigns.apostle, apostle_params) do
      {:ok, apostle} ->
        {:noreply,
         socket
         |> put_flash(:info, "Apostle updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, apostle))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_apostle(socket, :new, apostle_params) do
    case ApostleService.create_apostle(apostle_params) do
      {:ok, apostle} ->
        {:noreply,
         socket
         |> put_flash(:info, "Apostle created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, apostle))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _apostle), do: ~p"/apostles"
  defp return_path("show", apostle), do: ~p"/apostles/#{apostle}"

  defp man_number_preview(nil), do: "Auto generated"
  defp man_number_preview(""), do: "Auto generated"
  defp man_number_preview(value), do: value

  defp ministry_options do
    MinisterService.list_active_ministers()
    |> Enum.map(fn minister -> {minister.ministry_name, minister.id} end)
  end
end
