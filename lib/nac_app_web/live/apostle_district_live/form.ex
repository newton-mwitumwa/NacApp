defmodule NacAppWeb.ApostleDistrictLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.ApostledistrictService
  alias NacApp.ApostledistrictService.ApostleDistrict
  alias NacAppWeb.UserAuth

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage apostle_district records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="apostle_district-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:apostlearea_id]} type="number" label="Apostlearea" />
        <.input field={@form[:apostledistrict_name]} type="text" label="Apostledistrict name" />
        <.input field={@form[:created_by]} type="number" label="Created by" />
        <.input field={@form[:updated_by]} type="number" label="Updated by" />
        <.input field={@form[:status]} type="text" label="Status" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Apostle district</.button>
          <.button navigate={return_path(@return_to, @apostle_district)}>Cancel</.button>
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
    apostle_district = ApostledistrictService.get_apostle_district!(id)

    socket
    |> assign(:page_title, "Edit Apostle district")
    |> assign(:apostle_district, apostle_district)
    |> assign(:form, to_form(ApostledistrictService.change_apostle_district(apostle_district)))
  end

  defp apply_action(socket, :new, _params) do
    apostle_district = %ApostleDistrict{}

    socket
    |> assign(:page_title, "New Apostle district")
    |> assign(:apostle_district, apostle_district)
    |> assign(:form, to_form(ApostledistrictService.change_apostle_district(apostle_district)))
  end

  @impl true
  def handle_event("validate", %{"apostle_district" => apostle_district_params}, socket) do
    changeset =
      ApostledistrictService.change_apostle_district(
        socket.assigns.apostle_district,
        apostle_district_params
      )

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"apostle_district" => apostle_district_params}, socket) do
    save_apostle_district(socket, socket.assigns.live_action, apostle_district_params)
  end

  defp save_apostle_district(socket, :edit, apostle_district_params) do
    apostle_district_params =
      UserAuth.put_current_user_audit_attrs(apostle_district_params, socket, :update)

    case ApostledistrictService.update_apostle_district(
           socket.assigns.apostle_district,
           apostle_district_params
         ) do
      {:ok, apostle_district} ->
        {:noreply,
         socket
         |> put_flash(:info, "Apostle district updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, apostle_district))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_apostle_district(socket, :new, apostle_district_params) do
    apostle_district_params =
      UserAuth.put_current_user_audit_attrs(apostle_district_params, socket, :create)

    case ApostledistrictService.create_apostle_district(apostle_district_params) do
      {:ok, apostle_district} ->
        {:noreply,
         socket
         |> put_flash(:info, "Apostle district created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, apostle_district))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _apostle_district), do: ~p"/apostledistricts"
  defp return_path("show", apostle_district), do: ~p"/apostledistricts/#{apostle_district}"
end
