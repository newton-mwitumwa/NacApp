defmodule NacAppWeb.ChoirLeaderLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.Apostlearea
  alias NacApp.ApostledistrictService
  alias NacApp.ChoirGroupService
  alias NacApp.ChoirLeaderService
  alias NacApp.ChoirLeaderService.ChoirLeader
  alias NacApp.CongregationService
  alias NacApp.User
  alias NacAppWeb.UserAuth

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 200, 500, 1000, 2000, 5000, 10000]
  @sortable_fields ~w(name choir_group apostle_area apostle_district congregation position created_by updated_by status inserted_at updated_at)

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.record_modal
        :if={@live_action in [:new, :edit, :view]}
        title={@page_title}
        subtitle={modal_subtitle(@live_action)}
        icon={modal_icon(@live_action)}
        return_to={~p"/choir_leader_management"}
        wide={@live_action != :view}
      >
        <%= if @live_action == :view do %>
          <.choir_leader_view
            choir_leader={@choir_leader}
            choir_group_names={@choir_group_names}
            apostle_area_names={@apostle_area_names}
            apostle_district_names={@apostle_district_names}
            congregation_names={@congregation_names}
            audit_user_names={@audit_user_names}
          />
        <% else %>
          <.choir_leader_form
            form={@form}
            return_to={~p"/choir_leader_management"}
            choir_group_options={@choir_group_options}
            apostle_area_options={@apostle_area_options}
            apostle_district_options={@apostle_district_options}
            congregation_options={@congregation_options}
          />
        <% end %>
      </.record_modal>

      <main
        id="choir-leaders-index-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="w-full">
          <div class="page-header flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h2 class="main-content-title text-3xl font-extrabold tracking-normal text-[#11152b]">
                Choir Leaders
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
                <li class="breadcrumb-item active text-[#5f6682]" aria-current="page">
                  Music Leaders
                </li>
                <li class="text-[#c5cada]">/</li>
                <li class="breadcrumb-item active text-[#5f6682]" aria-current="page">
                  Choir Leaders
                </li>
              </ol>
            </div>

            <.link
              patch={~p"/choir_leader_management/new"}
              class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/20"
            >
              <.icon name="hero-plus" class="size-5" /> New Choir Leader
            </.link>
          </div>

          <div class="mt-7 overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
            <div class="flex flex-col gap-4 border-b border-[#eef0f7] px-5 py-5 xl:flex-row xl:items-center xl:justify-between">
              <div>
                <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                  Music leaders
                </p>
                <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">
                  Choir leader maintenance
                </h3>
              </div>

              <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
                <.form
                  for={@filter_form}
                  id="choir-leaders-search-form"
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
                    placeholder="Search choir leaders..."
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
              <table id="choir-leaders-table" class="w-full min-w-[82rem] text-left text-sm">
                <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                  <tr>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="name"
                        label="Leader"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="choir_group"
                        label="Choir Group"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="apostle_area"
                        label="Apostle Area"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="apostle_district"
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
                        field="position"
                        label="Position"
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
                <tbody id="choir-leaders" phx-update="stream" class="divide-y divide-[#eef0f7]">
                  <tr id="choir-leaders-empty" class="hidden only:table-row">
                    <td colspan="8" class="px-5 py-12 text-center text-sm font-bold text-[#8b92ad]">
                      No choir leaders found.
                    </td>
                  </tr>
                  <tr
                    :for={{id, choir_leader} <- @streams.choir_leaders}
                    id={id}
                    class="transition hover:bg-[#fafbff]"
                  >
                    <td class="px-5 py-4">
                      <div class="flex items-center gap-3">
                        <span class="grid size-10 shrink-0 place-items-center rounded-full bg-[#eef1ff] text-sm font-extrabold text-[#5261d6]">
                          {initials(full_name(choir_leader))}
                        </span>
                        <div>
                          <p class="font-extrabold text-[#151936]">{full_name(choir_leader)}</p>
                          <p class="mt-0.5 text-xs font-semibold text-[#8b92ad]">
                            ID #{choir_leader.id}
                          </p>
                        </div>
                      </div>
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {choir_group_name(@choir_group_names, choir_leader.choir_group_id)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {apostle_area_name(@apostle_area_names, choir_leader.apostle_area_id)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {apostle_district_name(
                        @apostle_district_names,
                        choir_leader.apostle_district_id
                      )}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {congregation_name(@congregation_names, choir_leader.congrgation_id)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">{choir_leader.position}</td>
                    <td class="px-5 py-4">
                      <span class={[
                        "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                        active_status?(choir_leader.status) && "bg-[#eafaf0] text-[#159a50]",
                        !active_status?(choir_leader.status) && "bg-[#eef4ff] text-[#4171d6]"
                      ]}>
                        {status_label(choir_leader.status)}
                      </span>
                    </td>
                    <td class="px-5 py-4">
                      <details class="relative">
                        <summary class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white shadow-[0_10px_20px_rgba(82,97,214,0.2)] transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden">
                          Options <.icon name="hero-chevron-down" class="size-4" />
                        </summary>
                        <div class="absolute right-0 z-20 mt-2 w-40 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                          <.link
                            patch={~p"/choir_leader_management/#{choir_leader}/view"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-eye" class="size-4" /> View
                          </.link>
                          <.link
                            patch={~p"/choir_leader_management/#{choir_leader}/edit"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-pencil-square" class="size-4" /> Edit
                          </.link>
                          <.link
                            :if={active_status?(choir_leader.status)}
                            phx-click="deactivate"
                            phx-value-id={choir_leader.id}
                            data-confirm="Deactivate this choir leader?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#d88400] transition hover:bg-[#fff7e8]"
                          >
                            <.icon name="hero-no-symbol" class="size-4" /> Deactivate
                          </.link>
                          <.link
                            :if={!active_status?(choir_leader.status)}
                            phx-click="active"
                            phx-value-id={choir_leader.id}
                            data-confirm="Activate this choir leader?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#159a50] transition hover:bg-[#eafaf0]"
                          >
                            <.icon name="hero-check-circle" class="size-4" /> Activate
                          </.link>
                          <.link
                            phx-click="delete"
                            phx-value-id={choir_leader.id}
                            data-confirm="Delete this choir leader?"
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
                id="choir-leader-per-page-form"
                phx-change="per_page"
                class="flex items-center gap-2"
              >
                <label for="choir-leader-per-page" class="text-sm font-bold text-[#727997]">
                  Rows
                </label>
                <select
                  id="choir-leader-per-page"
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
                  id="choir-leaders-prev-page"
                  type="button"
                  phx-click="page"
                  phx-value-page={@page - 1}
                  disabled={@page <= 1}
                  class="inline-flex items-center gap-2 rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
                >
                  <.icon name="hero-chevron-left" class="size-4" /> Previous
                </button>
                <button
                  id="choir-leaders-next-page"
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
     |> assign(:page_title, "Choir Leaders")
     |> assign(:choir_leader, nil)
     |> assign(:form, nil)
     |> assign(:choir_group_options, choir_group_options())
     |> assign(:apostle_area_options, apostle_area_options())
     |> assign(:apostle_district_options, apostle_district_options())
     |> assign(:congregation_options, congregation_options())
     |> assign(:choir_group_names, %{})
     |> assign(:apostle_area_names, %{})
     |> assign(:apostle_district_names, %{})
     |> assign(:congregation_names, %{})
     |> assign(:audit_user_names, %{})
     |> assign(:search, "")
     |> assign(:sort_by, "inserted_at")
     |> assign(:sort_dir, "desc")
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> load_choir_leaders()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :new, _params) do
    choir_leader = %ChoirLeader{status: "D"}

    socket
    |> assign(:page_title, "Create Choir Leader")
    |> assign(:choir_leader, choir_leader)
    |> assign(:form, to_form(ChoirLeaderService.change_choir_leader(choir_leader)))
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    choir_leader = ChoirLeaderService.get_choir_leader!(id)

    socket
    |> assign(:page_title, "Edit Choir Leader")
    |> assign(:choir_leader, choir_leader)
    |> merge_lookup_names([choir_leader])
    |> merge_audit_user_names([choir_leader])
    |> assign(:form, to_form(ChoirLeaderService.change_choir_leader(choir_leader)))
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    choir_leader = ChoirLeaderService.get_choir_leader!(id)

    socket
    |> assign(:page_title, "View Choir Leader")
    |> assign(:choir_leader, choir_leader)
    |> merge_lookup_names([choir_leader])
    |> merge_audit_user_names([choir_leader])
    |> assign(:form, nil)
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Choir Leaders")
    |> assign(:choir_leader, nil)
    |> assign(:form, nil)
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    {:ok, _} = ChoirLeaderService.soft_delete_choir_leader(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Choir leader deleted successfully")
     |> load_choir_leaders()}
  end

  @impl true
  def handle_event("active", %{"id" => id}, socket) do
    {:ok, _} = ChoirLeaderService.activate_choir_leader(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Choir leader activated successfully")
     |> load_choir_leaders()}
  end

  @impl true
  def handle_event("deactivate", %{"id" => id}, socket) do
    {:ok, _} = ChoirLeaderService.deactivate_choir_leader(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Choir leader deactivated successfully")
     |> load_choir_leaders()}
  end

  @impl true
  def handle_event("validate", %{"choir_leader" => params}, socket) do
    changeset = ChoirLeaderService.change_choir_leader(socket.assigns.choir_leader, params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"choir_leader" => params}, socket) do
    save_choir_leader(socket, socket.assigns.live_action, params)
  end

  @impl true
  def handle_event("search", %{"filter" => %{"q" => search}}, socket) do
    {:noreply,
     socket
     |> assign(:search, search)
     |> assign(:page, 1)
     |> load_choir_leaders()}
  end

  @impl true
  def handle_event("sort", %{"field" => field}, socket) when field in @sortable_fields do
    sort_dir =
      if socket.assigns.sort_by == field and socket.assigns.sort_dir == "asc" do
        "desc"
      else
        "asc"
      end

    {:noreply,
     socket
     |> assign(:sort_by, field)
     |> assign(:sort_dir, sort_dir)
     |> assign(:page, 1)
     |> load_choir_leaders()}
  end

  def handle_event("sort", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("page", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(:page, parse_page(page))
     |> load_choir_leaders()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_choir_leaders()}
  end

  def handle_event("per_page", %{"per_page" => per_page}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_choir_leaders()}
  end

  defp save_choir_leader(socket, :edit, params) do
    params = UserAuth.put_current_user_audit_attrs(params, socket, :update)

    case ChoirLeaderService.update_choir_leader(socket.assigns.choir_leader, params) do
      {:ok, _choir_leader} ->
        {:noreply,
         socket
         |> put_flash(:info, "Choir leader updated successfully")
         |> load_choir_leaders()
         |> push_patch(to: ~p"/choir_leader_management")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_choir_leader(socket, :new, params) do
    current_user_id = UserAuth.current_user_id(socket)

    params =
      params
      |> UserAuth.put_current_user_audit_attrs(socket, :create)
      |> Map.put("updated_by", current_user_id)

    case ChoirLeaderService.create_choir_leader(params) do
      {:ok, _choir_leader} ->
        {:noreply,
         socket
         |> put_flash(:info, "Choir leader created successfully")
         |> load_choir_leaders()
         |> push_patch(to: ~p"/choir_leader_management")}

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
  attr :choir_group_options, :list, required: true
  attr :apostle_area_options, :list, required: true
  attr :apostle_district_options, :list, required: true
  attr :congregation_options, :list, required: true

  defp choir_leader_form(assigns) do
    ~H"""
    <.form
      for={@form}
      id="choir-leader-form"
      phx-change="validate"
      phx-submit="save"
      class="space-y-6"
    >
      <div class="hidden">
        <.input field={@form[:created_by]} type="number" />
        <.input field={@form[:updated_by]} type="number" />
        <.input field={@form[:status]} type="text" />
      </div>

      <div class="grid gap-5 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 sm:grid-cols-2 sm:p-5">
        <.input
          field={@form[:choir_group_id]}
          type="select"
          label="Choir group"
          prompt="Select choir group"
          options={@choir_group_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:position]}
          type="text"
          label="Position"
          placeholder="e.g. Conductor"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#159a50] focus:ring-4 focus:ring-[#159a50]/15"
        />
        <.input
          field={@form[:first_name]}
          type="text"
          label="First name"
          placeholder="e.g. John"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#159a50] focus:ring-4 focus:ring-[#159a50]/15"
        />
        <.input
          field={@form[:last_name]}
          type="text"
          label="Last name"
          placeholder="e.g. Banda"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#159a50] focus:ring-4 focus:ring-[#159a50]/15"
        />
        <.input
          field={@form[:apostle_area_id]}
          type="select"
          label="Apostle area"
          prompt="Select apostle area"
          options={@apostle_area_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:apostle_district_id]}
          type="select"
          label="District"
          prompt="Select district"
          options={@apostle_district_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <div class="sm:col-span-2">
          <.input
            field={@form[:congrgation_id]}
            type="select"
            label="Congregation"
            prompt="Select congregation"
            options={@congregation_options}
            class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#ff9818] focus:ring-4 focus:ring-[#ff9818]/15"
          />
        </div>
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
          <.icon name="hero-check" class="size-5" /> Save Choir Leader
        </.button>
      </footer>
    </.form>
    """
  end

  attr :choir_leader, :any, required: true
  attr :choir_group_names, :map, required: true
  attr :apostle_area_names, :map, required: true
  attr :apostle_district_names, :map, required: true
  attr :congregation_names, :map, required: true
  attr :audit_user_names, :map, required: true

  defp choir_leader_view(assigns) do
    ~H"""
    <div class="grid gap-4 sm:grid-cols-2">
      <.detail label="Leader" value={full_name(@choir_leader)} />
      <.detail label="Position" value={@choir_leader.position} />
      <.detail
        label="Choir Group"
        value={choir_group_name(@choir_group_names, @choir_leader.choir_group_id)}
      />
      <.detail
        label="Apostle Area"
        value={apostle_area_name(@apostle_area_names, @choir_leader.apostle_area_id)}
      />
      <.detail
        label="District"
        value={apostle_district_name(@apostle_district_names, @choir_leader.apostle_district_id)}
      />
      <.detail
        label="Congregation"
        value={congregation_name(@congregation_names, @choir_leader.congrgation_id)}
      />
      <.detail label="Status" value={status_label(@choir_leader.status)} />
      <.detail label="Maker" value={audit_name(@audit_user_names, @choir_leader.created_by)} />
      <.detail label="Checker" value={audit_name(@audit_user_names, @choir_leader.updated_by)} />
      <.detail label="Date Created" value={format_datetime(@choir_leader.inserted_at)} />
      <.detail label="Last Modified" value={format_datetime(@choir_leader.updated_at)} />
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

  defp load_choir_leaders(socket) do
    choir_leaders =
      ChoirLeaderService.list_choirleaders()
      |> Enum.reject(&deleted_status?(&1.status))

    lookup_names = lookup_name_maps(choir_leaders)

    choir_leaders =
      choir_leaders
      |> filter_choir_leaders(socket.assigns.search, lookup_names)
      |> sort_choir_leaders(socket.assigns.sort_by, socket.assigns.sort_dir, lookup_names)

    total_count = length(choir_leaders)
    total_pages = total_pages(total_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    page_choir_leaders =
      choir_leaders
      |> Enum.drop((page - 1) * socket.assigns.per_page)
      |> Enum.take(socket.assigns.per_page)

    socket
    |> assign(:filter_form, to_form(%{"q" => socket.assigns.search}, as: :filter))
    |> assign(:total_count, total_count)
    |> assign(:total_pages, total_pages)
    |> assign(:page, page)
    |> assign(
      :per_page_form,
      to_form(%{"value" => Integer.to_string(socket.assigns.per_page)}, as: :per_page)
    )
    |> assign_lookup_names(lookup_names)
    |> assign(:audit_user_names, audit_user_names(page_choir_leaders))
    |> stream(:choir_leaders, page_choir_leaders, reset: true)
  end

  defp merge_lookup_names(socket, records) do
    names = lookup_name_maps(records)

    socket
    |> assign(
      :choir_group_names,
      Map.merge(socket.assigns[:choir_group_names] || %{}, names.choir_group_names)
    )
    |> assign(
      :apostle_area_names,
      Map.merge(socket.assigns[:apostle_area_names] || %{}, names.apostle_area_names)
    )
    |> assign(
      :apostle_district_names,
      Map.merge(socket.assigns[:apostle_district_names] || %{}, names.apostle_district_names)
    )
    |> assign(
      :congregation_names,
      Map.merge(socket.assigns[:congregation_names] || %{}, names.congregation_names)
    )
  end

  defp assign_lookup_names(socket, names) do
    socket
    |> assign(:choir_group_names, names.choir_group_names)
    |> assign(:apostle_area_names, names.apostle_area_names)
    |> assign(:apostle_district_names, names.apostle_district_names)
    |> assign(:congregation_names, names.congregation_names)
  end

  defp lookup_name_maps(records) do
    %{
      choir_group_names: choir_group_name_map(Enum.map(records, & &1.choir_group_id)),
      apostle_area_names:
        Apostlearea.apostlearea_name_map(Enum.map(records, & &1.apostle_area_id)),
      apostle_district_names:
        ApostledistrictService.apostledistrict_name_map(
          Enum.map(records, & &1.apostle_district_id)
        ),
      congregation_names:
        CongregationService.congregation_name_map(Enum.map(records, & &1.congrgation_id))
    }
  end

  defp merge_audit_user_names(socket, records) do
    assign(
      socket,
      :audit_user_names,
      Map.merge(socket.assigns[:audit_user_names] || %{}, audit_user_names(records))
    )
  end

  defp audit_user_names(records) do
    records
    |> Enum.flat_map(&[&1.created_by, &1.updated_by])
    |> User.user_name_map()
  end

  defp audit_name(_names, nil), do: "-"
  defp audit_name(names, id), do: Map.get(names, id, "User #{id}")

  defp choir_group_name(_names, nil), do: "-"
  defp choir_group_name(names, id), do: Map.get(names, id, "Choir Group #{id}")

  defp apostle_area_name(_names, nil), do: "-"
  defp apostle_area_name(names, id), do: Map.get(names, id, "Apostle Area #{id}")

  defp apostle_district_name(_names, nil), do: "-"
  defp apostle_district_name(names, id), do: Map.get(names, id, "District #{id}")

  defp congregation_name(_names, nil), do: "-"
  defp congregation_name(names, id), do: Map.get(names, id, "Congregation #{id}")

  defp choir_group_options do
    ChoirGroupService.list_choirgroups()
    |> Enum.reject(&deleted_status?(&1.status))
    |> Enum.sort_by(&normalize(&1.group_name))
    |> Enum.map(&{&1.group_name, &1.id})
  end

  defp apostle_area_options do
    Apostlearea.list_apostlearea()
    |> Enum.reject(&deleted_status?(&1.status))
    |> Enum.sort_by(&normalize(&1.apostlearea_name))
    |> Enum.map(&{&1.apostlearea_name, &1.id})
  end

  defp apostle_district_options do
    ApostledistrictService.list_apostledistricts()
    |> Enum.reject(&deleted_status?(&1.status))
    |> Enum.sort_by(&normalize(&1.apostledistrict_name))
    |> Enum.map(&{&1.apostledistrict_name, &1.id})
  end

  defp congregation_options do
    CongregationService.list_congregations()
    |> Enum.reject(&deleted_status?(&1.status))
    |> Enum.sort_by(&normalize(&1.congrgation_name))
    |> Enum.map(&{&1.congrgation_name, &1.id})
  end

  defp choir_group_name_map(ids) do
    ids =
      ids
      |> List.wrap()
      |> Enum.reject(&is_nil/1)
      |> MapSet.new()

    ChoirGroupService.list_choirgroups()
    |> Enum.filter(&MapSet.member?(ids, &1.id))
    |> Enum.map(&{&1.id, &1.group_name})
    |> Map.new()
  end

  defp filter_choir_leaders(choir_leaders, search, names) do
    search = search |> to_string() |> String.trim() |> String.downcase()

    if search == "" do
      choir_leaders
    else
      Enum.filter(choir_leaders, fn choir_leader ->
        [
          full_name(choir_leader),
          choir_leader.position,
          choir_group_name(names.choir_group_names, choir_leader.choir_group_id),
          apostle_area_name(names.apostle_area_names, choir_leader.apostle_area_id),
          apostle_district_name(names.apostle_district_names, choir_leader.apostle_district_id),
          congregation_name(names.congregation_names, choir_leader.congrgation_id),
          choir_leader.status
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

  defp sort_choir_leaders(choir_leaders, sort_by, sort_dir, names) do
    sorted = Enum.sort_by(choir_leaders, &sort_value(&1, sort_by, names))

    if sort_dir == "desc", do: Enum.reverse(sorted), else: sorted
  end

  defp sort_value(choir_leader, "name", _names), do: normalize(full_name(choir_leader))

  defp sort_value(choir_leader, "choir_group", names),
    do: normalize(choir_group_name(names.choir_group_names, choir_leader.choir_group_id))

  defp sort_value(choir_leader, "apostle_area", names),
    do: normalize(apostle_area_name(names.apostle_area_names, choir_leader.apostle_area_id))

  defp sort_value(choir_leader, "apostle_district", names),
    do:
      normalize(
        apostle_district_name(names.apostle_district_names, choir_leader.apostle_district_id)
      )

  defp sort_value(choir_leader, "congregation", names),
    do: normalize(congregation_name(names.congregation_names, choir_leader.congrgation_id))

  defp sort_value(choir_leader, "position", _names), do: normalize(choir_leader.position)
  defp sort_value(choir_leader, "created_by", _names), do: choir_leader.created_by || 0
  defp sort_value(choir_leader, "updated_by", _names), do: choir_leader.updated_by || 0
  defp sort_value(choir_leader, "status", _names), do: normalize(choir_leader.status)

  defp sort_value(choir_leader, "inserted_at", _names),
    do: choir_leader.inserted_at || ~U[1970-01-01 00:00:00Z]

  defp sort_value(choir_leader, "updated_at", _names),
    do: choir_leader.updated_at || ~U[1970-01-01 00:00:00Z]

  defp sort_value(choir_leader, _sort_by, _names), do: choir_leader.id || 0

  defp full_name(%ChoirLeader{} = choir_leader) do
    [choir_leader.first_name, choir_leader.last_name]
    |> Enum.reject(&blank?/1)
    |> Enum.join(" ")
  end

  defp normalize(value), do: value |> to_string() |> String.downcase()

  defp parse_page(page) do
    case Integer.parse(to_string(page)) do
      {page, ""} -> page
      _ -> 1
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
      "" -> "CL"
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

  defp active_status?(status), do: status in ["A", "active", "Active"]
  defp deleted_status?(status), do: status in ["DEL", "deleted", "Deleted"]

  defp status_label(status) do
    cond do
      active_status?(status) -> "Active"
      deleted_status?(status) -> "Deleted"
      true -> "Inactive"
    end
  end

  defp modal_subtitle(:new), do: "Create a choir leader without leaving the list."
  defp modal_subtitle(:edit), do: "Update the choir leader; checker is set from your login."
  defp modal_subtitle(:view), do: "Review the choir leader and audit fields."
  defp modal_subtitle(_action), do: nil

  defp modal_icon(:new), do: "hero-plus"
  defp modal_icon(:edit), do: "hero-pencil-square"
  defp modal_icon(:view), do: "hero-eye"
  defp modal_icon(_action), do: "hero-window"

  defp blank?(nil), do: true
  defp blank?(""), do: true
  defp blank?(_value), do: false

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value
end
