defmodule NacAppWeb.ChurchRegisterLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.ChurchRegisterService
  alias NacApp.ChurchRegisterService.ChurchRegister

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage church_register records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="church_register-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:apostle_area_id]} type="number" label="Apostle area" />
        <.input field={@form[:apostle_district_id]} type="number" label="Apostle district" />
        <.input field={@form[:congregation_id]} type="number" label="Congregation" />
        <.input field={@form[:first_name]} type="text" label="First name" />
        <.input field={@form[:last_name]} type="text" label="Last name" />
        <.input field={@form[:date_of_baptism]} type="date" label="Date of baptism" />
        <.input field={@form[:baptised_by]} type="text" label="Baptised by" />
        <.input field={@form[:holy_sealing_date]} type="date" label="Holy sealing date" />
        <.input field={@form[:sealed_by]} type="text" label="Sealed by" />
        <.input field={@form[:date_of_birth]} type="date" label="Date of birth" />
        <div>
          <p class="mb-1 text-sm font-semibold">Member number</p>
          <p class="rounded border px-3 py-2 text-sm">
            {member_number_preview(@form[:member_number].value)}
          </p>
        </div>
        <.input field={@form[:created_by]} type="number" label="Created by" />
        <.input field={@form[:updated_by]} type="number" label="Updated by" />
        <.input field={@form[:status]} type="text" label="Status" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Church register</.button>
          <.button navigate={return_path(@return_to, @church_register)}>Cancel</.button>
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
    church_register = ChurchRegisterService.get_church_register!(id)

    socket
    |> assign(:page_title, "Edit Church register")
    |> assign(:church_register, church_register)
    |> assign(:form, to_form(ChurchRegisterService.change_church_register(church_register)))
  end

  defp apply_action(socket, :new, _params) do
    church_register = %ChurchRegister{}

    socket
    |> assign(:page_title, "New Church register")
    |> assign(:church_register, church_register)
    |> assign(:form, to_form(ChurchRegisterService.change_church_register(church_register)))
  end

  @impl true
  def handle_event("validate", %{"church_register" => church_register_params}, socket) do
    changeset =
      ChurchRegisterService.change_church_register(
        socket.assigns.church_register,
        church_register_params
      )

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"church_register" => church_register_params}, socket) do
    save_church_register(socket, socket.assigns.live_action, church_register_params)
  end

  defp save_church_register(socket, :edit, church_register_params) do
    case ChurchRegisterService.update_church_register(
           socket.assigns.church_register,
           church_register_params
         ) do
      {:ok, church_register} ->
        {:noreply,
         socket
         |> put_flash(:info, "Church register updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, church_register))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_church_register(socket, :new, church_register_params) do
    case ChurchRegisterService.create_church_register(church_register_params) do
      {:ok, church_register} ->
        {:noreply,
         socket
         |> put_flash(:info, "Church register created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, church_register))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _church_register), do: ~p"/churchregisters"
  defp return_path("show", church_register), do: ~p"/churchregisters/#{church_register}"

  defp member_number_preview(nil), do: "Auto generated"
  defp member_number_preview(""), do: "Auto generated"
  defp member_number_preview(value), do: value
end
