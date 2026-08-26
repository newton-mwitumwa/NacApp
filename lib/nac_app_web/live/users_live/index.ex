defmodule NacAppWeb.UsersLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.Apostlearea
  alias NacApp.ApostledistrictService
  alias NacApp.ApostleSubdistrictService
  alias NacApp.CongregationService
  alias NacApp.MinisterService
  alias NacApp.RoleService
  alias NacApp.User
  alias NacApp.User.Users
  alias NacAppWeb.UserAuth

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 200, 500, 1000, 2000, 5000, 10000]
  @sortable_fields ~w(name email role phone status inserted_at updated_at login_attempts)

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.record_modal
        :if={@live_action in [:new, :edit, :view]}
        title={@page_title}
        subtitle={modal_subtitle(@live_action)}
        icon={modal_icon(@live_action)}
        return_to={~p"/user"}
        wide={true}
      >
        <%= if @live_action == :view do %>
          <.user_view
            users={@users}
            audit_user_names={@audit_user_names}
            role_names={@role_names}
            minister_names={@minister_names}
            district_names={@district_names}
            area_names={@area_names}
            subdistrict_names={@subdistrict_names}
            congregation_names={@congregation_names}
          />
        <% else %>
          <.user_form
            form={@form}
            action={@live_action}
            password_mode={@password_mode}
            self_service_profile={@self_service_profile}
            return_to={@return_to}
            role_options={@role_options}
            minister_options={@minister_options}
            district_options={@district_options}
            area_options={@area_options}
            subdistrict_options={@subdistrict_options}
            congregation_options={@congregation_options}
          />
        <% end %>
      </.record_modal>

      <main
        id="users-index-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="w-full">
          <div class="page-header flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h2 class="main-content-title text-3xl font-extrabold tracking-normal text-[#11152b]">
                Listing User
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
                <li class="breadcrumb-item active text-[#5f6682]" aria-current="page">Users</li>
                <li class="text-[#c5cada]">/</li>
                <li class="breadcrumb-item active text-[#5f6682]" aria-current="page">User List</li>
              </ol>
            </div>

            <div class="form-group">
              <.link
                :if={can?(@current_user, "create_user")}
                patch={~p"/user/new"}
                class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/20"
              >
                <.icon name="hero-plus" class="size-5" /> New Users
              </.link>
            </div>
          </div>

          <div class="row row-sm mt-7">
            <div class="col-lg-12">
              <div class="card custom-card overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
                <div class="card-body p-0">
                  <div class="flex flex-col gap-4 border-b border-[#eef0f7] px-5 py-5 xl:flex-row xl:items-center xl:justify-between">
                    <div>
                      <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                        User management
                      </p>
                      <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">Registered users</h3>
                    </div>

                    <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
                      <.form
                        for={@filter_form}
                        id="users-search-form"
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
                          placeholder="Search users..."
                          class="w-full rounded-full border border-[#e2e6f3] bg-[#f9faff] py-3 pl-12 pr-4 text-sm font-semibold text-[#151936] outline-none transition placeholder:text-[#9aa0b8] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10 sm:w-80"
                        />
                      </.form>

                      <div class="flex items-center gap-2 rounded-full bg-[#f5f6fb] px-4 py-3 text-sm font-bold text-[#727997]">
                        <.icon name="hero-table-cells" class="size-5 text-[#5261d6]" />
                        {@total_count} records
                      </div>
                    </div>
                  </div>

                  <div class="table-responsive max-w-full overflow-x-auto">
                    <table
                      id="dt-basic-example"
                      class="table w-full min-w-[78rem] text-left text-sm text-nowrap text-md-nowrap table-striped mg-b-0"
                    >
                      <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                        <tr>
                          <th class="px-5 py-4">
                            <.sort_button
                              field="name"
                              label="Name"
                              sort_by={@sort_by}
                              sort_dir={@sort_dir}
                            />
                          </th>
                          <th class="px-5 py-4">
                            <.sort_button
                              field="email"
                              label="Email"
                              sort_by={@sort_by}
                              sort_dir={@sort_dir}
                            />
                          </th>
                          <th class="px-5 py-4">
                            <.sort_button
                              field="role"
                              label="Role"
                              sort_by={@sort_by}
                              sort_dir={@sort_dir}
                            />
                          </th>
                          <th class="px-5 py-4">
                            <.sort_button
                              field="phone"
                              label="Phone"
                              sort_by={@sort_by}
                              sort_dir={@sort_dir}
                            />
                          </th>
                          <th class="px-5 py-4">Ministerial Position</th>
                          <th class="px-5 py-4">Church District</th>
                          <th class="px-5 py-4">Church Area</th>
                          <th class="px-5 py-4">Sub District</th>
                          <th class="px-5 py-4">Congregation</th>
                          <th class="px-5 py-4">
                            <.sort_button
                              field="login_attempts"
                              label="Login Attempts"
                              sort_by={@sort_by}
                              sort_dir={@sort_dir}
                            />
                          </th>
                          <th class="px-5 py-4">
                            <.sort_button
                              field="inserted_at"
                              label="Date Created"
                              sort_by={@sort_by}
                              sort_dir={@sort_dir}
                            />
                          </th>
                          <th class="px-5 py-4">
                            <.sort_button
                              field="updated_at"
                              label="Last Modified"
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
                      <tbody id="user" phx-update="stream" class="divide-y divide-[#eef0f7]">
                        <tr id="user-empty" class="hidden only:table-row">
                          <td
                            colspan="14"
                            class="px-5 py-12 text-center text-sm font-bold text-[#8b92ad]"
                          >
                            No users found.
                          </td>
                        </tr>
                        <tr
                          :for={{id, users} <- @streams.user}
                          id={id}
                          class="transition hover:bg-[#fafbff]"
                        >
                          <td class="px-5 py-4">
                            <div class="flex items-center gap-3">
                              <span class="grid size-10 shrink-0 place-items-center rounded-full bg-[#eef1ff] text-sm font-extrabold text-[#5261d6]">
                                {initials(users)}
                              </span>
                              <div>
                                <p class="font-extrabold text-[#151936]">
                                  {users.first_name} {users.second_name}
                                </p>
                                <p class="mt-0.5 text-xs font-semibold text-[#8b92ad]">
                                  ID #{users.id}
                                </p>
                              </div>
                            </div>
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">{users.email}</td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {role_name(@role_names, users)}
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">{users.phone_number}</td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {minister_name(@minister_names, users.ministerial_position)}
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {district_name(@district_names, users.church_district)}
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {area_name(@area_names, users.church_area)}
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {subdistrict_name(@subdistrict_names, users.church_sub_district)}
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {congregation_name(@congregation_names, users.congregation)}
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {users.login_attempts}
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {format_datetime(users.inserted_at)}
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {format_datetime(users.updated_at)}
                          </td>
                          <td class="px-5 py-4">
                            <span class={[
                              "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                              active_status?(users.status) && "bg-[#eafaf0] text-[#159a50]",
                              blocked_status?(users.status) && "bg-red-50 text-red-600",
                              inactive_status?(users.status) && "bg-[#eef4ff] text-[#4171d6]"
                            ]}>
                              {status_label(users.status)}
                            </span>
                          </td>
                          <td class="px-5 py-4">
                            <details class="relative">
                              <summary class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white shadow-[0_10px_20px_rgba(82,97,214,0.2)] transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden">
                                Options <.icon name="hero-chevron-down" class="size-4" />
                              </summary>
                              <div class="absolute right-0 z-20 mt-2 w-40 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                                <.link
                                  :if={can?(@current_user, "view_user")}
                                  patch={~p"/user/#{users}/view"}
                                  class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                                >
                                  <.icon name="hero-eye" class="size-4" /> View
                                </.link>
                                <.link
                                  :if={can?(@current_user, "update_user")}
                                  patch={~p"/user/#{users}/edit"}
                                  class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                                >
                                  <.icon name="hero-pencil-square" class="size-4" /> Edit
                                </.link>
                                <.link
                                  :if={
                                    active_status?(users.status) and
                                      can?(@current_user, "update_user")
                                  }
                                  phx-click="deactivate"
                                  phx-value-id={users.id}
                                  data-confirm="Deactivate this user?"
                                  class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#d88400] transition hover:bg-[#fff7e8]"
                                >
                                  <.icon name="hero-no-symbol" class="size-4" /> Deactivate
                                </.link>
                                <.link
                                  :if={
                                    inactive_status?(users.status) and
                                      can?(@current_user, "update_user")
                                  }
                                  phx-click="active"
                                  phx-value-id={users.id}
                                  data-confirm="Activate this user?"
                                  class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#159a50] transition hover:bg-[#eafaf0]"
                                >
                                  <.icon name="hero-check-circle" class="size-4" /> Activate
                                </.link>
                                <.link
                                  :if={
                                    blocked_status?(users.status) and
                                      admin?(@current_user)
                                  }
                                  phx-click="unblock"
                                  phx-value-id={users.id}
                                  data-confirm="Unblock this user and reset login attempts?"
                                  class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#159a50] transition hover:bg-[#eafaf0]"
                                >
                                  <.icon name="hero-lock-open" class="size-4" /> Unblock
                                </.link>
                                <.link
                                  :if={admin?(@current_user) and other_user?(@current_user, users)}
                                  phx-click="reset_password"
                                  phx-value-id={users.id}
                                  data-confirm="Reset this user's password to a generated temporary password?"
                                  class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                                >
                                  <.icon name="hero-key" class="size-4" /> Reset Password
                                </.link>
                                <.link
                                  :if={can?(@current_user, "delete_user")}
                                  phx-click="delete"
                                  phx-value-id={users.id}
                                  data-confirm="Delete this user?"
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
                    <p class="text-sm font-bold text-[#727997]">
                      Showing page {@page} of {@total_pages}
                    </p>
                    <.form
                      for={@per_page_form}
                      id="users-per-page-form"
                      phx-change="per_page"
                      class="flex items-center gap-2"
                    >
                      <label for="users-per-page" class="text-sm font-bold text-[#727997]">
                        Rows
                      </label>
                      <select
                        id="users-per-page"
                        name="per_page[value]"
                        class="rounded-full border border-[#e2e6f3] bg-white px-3 py-2 text-sm font-extrabold text-[#5261d6] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
                      >
                        <option
                          :for={size <- @per_page_options}
                          value={size}
                          selected={@per_page == size}
                        >
                          {size}
                        </option>
                      </select>
                    </.form>
                    <div class="flex items-center gap-2">
                      <button
                        id="users-prev-page"
                        type="button"
                        phx-click="page"
                        phx-value-page={@page - 1}
                        disabled={@page <= 1}
                        class="inline-flex items-center gap-2 rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
                      >
                        <.icon name="hero-chevron-left" class="size-4" /> Previous
                      </button>
                      <button
                        id="users-next-page"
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
     |> assign(:page_title, "Listing User")
     |> assign(:users, nil)
     |> assign(:form, nil)
     |> assign(:role_options, role_options())
     |> assign(:minister_options, minister_options())
     |> assign(:district_options, district_options())
     |> assign(:area_options, area_options())
     |> assign(:subdistrict_options, subdistrict_options())
     |> assign(:congregation_options, congregation_options())
     |> assign(:audit_user_names, %{})
     |> assign(:role_names, %{})
     |> assign(:minister_names, %{})
     |> assign(:district_names, %{})
     |> assign(:area_names, %{})
     |> assign(:subdistrict_names, %{})
     |> assign(:congregation_names, %{})
     |> assign(:password_mode, false)
     |> assign(:self_service_profile, false)
     |> assign(:return_to, ~p"/user")
     |> assign(:search, "")
     |> assign(:sort_by, "inserted_at")
     |> assign(:sort_dir, "desc")
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> load_users()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, authorize_apply_action(socket, socket.assigns.live_action, params)}
  end

  defp authorize_apply_action(socket, action, params) do
    permission = action_permission(action)

    if can?(socket.assigns.current_user, permission) or
         self_service_action?(socket, action, params) do
      apply_action(socket, action, params)
    else
      socket
      |> put_flash(:error, "You are not authorized to perform that user action.")
      |> push_patch(to: ~p"/user")
    end
  end

  defp apply_action(socket, :new, _params) do
    users = %Users{status: "D", login_attempts: 0}
    changeset = User.change_users(users, %{"password" => User.generate_temporary_password()})

    socket
    |> assign(:page_title, "Create User")
    |> assign(:users, users)
    |> assign(:self_service_profile, false)
    |> assign(:return_to, ~p"/user")
    |> assign(:form, to_form(changeset))
  end

  defp apply_action(socket, :edit, %{"id" => id} = params) do
    users = User.get_users!(id)
    password_mode = password_mode?(params)

    self_service_profile = self_service_user?(socket, users)

    return_to = if self_service_profile, do: ~p"/dashboard", else: ~p"/user"

    socket
    |> assign(:page_title, if(password_mode, do: "Change Password", else: "Edit User"))
    |> assign(:users, users)
    |> assign(:password_mode, password_mode)
    |> assign(:self_service_profile, self_service_profile)
    |> assign(:return_to, return_to)
    |> merge_audit_user_names([users])
    |> merge_lookup_names([users])
    |> assign(:form, to_form(User.change_users(users)))
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    users = User.get_users!(id)

    socket
    |> assign(:page_title, "View User")
    |> assign(:users, users)
    |> merge_audit_user_names([users])
    |> merge_lookup_names([users])
    |> assign(:form, nil)
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Listing User")
    |> assign(:users, nil)
    |> assign(:password_mode, false)
    |> assign(:form, nil)
  end

  defp action_permission(:new), do: "create_user"
  defp action_permission(:edit), do: "update_user"
  defp action_permission(:view), do: "view_user"
  defp action_permission(:index), do: "view_user"
  defp action_permission(_action), do: "view_user"

  defp password_mode?(%{"change_password" => value}) do
    value in ["true", "1", "yes"]
  end

  defp password_mode?(_params), do: false

  defp other_user?(%{id: current_user_id}, %{id: user_id}), do: current_user_id != user_id
  defp other_user?(_current_user, _users), do: false

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    if !can?(socket.assigns.current_user, "delete_user") do
      {:noreply, put_flash(socket, :error, "You are not authorized to delete users.")}
    else
      {:ok, _} = User.soft_delete_users(id, UserAuth.current_user_id(socket))

      {:noreply,
       socket
       |> put_flash(:info, "User deleted successfully")
       |> load_users()}
    end
  end

  @impl true
  def handle_event("active", %{"id" => id}, socket) do
    if !can?(socket.assigns.current_user, "update_user") do
      {:noreply, put_flash(socket, :error, "You are not authorized to update users.")}
    else
      {:ok, _} = User.activate_users(id, UserAuth.current_user_id(socket))

      {:noreply,
       socket
       |> put_flash(:info, "User activated successfully")
       |> load_users()}
    end
  end

  @impl true
  def handle_event("unblock", %{"id" => id}, socket) do
    if !admin?(socket.assigns.current_user) do
      {:noreply, put_flash(socket, :error, "Only administrators can unblock users.")}
    else
      {:ok, _} = User.unblock_users(id, UserAuth.current_user_id(socket))

      {:noreply,
       socket
       |> put_flash(:info, "User unblocked and login attempts reset")
       |> load_users()}
    end
  end

  @impl true
  def handle_event("deactivate", %{"id" => id}, socket) do
    if !can?(socket.assigns.current_user, "update_user") do
      {:noreply, put_flash(socket, :error, "You are not authorized to update users.")}
    else
      {:ok, _} = User.deactivate_users(id, UserAuth.current_user_id(socket))

      {:noreply,
       socket
       |> put_flash(:info, "User deactivated successfully")
       |> load_users()}
    end
  end

  @impl true
  def handle_event("reset_password", %{"id" => id}, socket) do
    current_user = socket.assigns.current_user

    cond do
      !admin?(current_user) ->
        {:noreply, put_flash(socket, :error, "Only administrators can reset passwords.")}

      to_string(current_user.id) == to_string(id) ->
        {:noreply, put_flash(socket, :error, "You cannot reset your own password here.")}

      true ->
        {:ok, _users, password} = User.reset_user_password(id, UserAuth.current_user_id(socket))

        {:noreply,
         socket
         |> load_users()
         |> push_event("sweet_alert", %{
           icon: "success",
           title: "Password reset",
           text: "New temporary password: #{password}",
           confirmButtonText: "I have copied it"
         })}
    end
  end

  @impl true
  def handle_event("validate", %{"users" => users_params}, socket) do
    users_params =
      users_params
      |> strip_password_change_params()
      |> sanitize_password_params(socket.assigns.live_action)
      |> sanitize_self_service_params(socket)

    changeset = change_user_form(socket, users_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"users" => users_params}, socket) do
    if !can?(socket.assigns.current_user, action_permission(socket.assigns.live_action)) and
         !self_service_user?(socket) do
      {:noreply, put_flash(socket, :error, "You are not authorized to save users.")}
    else
      save_users(socket, socket.assigns.live_action, users_params)
    end
  end

  @impl true
  def handle_event("search", %{"filter" => %{"q" => search}}, socket) do
    {:noreply,
     socket
     |> assign(:search, search)
     |> assign(:page, 1)
     |> load_users()}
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
     |> load_users()}
  end

  def handle_event("sort", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("page", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(:page, parse_page(page))
     |> load_users()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_users()}
  end

  def handle_event("per_page", %{"per_page" => per_page}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_users()}
  end

  defp save_users(socket, :edit, users_params) do
    case edit_user_params(socket, users_params) do
      {:ok, users_params} ->
        case update_user_from_form(socket, users_params) do
          {:ok, _users} ->
            {:noreply,
             socket
             |> put_flash(:info, "User updated successfully")
             |> load_users()
             |> after_user_update()}

          {:error, %Ecto.Changeset{} = changeset} ->
            {:noreply, assign(socket, form: to_form(changeset))}
        end

      {:error, message} ->
        {:noreply,
         socket
         |> put_flash(:error, message)
         |> assign(:form, to_form(change_user_form(socket, %{})))}
    end
  end

  defp save_users(socket, :new, users_params) do
    users_params =
      users_params
      |> put_role_name()
      |> UserAuth.put_current_user_audit_attrs(socket, :create)
      |> Map.put("login_attempts", 0)
      |> Map.put("status", "D")

    case User.create_users(users_params) do
      {:ok, _users} ->
        {:noreply,
         socket
         |> put_flash(:info, "User created successfully")
         |> load_users()
         |> push_patch(to: ~p"/user")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp update_user_from_form(%{assigns: %{password_mode: true}} = socket, users_params) do
    User.update_user_password(socket.assigns.users, users_params)
  end

  defp update_user_from_form(%{assigns: %{self_service_profile: true}} = socket, users_params) do
    User.update_user_profile(socket.assigns.users, users_params)
  end

  defp update_user_from_form(socket, users_params) do
    User.update_users(socket.assigns.users, users_params)
  end

  defp change_user_form(
         %{assigns: %{self_service_profile: true, password_mode: false}} = socket,
         attrs
       ) do
    User.change_user_profile(socket.assigns.users, attrs)
  end

  defp change_user_form(socket, attrs), do: User.change_users(socket.assigns.users, attrs)

  defp after_user_update(%{assigns: %{self_service_profile: true}} = socket) do
    redirect(socket, to: ~p"/dashboard")
  end

  defp after_user_update(socket), do: push_patch(socket, to: ~p"/user")

  defp list_user() do
    User.list_user()
  end

  defp role_options do
    RoleService.list_active_roles()
    |> Enum.map(fn role -> {role.role_name, role.id} end)
  end

  defp minister_options do
    MinisterService.list_active_ministers()
    |> Enum.map(fn minister -> {minister.ministry_name, minister.id} end)
  end

  defp district_options do
    ApostledistrictService.list_active_apostledistricts()
    |> Enum.map(fn district -> {district.apostledistrict_name, district.id} end)
  end

  defp area_options do
    Apostlearea.list_active_apostlearea()
    |> Enum.map(fn area -> {area.apostlearea_name, area.id} end)
  end

  defp subdistrict_options do
    ApostleSubdistrictService.list_active_apostlesubdistricts()
    |> Enum.map(fn subdistrict -> {subdistrict.subdistrict_name, subdistrict.id} end)
  end

  defp congregation_options do
    CongregationService.list_active_congregations()
    |> Enum.map(fn congregation -> {congregation.congrgation_name, congregation.id} end)
  end

  defp put_role_name(%{"role_id" => role_id} = params) do
    case RoleService.get_role(role_id) do
      nil -> params
      role -> Map.put(params, "role_name", role.role_name)
    end
  end

  defp put_role_name(params), do: params

  defp self_service_action?(socket, :edit, %{"id" => id}) do
    to_string(socket.assigns.current_user.id) == to_string(id)
  end

  defp self_service_action?(_socket, _action, _params), do: false

  defp self_service_user?(socket, users \\ nil)

  defp self_service_user?(
         %{assigns: %{current_user: %{id: current_user_id}, users: %{id: user_id}}},
         nil
       ) do
    to_string(current_user_id) == to_string(user_id)
  end

  defp self_service_user?(%{assigns: %{current_user: %{id: current_user_id}}}, %{id: user_id}) do
    to_string(current_user_id) == to_string(user_id)
  end

  defp self_service_user?(_socket, _users), do: false

  defp sanitize_self_service_params(params, %{assigns: %{self_service_profile: true}}) do
    Map.take(params, ["first_name", "second_name", "email", "phone_number"])
  end

  defp sanitize_self_service_params(params, _socket), do: params

  defp edit_user_params(%{assigns: %{password_mode: true, users: users}} = socket, params) do
    current_password = params |> Map.get("current_password", "") |> to_string() |> String.trim()
    new_password = params |> Map.get("new_password", "") |> to_string() |> String.trim()
    confirm_password = params |> Map.get("confirm_password", "") |> to_string() |> String.trim()

    cond do
      current_password == "" ->
        {:error, "Enter your previous password."}

      new_password == "" ->
        {:error, "Enter your new password."}

      confirm_password == "" ->
        {:error, "Confirm your new password."}

      !Users.password_policy_met?(new_password) ->
        {:error, "New password #{Users.password_policy_message()}."}

      new_password != confirm_password ->
        {:error, "New password and confirmation do not match."}

      !Users.valid_password?(users, current_password) ->
        {:error, "Previous password is incorrect."}

      true ->
        params =
          params
          |> strip_password_change_params()
          |> Map.put("password", new_password)
          |> UserAuth.put_current_user_audit_attrs(socket, :update)

        {:ok, params}
    end
  end

  defp edit_user_params(socket, params) do
    params =
      params
      |> strip_password_change_params()
      |> sanitize_password_params(:edit)
      |> sanitize_self_service_params(socket)
      |> put_role_name()
      |> UserAuth.put_current_user_audit_attrs(socket, :update)

    {:ok, params}
  end

  defp strip_password_change_params(params) do
    params
    |> Map.delete("current_password")
    |> Map.delete("new_password")
    |> Map.delete("confirm_password")
  end

  defp sanitize_password_params(%{"password" => password} = params, :edit) do
    if String.trim(to_string(password)) == "" do
      Map.delete(params, "password")
    else
      params
    end
  end

  defp sanitize_password_params(params, _action), do: params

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
  attr :action, :atom, required: true
  attr :password_mode, :boolean, required: true
  attr :self_service_profile, :boolean, required: true
  attr :return_to, :string, required: true
  attr :role_options, :list, required: true
  attr :minister_options, :list, required: true
  attr :district_options, :list, required: true
  attr :area_options, :list, required: true
  attr :subdistrict_options, :list, required: true
  attr :congregation_options, :list, required: true

  defp user_form(assigns) do
    ~H"""
    <.form for={@form} id="users-form" phx-change="validate" phx-submit="save" class="space-y-6">
      <div class="hidden">
        <.input field={@form[:created_by]} type="number" />
        <.input field={@form[:updated_by]} type="number" />
        <.input field={@form[:login_attempts]} type="number" />
        <.input field={@form[:status]} type="text" />
        <.input field={@form[:role_name]} type="text" />
      </div>

      <%= if @password_mode do %>
        <div class="grid gap-4 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 sm:grid-cols-3">
          <.input
            id="users-current-password"
            name="users[current_password]"
            type="password"
            label="Previous password"
            value=""
            autocomplete="current-password"
            class={input_class()}
          />
          <.input
            id="users-new-password"
            name="users[new_password]"
            type="password"
            label="New password"
            value=""
            autocomplete="new-password"
            class={input_class()}
          />
          <p class="text-xs leading-5 text-slate-500 sm:col-span-3">
            Use at least 8 characters with uppercase letters, lowercase letters, numbers, and symbols.
          </p>
          <.input
            id="users-confirm-password"
            name="users[confirm_password]"
            type="password"
            label="Confirm password"
            value=""
            autocomplete="new-password"
            class={input_class()}
          />
        </div>
      <% else %>
        <div class="grid gap-4 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 sm:grid-cols-2 lg:grid-cols-3">
          <.input field={@form[:first_name]} type="text" label="First name" class={input_class()} />
          <.input field={@form[:second_name]} type="text" label="Second name" class={input_class()} />
          <.input field={@form[:email]} type="email" label="Email" class={input_class()} />
          <%= if @action == :new do %>
            <.input
              field={@form[:password]}
              type="text"
              label="Default password"
              readonly
              class={input_class()}
            />
            <p class="text-xs leading-5 text-slate-500 lg:col-span-3">
              Use at least 8 characters with uppercase letters, lowercase letters, numbers, and symbols.
            </p>
          <% end %>
          <.input
            field={@form[:phone_number]}
            type="number"
            label="Phone number"
            class={input_class()}
          />
          <%= if !@self_service_profile do %>
            <.input
              field={@form[:role_id]}
              type="select"
              label="Role"
              prompt="Select role"
              options={@role_options}
              class={input_class()}
            />
            <.input
              field={@form[:ministerial_position]}
              type="select"
              label="Ministerial position"
              prompt="Select ministerial position"
              options={@minister_options}
              class={input_class()}
            />
            <.input
              field={@form[:church_district]}
              type="select"
              label="Church district"
              prompt="Select church district"
              options={@district_options}
              class={input_class()}
            />
            <.input
              field={@form[:church_area]}
              type="select"
              label="Church area"
              prompt="Select church area"
              options={@area_options}
              class={input_class()}
            />
            <.input
              field={@form[:church_sub_district]}
              type="select"
              label="Church sub district"
              prompt="Select church sub district"
              options={@subdistrict_options}
              class={input_class()}
            />
            <.input
              field={@form[:congregation]}
              type="select"
              label="Congregation"
              prompt="Select congregation"
              options={@congregation_options}
              class={input_class()}
            />
          <% end %>
        </div>
      <% end %>

      <footer class="flex flex-col-reverse gap-3 border-t border-[#edf0f7] pt-5 sm:flex-row sm:justify-end">
        <.link
          :if={@self_service_profile}
          href={@return_to}
          class="inline-flex items-center justify-center rounded-lg border border-[#dde2ef] bg-white px-5 py-3 text-sm font-extrabold text-[#313957] transition hover:bg-[#f7f9fc]"
        >
          Cancel
        </.link>
        <.link
          :if={!@self_service_profile}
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
          <.icon name="hero-check" class="size-5" /> Save User
        </.button>
      </footer>
    </.form>
    """
  end

  attr :users, :any, required: true
  attr :audit_user_names, :map, required: true
  attr :role_names, :map, required: true
  attr :minister_names, :map, required: true
  attr :district_names, :map, required: true
  attr :area_names, :map, required: true
  attr :subdistrict_names, :map, required: true
  attr :congregation_names, :map, required: true

  defp user_view(assigns) do
    ~H"""
    <div class="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
      <.detail label="Name" value={"#{@users.first_name} #{@users.second_name}"} />
      <.detail label="Email" value={@users.email} />
      <.detail label="Phone" value={@users.phone_number} />
      <.detail label="Role" value={role_name(@role_names, @users)} />
      <.detail
        label="Ministerial Position"
        value={minister_name(@minister_names, @users.ministerial_position)}
      />
      <.detail label="Church District" value={district_name(@district_names, @users.church_district)} />
      <.detail label="Church Area" value={area_name(@area_names, @users.church_area)} />
      <.detail
        label="Sub District"
        value={subdistrict_name(@subdistrict_names, @users.church_sub_district)}
      />
      <.detail
        label="Congregation"
        value={congregation_name(@congregation_names, @users.congregation)}
      />
      <.detail label="Status" value={status_label(@users.status)} />
      <.detail label="Login Attempts" value={@users.login_attempts} />
      <.detail label="Maker" value={audit_name(@audit_user_names, @users.created_by)} />
      <.detail label="Checker" value={audit_name(@audit_user_names, @users.updated_by)} />
      <.detail label="Date Created" value={format_datetime(@users.inserted_at)} />
      <.detail label="Last Modified" value={format_datetime(@users.updated_at)} />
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

  defp load_users(socket) do
    users =
      list_user()
      |> Enum.reject(&deleted_status?(&1.status))
      |> filter_users(socket.assigns.search)
      |> sort_users(socket.assigns.sort_by, socket.assigns.sort_dir)

    total_count = length(users)
    total_pages = total_pages(total_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    role_names = role_name_map(users)
    minister_names = minister_name_map(users)
    district_names = district_name_map(users)
    area_names = area_name_map(users)
    subdistrict_names = subdistrict_name_map(users)
    congregation_names = congregation_name_map(users)

    page_users =
      users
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
    |> assign(:audit_user_names, audit_user_names(page_users))
    |> assign(:role_names, role_names)
    |> assign(:minister_names, minister_names)
    |> assign(:district_names, district_names)
    |> assign(:area_names, area_names)
    |> assign(:subdistrict_names, subdistrict_names)
    |> assign(:congregation_names, congregation_names)
    |> stream(:user, page_users, reset: true)
  end

  defp merge_lookup_names(socket, records) do
    socket
    |> assign(:role_names, Map.merge(socket.assigns[:role_names] || %{}, role_name_map(records)))
    |> assign(
      :minister_names,
      Map.merge(socket.assigns[:minister_names] || %{}, minister_name_map(records))
    )
    |> assign(
      :district_names,
      Map.merge(socket.assigns[:district_names] || %{}, district_name_map(records))
    )
    |> assign(:area_names, Map.merge(socket.assigns[:area_names] || %{}, area_name_map(records)))
    |> assign(
      :subdistrict_names,
      Map.merge(socket.assigns[:subdistrict_names] || %{}, subdistrict_name_map(records))
    )
    |> assign(
      :congregation_names,
      Map.merge(socket.assigns[:congregation_names] || %{}, congregation_name_map(records))
    )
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

  defp role_name_map(records) do
    records
    |> Enum.map(& &1.role_id)
    |> RoleService.role_name_map()
  end

  defp role_name(_names, %{role_id: nil, role_name: role_name}), do: blank(role_name)

  defp role_name(names, users) do
    Map.get(names, users.role_id, blank(users.role_name))
  end

  defp minister_name_map(records) do
    records
    |> Enum.map(& &1.ministerial_position)
    |> MinisterService.minister_name_map()
  end

  defp minister_name(_names, nil), do: "-"
  defp minister_name(names, id), do: Map.get(names, id, "Ministerial Position #{id}")

  defp district_name_map(records) do
    records
    |> Enum.map(& &1.church_district)
    |> ApostledistrictService.apostledistrict_name_map()
  end

  defp district_name(_names, nil), do: "-"
  defp district_name(names, id), do: Map.get(names, id, "District #{id}")

  defp area_name_map(records) do
    records
    |> Enum.map(& &1.church_area)
    |> Apostlearea.apostlearea_name_map()
  end

  defp area_name(_names, nil), do: "-"
  defp area_name(names, id), do: Map.get(names, id, "Apostle Area #{id}")

  defp subdistrict_name_map(records) do
    records
    |> Enum.map(& &1.church_sub_district)
    |> ApostleSubdistrictService.apostlesubdistrict_name_map()
  end

  defp subdistrict_name(_names, nil), do: "-"
  defp subdistrict_name(names, id), do: Map.get(names, id, "Sub District #{id}")

  defp congregation_name_map(records) do
    records
    |> Enum.map(& &1.congregation)
    |> CongregationService.congregation_name_map()
  end

  defp congregation_name(_names, nil), do: "-"
  defp congregation_name(names, id), do: Map.get(names, id, "Congregation #{id}")

  defp filter_users(users, search) do
    search = search |> to_string() |> String.trim() |> String.downcase()

    if search == "" do
      users
    else
      Enum.filter(users, fn users ->
        [
          users.first_name,
          users.second_name,
          users.role_name,
          users.phone_number,
          users.email,
          users.status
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

  defp sort_users(users, sort_by, sort_dir) do
    sorted = Enum.sort_by(users, &sort_value(&1, sort_by))

    if sort_dir == "desc", do: Enum.reverse(sorted), else: sorted
  end

  defp sort_value(users, "name"), do: normalize("#{users.first_name} #{users.second_name}")
  defp sort_value(users, "email"), do: normalize(users.email)
  defp sort_value(users, "role"), do: normalize(users.role_name)
  defp sort_value(users, "phone"), do: users.phone_number || 0
  defp sort_value(users, "status"), do: normalize(users.status)
  defp sort_value(users, "inserted_at"), do: users.inserted_at || ~U[1970-01-01 00:00:00Z]
  defp sort_value(users, "updated_at"), do: users.updated_at || ~U[1970-01-01 00:00:00Z]
  defp sort_value(users, "login_attempts"), do: users.login_attempts || 0
  defp sort_value(users, _sort_by), do: users.id || 0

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

  defp initials(users) do
    [
      users.first_name,
      users.second_name
    ]
    |> Enum.map(fn name ->
      name
      |> to_string()
      |> String.trim()
      |> String.first()
    end)
    |> Enum.reject(&is_nil/1)
    |> Enum.join()
    |> String.upcase()
    |> case do
      "" -> "U"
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
  defp blocked_status?(status), do: status in ["B", "blocked", "Blocked"]
  defp deleted_status?(status), do: status in ["DEL", "deleted", "Deleted"]
  defp inactive_status?(status), do: !active_status?(status) and !blocked_status?(status)

  defp status_label(status) do
    cond do
      active_status?(status) -> "Active"
      blocked_status?(status) -> "Blocked"
      deleted_status?(status) -> "Deleted"
      true -> "Inactive"
    end
  end

  defp modal_subtitle(:new), do: "Create a user without leaving the list."
  defp modal_subtitle(:edit), do: "Update user details; checker is set from your login."
  defp modal_subtitle(:view), do: "Review user details and audit fields."
  defp modal_subtitle(_action), do: nil

  defp modal_icon(:new), do: "hero-user-plus"
  defp modal_icon(:edit), do: "hero-pencil-square"
  defp modal_icon(:view), do: "hero-eye"
  defp modal_icon(_action), do: "hero-window"

  defp input_class do
    "w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#ff9818] focus:ring-4 focus:ring-[#ff9818]/15"
  end

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value
end
