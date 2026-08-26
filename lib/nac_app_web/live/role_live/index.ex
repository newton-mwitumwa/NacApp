defmodule NacAppWeb.RoleLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.RoleService
  alias NacApp.RoleService.Role
  alias NacApp.User
  alias NacAppWeb.UserAuth

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 200, 500, 1000, 2000, 5000, 10000]
  @sortable_fields ~w(role_name role is_stuff created_by updated_by status inserted_at updated_at)

  @managed_table_permissions [
    {"Apostle areas", "apostle_area"},
    {"Apostle districts", "apostle_district"},
    {"Apostle sub-districts", "apostle_sub_district"},
    {"Congregations", "congregation"},
    {"Ministers", "minister"},
    {"Region register", "region"},
    {"Attendance register", "attendance_register"},
    {"Apostle area register", "apostle_area_register"},
    {"Apostle district register", "apostle_district_register"},
    {"Congregation register", "congregation_register"},
    {"Choir levels", "choir_level"},
    {"Church register", "church_register"},
    {"Orchestra members", "orchestra_member"},
    {"Orchestra instruments", "orchestra_instrument"},
    {"Choir groups", "choir_group"},
    {"Choir leaders", "choir_leader"},
    {"Ticket classes", "ticket_class"},
    {"Ticket allocations", "ticket_allocation"},
    {"Announcements", "announcement"},
    {"Themes", "theme"},
    {"Program events", "program_event"},
    {"Rehearsal plans", "rehearsal_plan"},
    {"Landing page history", "history_entry"},
    {"Logs", "log"},
    {"PDF music", "pdf_music"},
    {"Audio class groups", "audio_class_group"},
    {"Audio music", "audio_music"},
    {"Feedback", "feedback"}
  ]

  @permission_groups [
                       {"User roles",
                        [
                          {"is_stuff", "Administrator role"},
                          {"create_user_role", "Create role"},
                          {"update_user_role", "Update role"},
                          {"view_user_role", "View role"},
                          {"delete_user_role", "Delete role"}
                        ]},
                       {"Users",
                        [
                          {"create_user", "Create user"},
                          {"update_user", "Update user"},
                          {"view_user", "View user"},
                          {"delete_user", "Delete user"}
                        ]},
                       {"Other pages (no table menu)",
                        [
                          {"create_any_utility", "Create on an unlisted page"},
                          {"update_any_utility", "Update on an unlisted page"},
                          {"view_any_utility", "View an unlisted page"},
                          {"delete_any_utility", "Delete on an unlisted page"}
                        ]},
                       {"Reports and activity",
                        [
                          {"reports", "Reports"},
                          {"dashboard", "Dashboard"}
                        ]},
                       {"Dashboard visibility",
                        [
                          {"view_dashboard_totals", "Show total cards"},
                          {"view_dashboard_choir_analytics", "Show choir analytics"},
                          {"view_dashboard_ministers_table", "Show ministers table"},
                          {"view_dashboard_search", "Show dashboard search"},
                          {"view_dashboard_notifications", "Show notifications"}
                        ]}
                     ] ++
                       Enum.map(@managed_table_permissions, fn {label, key} ->
                         {label,
                          [
                            {"create_#{key}", "Create"},
                            {"update_#{key}", "Update"},
                            {"view_#{key}", "View table"},
                            {"delete_#{key}", "Delete"}
                          ]}
                       end)

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.record_modal
        :if={@live_action in [:new, :edit, :view]}
        title={@page_title}
        subtitle={modal_subtitle(@live_action)}
        icon={modal_icon(@live_action)}
        return_to={~p"/roles"}
        wide={@live_action != :view}
      >
        <%= if @live_action == :view do %>
          <.role_view role={@role} audit_user_names={@audit_user_names} />
        <% else %>
          <.role_form form={@form} return_to={~p"/roles"} />
        <% end %>
      </.record_modal>

      <main
        id="roles-index-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="w-full">
          <div class="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h2 class="text-3xl font-extrabold tracking-normal text-[#11152b]">
                Listing User Roles
              </h2>
              <ol class="mt-3 flex flex-wrap items-center gap-2 text-sm font-semibold text-[#8b92ad]">
                <li>
                  <.link
                    navigate={~p"/dashboard"}
                    class="text-[#5261d6] transition hover:text-[#10143b]"
                  >
                    Home
                  </.link>
                </li>
                <li class="text-[#c5cada]">/</li>
                <li class="text-[#5f6682]">Users</li>
                <li class="text-[#c5cada]">/</li>
                <li class="text-[#5f6682]">Roles</li>
              </ol>
            </div>

            <.link
              :if={can?(@current_user, "create_user_role")}
              patch={~p"/roles/new"}
              class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/20"
            >
              <.icon name="hero-plus" class="size-5" /> Create User Role
            </.link>
          </div>

          <div class="mt-7 overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
            <div class="flex flex-col gap-4 border-b border-[#eef0f7] px-5 py-5 xl:flex-row xl:items-center xl:justify-between">
              <div>
                <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                  Access control
                </p>
                <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">User roles</h3>
              </div>

              <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
                <.form for={@filter_form} id="roles-search-form" phx-change="search" class="relative">
                  <.icon
                    name="hero-magnifying-glass"
                    class="pointer-events-none absolute left-4 top-1/2 size-5 -translate-y-1/2 text-[#8b92ad]"
                  />
                  <.input
                    field={@filter_form[:q]}
                    type="search"
                    autocomplete="off"
                    placeholder="Search roles..."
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
              <table class="w-full min-w-[68rem] text-left text-sm">
                <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                  <tr>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="role_name"
                        label="Name"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="role"
                        label="Role Description"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="is_stuff"
                        label="Role"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="created_by"
                        label="Maker"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="updated_by"
                        label="Checker"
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
                <tbody id="roles" phx-update="stream" class="divide-y divide-[#eef0f7]">
                  <tr id="roles-empty" class="hidden only:table-row">
                    <td colspan="7" class="px-5 py-12 text-center text-sm font-bold text-[#8b92ad]">
                      No roles found.
                    </td>
                  </tr>
                  <tr
                    :for={{id, role} <- @streams.roles}
                    id={id}
                    class="transition hover:bg-[#fafbff]"
                  >
                    <td class="px-5 py-4">
                      <div class="flex items-center gap-3">
                        <span class="grid size-10 shrink-0 place-items-center rounded-full bg-[#eef1ff] text-sm font-extrabold text-[#5261d6]">
                          {initials(role.role_name)}
                        </span>
                        <div>
                          <p class="font-extrabold text-[#151936]">{role.role_name}</p>
                          <p class="mt-0.5 text-xs font-semibold text-[#8b92ad]">ID #{role.id}</p>
                        </div>
                      </div>
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">{blank(role.role)}</td>
                    <td class="px-5 py-4">
                      <span class={[
                        "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                        admin_role?(role) && "bg-[#eef1ff] text-[#5261d6]",
                        !admin_role?(role) && "bg-[#f4f6fb] text-[#626987]"
                      ]}>
                        {role_type_label(role)}
                      </span>
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {audit_name(@audit_user_names, role.created_by)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {audit_name(@audit_user_names, role.updated_by)}
                    </td>
                    <td class="px-5 py-4">
                      <span class={[
                        "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                        active_status?(role.status) && "bg-[#eafaf0] text-[#159a50]",
                        !active_status?(role.status) && "bg-[#eef4ff] text-[#4171d6]"
                      ]}>
                        {status_label(role.status)}
                      </span>
                    </td>
                    <td class="px-5 py-4">
                      <details class="relative">
                        <summary class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white shadow-[0_10px_20px_rgba(82,97,214,0.2)] transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden">
                          Options <.icon name="hero-chevron-down" class="size-4" />
                        </summary>
                        <div class="absolute right-0 z-20 mt-2 w-40 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                          <.link
                            :if={can?(@current_user, "view_user_role")}
                            patch={~p"/roles/#{role}/view"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-eye" class="size-4" /> View
                          </.link>
                          <.link
                            :if={can?(@current_user, "update_user_role")}
                            patch={~p"/roles/#{role}/edit"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-pencil-square" class="size-4" /> Edit
                          </.link>
                          <.link
                            :if={
                              active_status?(role.status) and can?(@current_user, "update_user_role")
                            }
                            phx-click="deactivate"
                            phx-value-id={role.id}
                            data-confirm="Deactivate this role?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#d88400] transition hover:bg-[#fff7e8]"
                          >
                            <.icon name="hero-no-symbol" class="size-4" /> Deactivate
                          </.link>
                          <.link
                            :if={
                              !active_status?(role.status) and can?(@current_user, "update_user_role")
                            }
                            phx-click="active"
                            phx-value-id={role.id}
                            data-confirm="Activate this role?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#159a50] transition hover:bg-[#eafaf0]"
                          >
                            <.icon name="hero-check-circle" class="size-4" /> Activate
                          </.link>
                          <.link
                            :if={can?(@current_user, "delete_user_role")}
                            phx-click="delete"
                            phx-value-id={role.id}
                            data-confirm="Delete this role?"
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
                id="role-per-page-form"
                phx-change="per_page"
                class="flex items-center gap-2"
              >
                <label for="role-per-page" class="text-sm font-bold text-[#727997]">
                  Rows
                </label>
                <select
                  id="role-per-page"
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
                  id="roles-prev-page"
                  type="button"
                  phx-click="page"
                  phx-value-page={@page - 1}
                  disabled={@page <= 1}
                  class="inline-flex items-center gap-2 rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
                >
                  <.icon name="hero-chevron-left" class="size-4" /> Previous
                </button>
                <button
                  id="roles-next-page"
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
     |> assign(:page_title, "Listing User Roles")
     |> assign(:role, nil)
     |> assign(:form, nil)
     |> assign(:audit_user_names, %{})
     |> assign(:search, "")
     |> assign(:sort_by, "inserted_at")
     |> assign(:sort_dir, "desc")
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> load_roles()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, authorize_apply_action(socket, socket.assigns.live_action, params)}
  end

  defp authorize_apply_action(socket, action, params) do
    permission = action_permission(action)

    if can?(socket.assigns.current_user, permission) do
      apply_action(socket, action, params)
    else
      socket
      |> put_flash(:error, "You are not authorized to perform that role action.")
      |> push_patch(to: ~p"/roles")
    end
  end

  defp apply_action(socket, :new, _params) do
    role = %Role{status: "D", rights: default_rights(), is_stuff: "false"}

    socket
    |> assign(:page_title, "Create Role")
    |> assign(:role, role)
    |> assign(:form, to_form(RoleService.change_role(role)))
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    role = RoleService.get_role!(id)

    socket
    |> assign(:page_title, "Edit Role")
    |> assign(:role, role)
    |> merge_audit_user_names([role])
    |> assign(:form, to_form(RoleService.change_role(role)))
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    role = RoleService.get_role!(id)

    socket
    |> assign(:page_title, "View Role")
    |> assign(:role, role)
    |> merge_audit_user_names([role])
    |> assign(:form, nil)
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Listing User Roles")
    |> assign(:role, nil)
    |> assign(:form, nil)
  end

  defp action_permission(:new), do: "create_user_role"
  defp action_permission(:edit), do: "update_user_role"
  defp action_permission(:view), do: "view_user_role"
  defp action_permission(:index), do: "view_user_role"
  defp action_permission(_action), do: "view_user_role"

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    if !can?(socket.assigns.current_user, "delete_user_role") do
      {:noreply, put_flash(socket, :error, "You are not authorized to delete roles.")}
    else
      {:ok, _} = RoleService.soft_delete_role(id, UserAuth.current_user_id(socket))

      {:noreply,
       socket
       |> put_flash(:info, "Role deleted successfully")
       |> load_roles()}
    end
  end

  @impl true
  def handle_event("active", %{"id" => id}, socket) do
    if !can?(socket.assigns.current_user, "update_user_role") do
      {:noreply, put_flash(socket, :error, "You are not authorized to update roles.")}
    else
      {:ok, _} = RoleService.activate_role(id, UserAuth.current_user_id(socket))

      {:noreply,
       socket
       |> put_flash(:info, "Role activated successfully")
       |> load_roles()}
    end
  end

  @impl true
  def handle_event("deactivate", %{"id" => id}, socket) do
    if !can?(socket.assigns.current_user, "update_user_role") do
      {:noreply, put_flash(socket, :error, "You are not authorized to update roles.")}
    else
      {:ok, _} = RoleService.deactivate_role(id, UserAuth.current_user_id(socket))

      {:noreply,
       socket
       |> put_flash(:info, "Role deactivated successfully")
       |> load_roles()}
    end
  end

  @impl true
  def handle_event("validate", %{"role" => params}, socket) do
    params = normalize_role_params(params)
    changeset = RoleService.change_role(socket.assigns.role, params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"role" => params}, socket) do
    if !can?(socket.assigns.current_user, action_permission(socket.assigns.live_action)) do
      {:noreply, put_flash(socket, :error, "You are not authorized to save roles.")}
    else
      save_role(socket, socket.assigns.live_action, params)
    end
  end

  @impl true
  def handle_event("search", %{"filter" => %{"q" => search}}, socket) do
    {:noreply,
     socket
     |> assign(:search, search)
     |> assign(:page, 1)
     |> load_roles()}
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
     |> load_roles()}
  end

  def handle_event("sort", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("page", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(:page, parse_page(page))
     |> load_roles()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_roles()}
  end

  def handle_event("per_page", %{"per_page" => per_page}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_roles()}
  end

  defp save_role(socket, :edit, params) do
    params =
      params
      |> normalize_role_params()
      |> UserAuth.put_current_user_audit_attrs(socket, :update)

    case RoleService.update_role(socket.assigns.role, params) do
      {:ok, _role} ->
        {:noreply,
         socket
         |> put_flash(:info, "Role updated successfully")
         |> load_roles()
         |> push_patch(to: ~p"/roles")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_role(socket, :new, params) do
    params =
      params
      |> normalize_role_params()
      |> UserAuth.put_current_user_audit_attrs(socket, :create)

    case RoleService.create_role(params) do
      {:ok, _role} ->
        {:noreply,
         socket
         |> put_flash(:info, "Role created successfully")
         |> load_roles()
         |> push_patch(to: ~p"/roles")}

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

  defp role_form(assigns) do
    assigns = assign(assigns, :permission_groups, @permission_groups)

    ~H"""
    <.form for={@form} id="role-form" phx-change="validate" phx-submit="save" class="space-y-6">
      <div class="hidden">
        <.input field={@form[:created_by]} type="number" />
        <.input field={@form[:updated_by]} type="number" />
        <.input field={@form[:status]} type="text" />
        <.input field={@form[:is_stuff]} type="text" />
      </div>

      <div class="grid gap-5 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 sm:grid-cols-2 sm:p-5">
        <.input
          field={@form[:role_name]}
          type="text"
          label="Role name"
          placeholder="e.g. Choir Administrator"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:role]}
          type="text"
          label="Role description"
          placeholder="Describe what this role manages"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#159a50] focus:ring-4 focus:ring-[#159a50]/15"
        />
      </div>

      <div class="rounded-xl border border-[#edf0f7] bg-white p-4 sm:p-5">
        <div class="flex flex-col gap-1 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p class="text-xs font-extrabold uppercase tracking-[0.16em] text-[#5261d6]">
              Permissions
            </p>
            <h3 class="mt-1 text-base font-extrabold text-[#11152b]">Access rights</h3>
          </div>
          <p class="text-sm font-semibold text-[#8b92ad]">Choose Yes to grant a right.</p>
        </div>

        <div class="mt-5 grid gap-4 lg:grid-cols-2">
          <div
            :for={{group_label, permissions} <- @permission_groups}
            class="rounded-xl border border-[#eef0f7] bg-[#fcfdff] p-4"
          >
            <p class="text-sm font-extrabold text-[#11152b]">{group_label}</p>
            <div class="mt-4 grid gap-3">
              <label
                :for={{key, label} <- permissions}
                class="flex items-center justify-between gap-4 rounded-lg border border-[#edf0f7] bg-white px-3 py-2.5"
              >
                <span class="text-sm font-bold text-[#4e5570]">{label}</span>
                <select
                  name={"role[rights][#{key}]"}
                  class="rounded-lg border border-[#dce3ef] bg-white px-3 py-2 text-sm font-extrabold text-[#11152b] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
                >
                  <option value="false" selected={right_value(@form, key) != "true"}>No</option>
                  <option value="true" selected={right_value(@form, key) == "true"}>Yes</option>
                </select>
              </label>
            </div>
          </div>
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
          <.icon name="hero-check" class="size-5" /> Save Role
        </.button>
      </footer>
    </.form>
    """
  end

  attr :role, :any, required: true
  attr :audit_user_names, :map, required: true

  defp role_view(assigns) do
    assigns = assign(assigns, :permission_groups, @permission_groups)

    ~H"""
    <div class="space-y-5">
      <div class="grid gap-4 sm:grid-cols-2">
        <.detail label="Role name" value={@role.role_name} />
        <.detail label="Role description" value={@role.role} />
        <.detail label="Role" value={role_type_label(@role)} />
        <.detail label="Status" value={status_label(@role.status)} />
        <.detail label="Maker" value={audit_name(@audit_user_names, @role.created_by)} />
        <.detail label="Checker" value={audit_name(@audit_user_names, @role.updated_by)} />
        <.detail label="Date Created" value={format_datetime(@role.inserted_at)} />
        <.detail label="Last Modified" value={format_datetime(@role.updated_at)} />
      </div>

      <div class="rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4">
        <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#8b92ad]">
          Permissions
        </p>
        <div class="mt-4 grid gap-4 lg:grid-cols-2">
          <div
            :for={{group_label, permissions} <- @permission_groups}
            class="rounded-xl border border-[#edf0f7] bg-white p-4"
          >
            <p class="text-sm font-extrabold text-[#11152b]">{group_label}</p>
            <div class="mt-3 flex flex-wrap gap-2">
              <span
                :for={{key, label} <- permissions}
                class={[
                  "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                  right_enabled?(@role, key) && "bg-[#eafaf0] text-[#159a50]",
                  !right_enabled?(@role, key) && "bg-[#f4f6fb] text-[#8b92ad]"
                ]}
              >
                {label}: {if(right_enabled?(@role, key), do: "Yes", else: "No")}
              </span>
            </div>
          </div>
        </div>
      </div>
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

  defp load_roles(socket) do
    roles =
      RoleService.list_roles()
      |> Enum.reject(&deleted_status?(&1.status))
      |> filter_roles(socket.assigns.search)
      |> sort_roles(socket.assigns.sort_by, socket.assigns.sort_dir)

    total_count = length(roles)
    total_pages = total_pages(total_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    page_roles =
      roles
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
    |> assign(:audit_user_names, audit_user_names(page_roles))
    |> stream(:roles, page_roles, reset: true)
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

  defp filter_roles(roles, search) do
    search = search |> to_string() |> String.trim() |> String.downcase()

    if search == "" do
      roles
    else
      Enum.filter(roles, fn role ->
        [
          role.role_name,
          role.role,
          role_type_label(role),
          role.created_by,
          role.updated_by,
          role.status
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

  defp sort_roles(roles, sort_by, sort_dir) do
    sorted = Enum.sort_by(roles, &sort_value(&1, sort_by))

    if sort_dir == "desc", do: Enum.reverse(sorted), else: sorted
  end

  defp sort_value(role, "role_name"), do: normalize(role.role_name)
  defp sort_value(role, "role"), do: normalize(role.role)
  defp sort_value(role, "is_stuff"), do: normalize(role.is_stuff)
  defp sort_value(role, "created_by"), do: role.created_by || 0
  defp sort_value(role, "updated_by"), do: role.updated_by || 0
  defp sort_value(role, "status"), do: normalize(role.status)
  defp sort_value(role, "inserted_at"), do: role.inserted_at || ~U[1970-01-01 00:00:00Z]
  defp sort_value(role, "updated_at"), do: role.updated_at || ~U[1970-01-01 00:00:00Z]
  defp sort_value(role, _sort_by), do: role.id || 0

  defp normalize_role_params(params) do
    rights =
      params
      |> Map.get("rights", %{})
      |> Map.merge(default_rights(), fn _key, incoming, _default -> incoming end)

    params
    |> Map.put("rights", rights)
    |> Map.put("is_stuff", Map.get(rights, "is_stuff", "false"))
  end

  defp default_rights do
    @permission_groups
    |> Enum.flat_map(fn {_group, permissions} -> permissions end)
    |> Map.new(fn {key, _label} -> {key, "false"} end)
  end

  defp right_value(form, key) do
    rights =
      form.source
      |> Ecto.Changeset.get_field(:rights)
      |> case do
        nil -> %{}
        rights -> rights
      end

    if enabled_right_value?(Map.get(rights, key)), do: "true", else: "false"
  end

  defp right_enabled?(role, key), do: enabled_right_value?(Map.get(role.rights || %{}, key))

  defp admin_role?(role),
    do: enabled_right_value?(role.is_stuff) or right_enabled?(role, "is_stuff")

  defp enabled_right_value?(value) do
    value
    |> to_string()
    |> String.trim()
    |> String.downcase()
    |> Kernel.in(["true", "yes", "1"])
  end

  defp role_type_label(role), do: if(admin_role?(role), do: "Admin", else: "Staff")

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
      "" -> "R"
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

  defp modal_subtitle(:new),
    do: "Create a role and assign access rights without leaving the list."

  defp modal_subtitle(:edit), do: "Update role details; checker is set from your login."
  defp modal_subtitle(:view), do: "Review role details, permissions, and audit fields."
  defp modal_subtitle(_action), do: nil

  defp modal_icon(:new), do: "hero-plus"
  defp modal_icon(:edit), do: "hero-pencil-square"
  defp modal_icon(:view), do: "hero-eye"
  defp modal_icon(_action), do: "hero-window"

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value
end
