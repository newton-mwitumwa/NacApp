defmodule NacAppWeb.ApostleSubDistrictLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.ApostleSubdistrictService
  alias NacApp.ApostleSubdistrictService.ApostleSubDistrict

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage apostle_sub_district records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="apostle_sub_district-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:district_id]} type="number" label="District" />
        <.input field={@form[:subdistrict_name]} type="text" label="Subdistrict name" />
        <.input field={@form[:created_by]} type="number" label="Created by" />
        <.input field={@form[:updated_by]} type="number" label="Updated by" />
        <.input field={@form[:status]} type="text" label="Status" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Apostle sub district</.button>
          <.button navigate={return_path(@return_to, @apostle_sub_district)}>Cancel</.button>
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
    apostle_sub_district = ApostleSubdistrictService.get_apostle_sub_district!(id)

    socket
    |> assign(:page_title, "Edit Apostle sub district")
    |> assign(:apostle_sub_district, apostle_sub_district)
    |> assign(
      :form,
      to_form(ApostleSubdistrictService.change_apostle_sub_district(apostle_sub_district))
    )
  end

  defp apply_action(socket, :new, _params) do
    apostle_sub_district = %ApostleSubDistrict{}

    socket
    |> assign(:page_title, "New Apostle sub district")
    |> assign(:apostle_sub_district, apostle_sub_district)
    |> assign(
      :form,
      to_form(ApostleSubdistrictService.change_apostle_sub_district(apostle_sub_district))
    )
  end

  @impl true
  def handle_event("validate", %{"apostle_sub_district" => apostle_sub_district_params}, socket) do
    changeset =
      ApostleSubdistrictService.change_apostle_sub_district(
        socket.assigns.apostle_sub_district,
        apostle_sub_district_params
      )

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"apostle_sub_district" => apostle_sub_district_params}, socket) do
    save_apostle_sub_district(socket, socket.assigns.live_action, apostle_sub_district_params)
  end

  defp save_apostle_sub_district(socket, :edit, apostle_sub_district_params) do
    case ApostleSubdistrictService.update_apostle_sub_district(
           socket.assigns.apostle_sub_district,
           apostle_sub_district_params
         ) do
      {:ok, apostle_sub_district} ->
        {:noreply,
         socket
         |> put_flash(:info, "Apostle sub district updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, apostle_sub_district))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_apostle_sub_district(socket, :new, apostle_sub_district_params) do
    case ApostleSubdistrictService.create_apostle_sub_district(apostle_sub_district_params) do
      {:ok, apostle_sub_district} ->
        {:noreply,
         socket
         |> put_flash(:info, "Apostle sub district created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, apostle_sub_district))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _apostle_sub_district), do: ~p"/apostlesubdistricts"

  defp return_path("show", apostle_sub_district),
    do: ~p"/apostlesubdistricts/#{apostle_sub_district}"
end
