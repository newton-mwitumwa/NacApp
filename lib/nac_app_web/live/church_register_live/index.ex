defmodule NacAppWeb.ChurchRegisterLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.Apostlearea
  alias NacApp.ApostledistrictService
  alias NacApp.ChurchRegisterService
  alias NacApp.ChurchRegisterService.ChurchRegister
  alias NacApp.CongregationService
  alias NacApp.User
  alias NacAppWeb.UserAuth

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 200, 500, 1000, 2000, 5000, 10000]
  @sortable_fields ~w(full names area district congregation baptism sealed birth transfer_status created_by updated_by status inserted_at updated_at)

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.record_modal
        :if={@live_action in [:new, :edit, :transfer, :view]}
        title={@page_title}
        subtitle={modal_subtitle(@live_action)}
        icon={modal_icon(@live_action)}
        return_to={~p"/church_register"}
        wide={true}
      >
        <%= if @live_action == :view do %>
          <.church_register_view
            church_register={@church_register}
            apostlearea_names={@apostlearea_names}
            apostledistrict_names={@apostledistrict_names}
            congregation_names={@congregation_names}
            audit_user_names={@audit_user_names}
          />
        <% else %>
          <.church_register_form
            form={@form}
            return_to={~p"/church_register"}
            apostlearea_options={@apostlearea_options}
            apostledistrict_options={@apostledistrict_options}
            congregation_options={@congregation_options}
            action={@live_action}
          />
        <% end %>
      </.record_modal>

      <main
        id="church-register-index-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="w-full">
          <div class="page-header flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h2 class="main-content-title text-3xl font-extrabold tracking-normal text-[#11152b]">
                Church Register
              </h2>
              <ol class="breadcrumb mt-3 flex flex-wrap items-center gap-2 text-sm font-semibold text-[#8b92ad]">
                <li class="breadcrumb-item">
                  <.link
                    navigate={~p"/dashboard"}
                    class="text-[#5261d6] transition hover:text-[#10143b]"
                  >
                    Home
                  </.link>
                </li>
                <li class="text-[#c5cada]">/</li>
                <li class="breadcrumb-item active text-[#5f6682]" aria-current="page">Register</li>
                <li class="text-[#c5cada]">/</li>
                <li class="breadcrumb-item active text-[#5f6682]" aria-current="page">
                  Church Register
                </li>
              </ol>
            </div>

            <.link
              patch={~p"/church_register/new"}
              class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/20"
            >
              <.icon name="hero-plus" class="size-5" /> New Member
            </.link>
          </div>

          <div class="mt-7 overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
            <div class="flex flex-col gap-4 border-b border-[#eef0f7] px-5 py-5 xl:flex-row xl:items-center xl:justify-between">
              <div>
                <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                  Membership records
                </p>
                <h3 class="mt-1 text-xl font-extrabold text-[#11152b]"></h3>
              </div>

              <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
                <.form
                  for={@filter_form}
                  id="church-register-search-form"
                  phx-change="search"
                  class="relative"
                >
                  <.icon
                    name="hero-magnifying-glass"
                    class="pointer-events-none absolute left-4 top-1/2 size-5 -translate-y-1/2 text-[#8b92ad]"
                  />
                  <.input
                    field={@filter_form[:q]}
                    type="search"
                    autocomplete="off"
                    placeholder="Search members..."
                    class="w-full rounded-full border border-[#e2e6f3] bg-[#f9faff] py-3 pl-12 pr-4 text-sm font-semibold text-[#151936] outline-none transition placeholder:text-[#9aa0b8] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10 sm:w-80"
                  />
                </.form>

                <div class="flex items-center gap-2 rounded-full bg-[#f5f6fb] px-4 py-3 text-sm font-bold text-[#727997]">
                  <.icon name="hero-table-cells" class="size-5 text-[#5261d6]" />
                  {@total_count} records
                </div>
              </div>
            </div>

            <div class="max-w-full overflow-x-auto">
              <table id="church-register-table" class="w-full min-w-[92rem] text-left text-sm">
                <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                  <tr>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="member"
                        label="Member No."
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="name"
                        label="Member"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="area"
                        label="Apostle Area"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="district"
                        label="District"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="congregation"
                        label="Congregation"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="baptism"
                        label="Baptism"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="sealed"
                        label="Sealing"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="transfer_status"
                        label="Transfer Status"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="status"
                        label="Status"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">Action</th>
                  </tr>
                </thead>
                <tbody id="church-registers" phx-update="stream" class="divide-y divide-[#eef0f7]">
                  <tr id="church-registers-empty" class="hidden only:table-row">
                    <td colspan="10" class="px-5 py-12 text-center text-sm font-bold text-[#8b92ad]">
                      No church register records found.
                    </td>
                  </tr>
                  <tr
                    :for={{id, church_register} <- @streams.church_registers}
                    id={id}
                    class="transition hover:bg-[#fafbff]"
                  >
                    <td class="px-5 py-4 font-extrabold text-[#151936]">
                      {church_register.member_number}
                    </td>
                    <td class="px-5 py-4">
                      <div class="flex items-center gap-3">
                        <span class="grid size-10 shrink-0 place-items-center rounded-full bg-[#eef1ff] text-sm font-extrabold text-[#5261d6]">
                          {initials(full_name(church_register))}
                        </span>
                        <div>
                          <p class="font-extrabold text-[#151936]">{full_name(church_register)}</p>
                          <p class="mt-0.5 text-xs font-semibold text-[#8b92ad]">
                            ID #{church_register.id}
                          </p>
                        </div>
                      </div>
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {apostlearea_name(@apostlearea_names, church_register.apostle_area_id)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {apostledistrict_name(
                        @apostledistrict_names,
                        church_register.apostle_district_id
                      )}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {congregation_name(@congregation_names, church_register.congregation_id)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {format_date(church_register.date_of_baptism)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {format_date(church_register.holy_sealing_date)}
                    </td>
                    <td id={"church-transfer-status-#{church_register.id}"} class="px-5 py-4">
                      <span class={[
                        "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                        transferred?(church_register) && "bg-[#fff4e8] text-[#d86f00]",
                        !transferred?(church_register) && "bg-[#eafaf0] text-[#159a50]"
                      ]}>
                        {transfer_status_label(church_register.transfer_status)}
                      </span>
                    </td>
                    <td class="px-5 py-4">
                      <span class={[
                        "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                        active_status?(church_register.status) && "bg-[#eafaf0] text-[#159a50]",
                        !active_status?(church_register.status) && "bg-[#eef4ff] text-[#4171d6]"
                      ]}>
                        {status_label(church_register.status)}
                      </span>
                    </td>
                    <td class="px-5 py-4">
                      <details class="relative">
                        <summary class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white shadow-[0_10px_20px_rgba(82,97,214,0.2)] transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden">
                          Options <.icon name="hero-chevron-down" class="size-4" />
                        </summary>
                        <div class="absolute right-0 z-20 mt-2 w-40 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                          <.link
                            patch={~p"/church_register/#{church_register}/view"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-eye" class="size-4" /> View
                          </.link>
                          <.link
                            patch={~p"/church_register/#{church_register}/edit"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-pencil-square" class="size-4" /> Edit
                          </.link>
                          <.link
                            id={"transfer-church-register-#{church_register.id}"}
                            patch={~p"/church_register/#{church_register}/transfer"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#d86f00] transition hover:bg-[#fff7e8]"
                          >
                            <.icon name="hero-arrow-path-rounded-square" class="size-4" /> Transfer
                          </.link>
                          <.link
                            :if={active_status?(church_register.status)}
                            phx-click="deactivate"
                            phx-value-id={church_register.id}
                            data-confirm="Deactivate this church register record?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#d88400] transition hover:bg-[#fff7e8]"
                          >
                            <.icon name="hero-no-symbol" class="size-4" /> Deactivate
                          </.link>
                          <.link
                            :if={!active_status?(church_register.status)}
                            phx-click="active"
                            phx-value-id={church_register.id}
                            data-confirm="Activate this church register record?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#159a50] transition hover:bg-[#eafaf0]"
                          >
                            <.icon name="hero-check-circle" class="size-4" /> Activate
                          </.link>
                          <.link
                            phx-click="delete"
                            phx-value-id={church_register.id}
                            data-confirm="Delete this church register record?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-red-600 transition hover:bg-red-50"
                          >
                            <.icon name="hero-trash" class="size-4" /> Delete
                          </.link>
                        </div>
                      </details>
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>

            <div class="flex flex-col gap-4 border-t border-[#eef0f7] px-5 py-4 sm:flex-row sm:items-center sm:justify-between">
              <p class="text-sm font-bold text-[#727997]">Showing page {@page} of {@total_pages}</p>
              <.form
                for={@per_page_form}
                id="church-register-per-page-form"
                phx-change="per_page"
                class="flex items-center gap-2"
              >
                <label for="church-register-per-page" class="text-sm font-bold text-[#727997]">
                  Rows
                </label>
                <select
                  id="church-register-per-page"
                  name="per_page[value]"
                  class="rounded-full border border-[#e2e6f3] bg-white px-3 py-2 text-sm font-extrabold text-[#5261d6] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
                >
                  <option :for={size <- @per_page_options} value={size} selected={@per_page == size}>
                    {size}
                  </option>
                </select>
              </.form>
              <div class="flex items-center gap-2">
                <button
                  id="church-register-prev-page"
                  type="button"
                  phx-click="page"
                  phx-value-page={@page - 1}
                  disabled={@page <= 1}
                  class="inline-flex items-center gap-2 rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
                >
                  <.icon name="hero-chevron-left" class="size-4" /> Previous
                </button>
                <button
                  id="church-register-next-page"
                  type="button"
                  phx-click="page"
                  phx-value-page={@page + 1}
                  disabled={@page >= @total_pages}
                  class="inline-flex items-center gap-2 rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
                >
                  Next <.icon name="hero-chevron-right" class="size-4" />
                </button>
              </div>
            </div>
          </div>
        </div>
      </main>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Church Register")
     |> assign(:church_register, nil)
     |> assign(:form, nil)
     |> assign(:apostlearea_options, apostlearea_options())
     |> assign(:apostledistrict_options, apostledistrict_options())
     |> assign(:congregation_options, congregation_options())
     |> assign(:apostlearea_names, %{})
     |> assign(:apostledistrict_names, %{})
     |> assign(:congregation_names, %{})
     |> assign(:audit_user_names, %{})
     |> assign(:search, "")
     |> assign(:sort_by, "inserted_at")
     |> assign(:sort_dir, "desc")
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> load_church_registers()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :new, _params) do
    church_register = %ChurchRegister{status: "D"}

    socket
    |> assign(:page_title, "Create Church Register")
    |> assign(:church_register, church_register)
    |> assign(:form, to_form(ChurchRegisterService.change_church_register(church_register)))
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    church_register = ChurchRegisterService.get_church_register!(id)

    socket
    |> assign(:page_title, "Edit Church Register")
    |> assign(:church_register, church_register)
    |> merge_lookup_names([church_register])
    |> assign(:form, to_form(ChurchRegisterService.change_church_register(church_register)))
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    church_register = ChurchRegisterService.get_church_register!(id)

    socket
    |> assign(:page_title, "View Church Register")
    |> assign(:church_register, church_register)
    |> merge_lookup_names([church_register])
    |> assign(:form, nil)
  end

  defp apply_action(socket, :transfer, %{"id" => id}) do
    church_register = ChurchRegisterService.get_church_register!(id)

    socket
    |> assign(:page_title, "Transfer Church Register Member")
    |> assign(:church_register, church_register)
    |> merge_lookup_names([church_register])
    |> assign(:apostledistrict_options, apostledistrict_options(church_register.apostle_area_id))
    |> assign(:congregation_options, congregation_options(church_register.apostle_district_id))
    |> assign(:form, to_form(ChurchRegisterService.change_church_register(church_register)))
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Church Register")
    |> assign(:church_register, nil)
    |> assign(:form, nil)
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    {:ok, _} =
      ChurchRegisterService.soft_delete_church_register(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Church register deleted successfully")
     |> load_church_registers()}
  end

  @impl true
  def handle_event("active", %{"id" => id}, socket) do
    {:ok, _} =
      ChurchRegisterService.activate_church_register(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Church register activated successfully")
     |> load_church_registers()}
  end

  @impl true
  def handle_event("deactivate", %{"id" => id}, socket) do
    {:ok, _} =
      ChurchRegisterService.deactivate_church_register(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Church register deactivated successfully")
     |> load_church_registers()}
  end

  @impl true
  def handle_event("validate", %{"church_register" => params}, socket) do
    changeset =
      ChurchRegisterService.change_church_register(socket.assigns.church_register, params)

    {:noreply,
     socket
     |> assign(:form, to_form(changeset, action: :validate))
     |> assign_location_options(params)}
  end

  @impl true
  def handle_event("save", %{"church_register" => params}, socket) do
    save_church_register(socket, socket.assigns.live_action, params)
  end

  @impl true
  def handle_event("search", %{"filter" => %{"q" => search}}, socket) do
    {:noreply,
     socket
     |> assign(:search, search)
     |> assign(:page, 1)
     |> load_church_registers()}
  end

  @impl true
  def handle_event("sort", %{"field" => field}, socket) when field in @sortable_fields do
    sort_dir =
      if socket.assigns.sort_by == field and socket.assigns.sort_dir == "asc",
        do: "desc",
        else: "asc"

    {:noreply,
     socket
     |> assign(:sort_by, field)
     |> assign(:sort_dir, sort_dir)
     |> assign(:page, 1)
     |> load_church_registers()}
  end

  def handle_event("sort", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("page", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(:page, parse_page(page))
     |> load_church_registers()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_church_registers()}
  end

  def handle_event("per_page", %{"per_page" => per_page}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_church_registers()}
  end

  defp save_church_register(socket, :edit, params) do
    params = UserAuth.put_current_user_audit_attrs(params, socket, :update)

    case ChurchRegisterService.update_church_register(socket.assigns.church_register, params) do
      {:ok, _church_register} ->
        {:noreply,
         socket
         |> put_flash(:info, "Church register updated successfully")
         |> load_church_registers()
         |> push_patch(to: ~p"/church_register")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_church_register(socket, :transfer, params) do
    params =
      params
      |> Map.put("transfer_status", "transferred")
      |> UserAuth.put_current_user_audit_attrs(socket, :update)

    case ChurchRegisterService.update_church_register(socket.assigns.church_register, params) do
      {:ok, _church_register} ->
        {:noreply,
         socket
         |> put_flash(:info, "Church register member transferred successfully")
         |> load_church_registers()
         |> push_patch(to: ~p"/church_register")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_church_register(socket, :new, params) do
    current_user_id = UserAuth.current_user_id(socket)

    params =
      params
      |> UserAuth.put_current_user_audit_attrs(socket, :create)
      |> Map.put("updated_by", current_user_id)

    case ChurchRegisterService.create_church_register(params) do
      {:ok, _church_register} ->
        {:noreply,
         socket
         |> put_flash(:info, "Church register created successfully")
         |> load_church_registers()
         |> push_patch(to: ~p"/church_register")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  attr :field, :string, required: true
  attr :label, :string, required: true
  attr :sort_by, :string, required: true
  attr :sort_dir, :string, required: true

  defp sort_button(assigns) do
    ~H"""
    <button
      type="button"
      phx-click="sort"
      phx-value-field={@field}
      class="inline-flex items-center gap-2 transition hover:text-[#5261d6]"
    >
      {@label}
      <.icon name={sort_icon(@field, @sort_by, @sort_dir)} class="size-4" />
    </button>
    """
  end

  attr :form, :any, required: true
  attr :return_to, :string, required: true
  attr :apostlearea_options, :list, required: true
  attr :apostledistrict_options, :list, required: true
  attr :congregation_options, :list, required: true
  attr :action, :atom, required: true

  defp church_register_form(assigns) do
    ~H"""
    <.form
      for={@form}
      id="church-register-form"
      phx-change="validate"
      phx-submit="save"
      class="space-y-6"
    >
      <div class="hidden">
        <.input field={@form[:created_by]} type="number" />
        <.input field={@form[:updated_by]} type="number" />
        <.input field={@form[:status]} type="text" />
      </div>

      <div class="grid gap-5 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 md:grid-cols-3 sm:p-5">
        <.input
          field={@form[:apostle_area_id]}
          type="select"
          label="Apostle area"
          prompt="Select apostle area"
          options={@apostlearea_options}
          class={input_class("focus:border-[#5261d6] focus:ring-[#5261d6]/15")}
        />
        <.input
          field={@form[:apostle_district_id]}
          type="select"
          label="Apostle district"
          prompt="Select district"
          options={@apostledistrict_options}
          class={input_class("focus:border-[#ff9818] focus:ring-[#ff9818]/15")}
        />
        <.input
          field={@form[:congregation_id]}
          type="select"
          label="Congregation"
          prompt="Select congregation"
          options={@congregation_options}
          class={input_class("focus:border-[#159a50] focus:ring-[#159a50]/15")}
        />
      </div>

      <div class="grid gap-5 rounded-xl border border-[#edf0f7] bg-white p-4 md:grid-cols-2 sm:p-5">
        <.input
          field={@form[:first_name]}
          type="text"
          label="First name"
          placeholder="e.g. Mary"
          autocomplete="off"
          class={input_class("focus:border-[#5261d6] focus:ring-[#5261d6]/15")}
        />
        <.input
          field={@form[:last_name]}
          type="text"
          label="Last name"
          placeholder="e.g. Banda"
          autocomplete="off"
          class={input_class("focus:border-[#5261d6] focus:ring-[#5261d6]/15")}
        />
        <.input
          field={@form[:date_of_birth]}
          type="date"
          label="Date of birth"
          class={input_class("focus:border-[#159a50] focus:ring-[#159a50]/15")}
        />
        <div class="rounded-lg border border-[#dce3ef] bg-[#f8fbff] px-3.5 py-3">
          <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#8b92ad]">
            Member number
          </p>
          <p class="mt-2 text-sm font-extrabold text-[#11152b]">
            {member_number_preview(@form[:member_number].value)}
          </p>
          <p class="mt-1 text-xs font-semibold text-[#66708f]">
            The system assigns a random 6-digit number when this record is saved.
          </p>
        </div>
      </div>

      <div class="grid gap-5 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 md:grid-cols-2 sm:p-5">
        <.input
          field={@form[:date_of_baptism]}
          type="date"
          label="Date of baptism"
          class={input_class("focus:border-[#ff9818] focus:ring-[#ff9818]/15")}
        />
        <.input
          field={@form[:baptised_by]}
          type="text"
          label="Baptised by"
          placeholder="Minister name"
          autocomplete="off"
          class={input_class("focus:border-[#ff9818] focus:ring-[#ff9818]/15")}
        />
        <.input
          field={@form[:holy_sealing_date]}
          type="date"
          label="Holy sealing date"
          class={input_class("focus:border-[#5261d6] focus:ring-[#5261d6]/15")}
        />
        <.input
          field={@form[:sealed_by]}
          type="text"
          label="Sealed by"
          placeholder="Apostle or minister name"
          autocomplete="off"
          class={input_class("focus:border-[#5261d6] focus:ring-[#5261d6]/15")}
        />
      </div>

      <footer class="flex flex-col-reverse gap-3 border-t border-[#edf0f7] pt-5 sm:flex-row sm:justify-end">
        <.link
          patch={@return_to}
          class="inline-flex items-center justify-center rounded-lg border border-[#dde2ef] bg-white px-5 py-3 text-sm font-extrabold text-[#313957] transition hover:bg-[#f7f9fc]"
        >
          Cancel
        </.link>
        <.button
          phx-disable-with="Saving..."
          variant="primary"
          class="inline-flex items-center justify-center gap-2 rounded-lg bg-[#ff9818] px-5 py-3 text-sm font-extrabold text-white shadow-[0_12px_26px_rgba(255,152,24,0.28)] transition hover:-translate-y-0.5 hover:bg-[#ea8508]"
        >
          <.icon name="hero-check" class="size-5" />
          {if @action == :transfer, do: "Transfer Member", else: "Save Register"}
        </.button>
      </footer>
    </.form>
    """
  end

  attr :church_register, :any, required: true
  attr :apostlearea_names, :map, required: true
  attr :apostledistrict_names, :map, required: true
  attr :congregation_names, :map, required: true
  attr :audit_user_names, :map, required: true

  defp church_register_view(assigns) do
    ~H"""
    <div class="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
      <.detail label="Member" value={full_name(@church_register)} />
      <.detail label="Member number" value={@church_register.member_number} />
      <.detail label="Status" value={status_label(@church_register.status)} />
      <.detail
        label="Transfer status"
        value={transfer_status_label(@church_register.transfer_status)}
      />
      <.detail
        label="Apostle area"
        value={apostlearea_name(@apostlearea_names, @church_register.apostle_area_id)}
      />
      <.detail
        label="Apostle district"
        value={apostledistrict_name(@apostledistrict_names, @church_register.apostle_district_id)}
      />
      <.detail
        label="Congregation"
        value={congregation_name(@congregation_names, @church_register.congregation_id)}
      />
      <.detail label="Date of birth" value={format_date(@church_register.date_of_birth)} />
      <.detail label="Date of baptism" value={format_date(@church_register.date_of_baptism)} />
      <.detail label="Baptised by" value={@church_register.baptised_by} />
      <.detail label="Holy sealing date" value={format_date(@church_register.holy_sealing_date)} />
      <.detail label="Sealed by" value={@church_register.sealed_by} />
      <.detail label="Maker" value={audit_name(@audit_user_names, @church_register.created_by)} />
      <.detail label="Checker" value={audit_name(@audit_user_names, @church_register.updated_by)} />
      <.detail label="Date created" value={format_datetime(@church_register.inserted_at)} />
      <.detail label="Last modified" value={format_datetime(@church_register.updated_at)} />
    </div>
    """
  end

  attr :label, :string, required: true
  attr :value, :any, required: true

  defp detail(assigns) do
    ~H"""
    <div class="rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4">
      <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#8b92ad]">{@label}</p>
      <p class="mt-2 text-sm font-extrabold text-[#11152b]">{blank(@value)}</p>
    </div>
    """
  end

  defp load_church_registers(socket) do
    church_registers =
      ChurchRegisterService.list_churchregisters()
      |> Enum.reject(&deleted_status?(&1.status))

    lookup_names = lookup_name_maps(church_registers)

    church_registers =
      church_registers
      |> filter_church_registers(socket.assigns.search, lookup_names)
      |> sort_church_registers(socket.assigns.sort_by, socket.assigns.sort_dir, lookup_names)

    total_count = length(church_registers)
    total_pages = total_pages(total_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    page_church_registers =
      church_registers
      |> Enum.drop((page - 1) * socket.assigns.per_page)
      |> Enum.take(socket.assigns.per_page)

    page_lookup_names = lookup_name_maps(page_church_registers)

    socket
    |> assign(:filter_form, to_form(%{"q" => socket.assigns.search}, as: :filter))
    |> assign(:total_count, total_count)
    |> assign(:total_pages, total_pages)
    |> assign(:page, page)
    |> assign(
      :per_page_form,
      to_form(%{"value" => Integer.to_string(socket.assigns.per_page)}, as: :per_page)
    )
    |> assign(:apostlearea_names, lookup_names.apostlearea_names)
    |> assign(:apostledistrict_names, lookup_names.apostledistrict_names)
    |> assign(:congregation_names, lookup_names.congregation_names)
    |> assign(:audit_user_names, page_lookup_names.audit_user_names)
    |> stream(:church_registers, page_church_registers, reset: true)
  end

  defp merge_lookup_names(socket, records) do
    lookup_names = lookup_name_maps(records)

    socket
    |> assign(
      :apostlearea_names,
      Map.merge(socket.assigns[:apostlearea_names] || %{}, lookup_names.apostlearea_names)
    )
    |> assign(
      :apostledistrict_names,
      Map.merge(socket.assigns[:apostledistrict_names] || %{}, lookup_names.apostledistrict_names)
    )
    |> assign(
      :congregation_names,
      Map.merge(socket.assigns[:congregation_names] || %{}, lookup_names.congregation_names)
    )
    |> assign(
      :audit_user_names,
      Map.merge(socket.assigns[:audit_user_names] || %{}, lookup_names.audit_user_names)
    )
  end

  defp lookup_name_maps(records) do
    %{
      apostlearea_names:
        records
        |> Enum.map(& &1.apostle_area_id)
        |> Apostlearea.apostlearea_name_map(),
      apostledistrict_names:
        records
        |> Enum.map(& &1.apostle_district_id)
        |> ApostledistrictService.apostledistrict_name_map(),
      congregation_names:
        records
        |> Enum.map(& &1.congregation_id)
        |> CongregationService.congregation_name_map(),
      audit_user_names:
        records
        |> Enum.flat_map(&[&1.created_by, &1.updated_by])
        |> User.user_name_map()
    }
  end

  defp apostlearea_options do
    Apostlearea.list_active_apostlearea()
    |> Enum.map(fn area -> {area.apostlearea_name, area.id} end)
  end

  defp apostledistrict_options do
    ApostledistrictService.list_active_apostledistricts()
    |> Enum.map(fn district -> {district.apostledistrict_name, district.id} end)
  end

  defp congregation_options do
    CongregationService.list_active_congregations()
    |> Enum.map(fn congregation -> {congregation.congrgation_name, congregation.id} end)
  end

  defp apostledistrict_options(nil), do: []

  defp apostledistrict_options(area_id) do
    ApostledistrictService.list_apostledistricts_by_area(area_id)
    |> Enum.map(fn district -> {district.apostledistrict_name, district.id} end)
  end

  defp congregation_options(nil), do: []

  defp congregation_options(district_id) do
    CongregationService.list_congregations_by_district(district_id)
    |> Enum.map(fn congregation -> {congregation.congrgation_name, congregation.id} end)
  end

  defp assign_location_options(socket, params) do
    area_id = parse_optional_id(params["apostle_area_id"])
    requested_district_id = parse_optional_id(params["apostle_district_id"])
    district_options = apostledistrict_options(area_id)

    district_id =
      if Enum.any?(district_options, fn {_label, id} -> id == requested_district_id end),
        do: requested_district_id,
        else: nil

    socket
    |> assign(:apostledistrict_options, district_options)
    |> assign(:congregation_options, congregation_options(district_id))
  end

  defp filter_church_registers(church_registers, search, names) do
    search = search |> to_string() |> String.trim() |> String.downcase()

    if search == "" do
      church_registers
    else
      Enum.filter(church_registers, fn church_register ->
        [
          church_register.member_number,
          full_name(church_register),
          church_register.baptised_by,
          church_register.sealed_by,
          apostlearea_name(names.apostlearea_names, church_register.apostle_area_id),
          apostledistrict_name(names.apostledistrict_names, church_register.apostle_district_id),
          congregation_name(names.congregation_names, church_register.congregation_id),
          transfer_status_label(church_register.transfer_status),
          church_register.status
        ]
        |> Enum.any?(fn value ->
          value
          |> to_string()
          |> String.downcase()
          |> String.contains?(search)
        end)
      end)
    end
  end

  defp sort_church_registers(church_registers, sort_by, sort_dir, names) do
    sorted = Enum.sort_by(church_registers, &sort_value(&1, sort_by, names))
    if sort_dir == "desc", do: Enum.reverse(sorted), else: sorted
  end

  defp sort_value(church_register, "member", _names), do: normalize(church_register.member_number)
  defp sort_value(church_register, "name", _names), do: normalize(full_name(church_register))

  defp sort_value(church_register, "area", names),
    do: normalize(apostlearea_name(names.apostlearea_names, church_register.apostle_area_id))

  defp sort_value(church_register, "district", names),
    do:
      normalize(
        apostledistrict_name(names.apostledistrict_names, church_register.apostle_district_id)
      )

  defp sort_value(church_register, "congregation", names),
    do: normalize(congregation_name(names.congregation_names, church_register.congregation_id))

  defp sort_value(church_register, "baptism", _names),
    do: church_register.date_of_baptism || ~D[1970-01-01]

  defp sort_value(church_register, "sealed", _names),
    do: church_register.holy_sealing_date || ~D[1970-01-01]

  defp sort_value(church_register, "birth", _names),
    do: church_register.date_of_birth || ~D[1970-01-01]

  defp sort_value(church_register, "created_by", _names), do: church_register.created_by || 0
  defp sort_value(church_register, "updated_by", _names), do: church_register.updated_by || 0
  defp sort_value(church_register, "status", _names), do: normalize(church_register.status)

  defp sort_value(church_register, "transfer_status", _names),
    do: normalize(church_register.transfer_status)

  defp sort_value(church_register, "inserted_at", _names),
    do: church_register.inserted_at || ~U[1970-01-01 00:00:00Z]

  defp sort_value(church_register, "updated_at", _names),
    do: church_register.updated_at || ~U[1970-01-01 00:00:00Z]

  defp sort_value(church_register, _sort_by, _names), do: church_register.id || 0

  defp apostlearea_name(_names, nil), do: "-"
  defp apostlearea_name(names, id), do: Map.get(names, id, "Apostle Area #{id}")

  defp apostledistrict_name(_names, nil), do: "-"
  defp apostledistrict_name(names, id), do: Map.get(names, id, "District #{id}")

  defp congregation_name(_names, nil), do: "-"
  defp congregation_name(names, id), do: Map.get(names, id, "Congregation #{id}")

  defp audit_name(_names, nil), do: "-"
  defp audit_name(names, id), do: Map.get(names, id, "User #{id}")

  defp full_name(church_register) do
    [church_register.first_name, church_register.last_name]
    |> Enum.reject(&is_nil/1)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.join(" ")
    |> case do
      "" -> "-"
      name -> name
    end
  end

  defp normalize(value), do: value |> to_string() |> String.downcase()

  defp parse_page(page) do
    case Integer.parse(to_string(page)) do
      {page, ""} -> page
      _ -> 1
    end
  end

  defp parse_optional_id(nil), do: nil
  defp parse_optional_id(""), do: nil

  defp parse_optional_id(id) do
    case Integer.parse(to_string(id)) do
      {id, ""} -> id
      _ -> nil
    end
  end

  defp parse_per_page(per_page) do
    case Integer.parse(to_string(per_page)) do
      {per_page, ""} when per_page in @per_page_options -> per_page
      _invalid -> @per_page
    end
  end

  defp total_pages(0, _per_page), do: 1
  defp total_pages(total_count, per_page), do: div(total_count + per_page - 1, per_page)

  defp clamp(value, min, max), do: value |> max(min) |> min(max)

  defp sort_icon(field, sort_by, "asc") when field == sort_by, do: "hero-chevron-up"
  defp sort_icon(field, sort_by, "desc") when field == sort_by, do: "hero-chevron-down"
  defp sort_icon(_field, _sort_by, _sort_dir), do: "hero-chevron-up-down"

  defp initials(name) do
    name
    |> to_string()
    |> String.split()
    |> Enum.map(&String.first/1)
    |> Enum.reject(&is_nil/1)
    |> Enum.take(2)
    |> Enum.join()
    |> String.upcase()
    |> case do
      "" -> "CR"
      value -> value
    end
  end

  defp format_datetime(nil), do: "-"

  defp format_datetime(%DateTime{} = datetime) do
    Calendar.strftime(datetime, "%d/%m/%Y %H:%M:%S")
  end

  defp format_datetime(%NaiveDateTime{} = datetime) do
    Calendar.strftime(datetime, "%d/%m/%Y %H:%M:%S")
  end

  defp format_date(nil), do: "-"

  defp format_date(%Date{} = date) do
    Calendar.strftime(date, "%d/%m/%Y")
  end

  defp active_status?(status), do: status in ["A", "active", "Active"]
  defp deleted_status?(status), do: status in ["DEL", "deleted", "Deleted"]
  defp transferred?(church_register), do: church_register.transfer_status == "transferred"
  defp transfer_status_label("transferred"), do: "Transferred"
  defp transfer_status_label(_status), do: "Available"

  defp status_label(status) do
    cond do
      active_status?(status) -> "Active"
      deleted_status?(status) -> "Deleted"
      true -> "Inactive"
    end
  end

  defp modal_subtitle(:new), do: "Create a church register record without leaving the list."
  defp modal_subtitle(:edit), do: "Update the record; checker is set from your login."

  defp modal_subtitle(:transfer),
    do: "Move this member to another area, district, or congregation."

  defp modal_subtitle(:view), do: "Review membership, sacrament, and audit details."
  defp modal_subtitle(_action), do: nil

  defp modal_icon(:new), do: "hero-plus"
  defp modal_icon(:edit), do: "hero-pencil-square"
  defp modal_icon(:transfer), do: "hero-arrow-path-rounded-square"
  defp modal_icon(:view), do: "hero-eye"
  defp modal_icon(_action), do: "hero-building-library"

  defp input_class(focus_classes) do
    "w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] #{focus_classes}"
  end

  defp member_number_preview(nil), do: "Auto generated"
  defp member_number_preview(""), do: "Auto generated"
  defp member_number_preview(value), do: value

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value
end
