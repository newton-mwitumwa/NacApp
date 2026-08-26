defmodule NacAppWeb.CongrgationRegisterLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.ChoirLevelRegisterService
  alias NacApp.CongrgationRegisterService
  alias NacApp.CongrgationRegisterService.CongrgationRegister

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage congrgation_register records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="congrgation_register-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:congregation_id]} type="number" label="Congregation" />
        <.input field={@form[:first_name]} type="text" label="First name" />
        <.input field={@form[:last_name]} type="text" label="Last name" />
        <.input field={@form[:mobile_number]} type="text" label="Mobile number" />
        <.input field={@form[:choir_category]} type="text" label="Choir category" />
        <.input field={@form[:choir_group]} type="text" label="Choir group" />
        <.input field={@form[:choir_level_ids]} type="hidden" />
        <div>
          <p class="mb-2 text-sm font-semibold">Choir levels</p>
          <label :for={{label, value} <- @choir_level_options} class="mr-4 inline-flex gap-2">
            <input
              type="checkbox"
              name="congrgation_register[choir_level_ids_list][]"
              value={value}
              checked={choir_level_checked?(@form, value)}
            />
            <span>{label}</span>
          </label>
          <input type="hidden" name="congrgation_register[choir_level_ids_list][]" value="" />
        </div>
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
          <.button phx-disable-with="Saving..." variant="primary">Save Congrgation register</.button>
          <.button navigate={return_path(@return_to, @congrgation_register)}>Cancel</.button>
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
     |> assign(:choir_level_options, choir_level_options())
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    congrgation_register = CongrgationRegisterService.get_congrgation_register!(id)

    socket
    |> assign(:page_title, "Edit Congrgation register")
    |> assign(:congrgation_register, congrgation_register)
    |> assign(
      :form,
      to_form(CongrgationRegisterService.change_congrgation_register(congrgation_register))
    )
  end

  defp apply_action(socket, :new, _params) do
    congrgation_register = %CongrgationRegister{}

    socket
    |> assign(:page_title, "New Congrgation register")
    |> assign(:congrgation_register, congrgation_register)
    |> assign(
      :form,
      to_form(CongrgationRegisterService.change_congrgation_register(congrgation_register))
    )
  end

  @impl true
  def handle_event("validate", %{"congrgation_register" => congrgation_register_params}, socket) do
    changeset =
      CongrgationRegisterService.change_congrgation_register(
        socket.assigns.congrgation_register,
        congrgation_register_params
      )

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"congrgation_register" => congrgation_register_params}, socket) do
    save_congrgation_register(socket, socket.assigns.live_action, congrgation_register_params)
  end

  defp save_congrgation_register(socket, :edit, congrgation_register_params) do
    case CongrgationRegisterService.update_congrgation_register(
           socket.assigns.congrgation_register,
           congrgation_register_params
         ) do
      {:ok, congrgation_register} ->
        {:noreply,
         socket
         |> put_flash(:info, "Congrgation register updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, congrgation_register))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_congrgation_register(socket, :new, congrgation_register_params) do
    case CongrgationRegisterService.create_congrgation_register(congrgation_register_params) do
      {:ok, congrgation_register} ->
        {:noreply,
         socket
         |> put_flash(:info, "Congrgation register created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, congrgation_register))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _congrgation_register), do: ~p"/congrgationregisters"

  defp return_path("show", congrgation_register),
    do: ~p"/congrgationregisters/#{congrgation_register}"

  defp member_number_preview(nil), do: "Auto generated"
  defp member_number_preview(""), do: "Auto generated"
  defp member_number_preview(value), do: value

  defp choir_level_options do
    ChoirLevelRegisterService.list_active_choirlevels()
    |> Enum.map(fn choir_level -> {choir_level.level_name, choir_level.id} end)
  end

  defp choir_level_checked?(form, value) do
    selected =
      (form[:choir_level_ids_list].value || form[:choir_level_ids].value ||
         form[:choir_level_id].value)
      |> parse_choir_level_ids()
      |> MapSet.new()

    MapSet.member?(selected, to_string(value))
  end

  defp parse_choir_level_ids(nil), do: []

  defp parse_choir_level_ids(values) when is_list(values) do
    values
    |> Enum.flat_map(&parse_choir_level_ids/1)
    |> Enum.uniq()
  end

  defp parse_choir_level_ids(value) do
    value
    |> to_string()
    |> String.split(",", trim: true)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.uniq()
  end
end
