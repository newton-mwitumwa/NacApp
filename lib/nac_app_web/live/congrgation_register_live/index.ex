defmodule NacAppWeb.CongrgationRegisterLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.Apostlearea
  alias NacApp.ApostledistrictService
  alias NacApp.ChoirLevelRegisterService
  alias NacApp.CongregationService
  alias NacApp.CongrgationRegisterService
  alias NacApp.CongrgationRegisterService.CongrgationRegister
  alias NacApp.SiteSettings
  alias NacApp.User
  alias NacAppWeb.UserAuth

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 200, 500, 1000, 2000, 5000, 10000]
  @sortable_fields ~w(congregation member first_name last_name mobile_number choir_category choir_group choir_levels member_number transfer_status created_by updated_by status inserted_at updated_at)
  @filter_defaults %{
    "q" => "",
    "choir_category" => "all",
    "choir_group" => "all",
    "choir_level" => "all",
    "status" => "all"
  }
  @choir_category_options [
    "Main Choir",
    "YPC",
    "Children's Choir",
    "Sign Language Choir",
    "Orchestra"
  ]
  @choir_group_options ["Soprano", "Alto", "Tenor", "Bass", "Instrumentalist", "Leader"]

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.record_modal
        :if={@action_kind in [:new, :edit, :transfer, :view]}
        title={@page_title}
        subtitle={modal_subtitle(@action_kind)}
        icon={modal_icon(@action_kind)}
        return_to={@register_path}
        wide={@action_kind != :view}
      >
        <%= if @action_kind == :view do %>
          <.register_view
            register={@congrgation_register}
            congregation_names={@congregation_names}
            choir_level_names={@choir_level_names}
            audit_user_names={@audit_user_names}
          />
        <% else %>
          <.register_form
            form={@form}
            return_to={@register_path}
            congregation_options={@congregation_options}
            choir_level_options={@choir_level_options}
            choir_category_options={@choir_category_options}
            choir_group_options={@choir_group_options}
            action_kind={@action_kind}
            transfer_area_id={@transfer_area_id}
            transfer_district_id={@transfer_district_id}
            transfer_area_options={@transfer_area_options}
            transfer_district_options={@transfer_district_options}
          />
        <% end %>
      </.record_modal>

      <main
        id="congregation-register-index-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="w-full">
          <div class="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h2 class="text-3xl font-extrabold tracking-normal text-[#11152b]">
                {@register_heading}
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
                <li class="text-[#5f6682]">Choir Register</li>
                <li class="text-[#c5cada]">/</li>
                <li class="text-[#5f6682]">{@register_label}</li>
              </ol>
            </div>

            <.link
              :if={@register_scope != :region or can?(@current_user, "create_region")}
              patch={@register_path <> "/new"}
              class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/20"
            >
              <.icon name="hero-plus" class="size-5" /> New Member
            </.link>
          </div>

          <section
            :if={admin?(@current_user)}
            id="landing-choir-register-control"
            class="mt-7 rounded-2xl border border-[#e8ebf6] bg-white p-5 shadow-[0_20px_60px_rgba(20,27,72,0.08)]"
          >
            <div class="flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
              <div class="max-w-2xl">
                <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                  Landing page
                </p>
                <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">
                  Choir Member Registration Button
                </h3>
                <p class="mt-2 text-sm leading-6 text-[#626987]">
                  Turn this on to show the choir member registration button on the public landing page.
                </p>
              </div>

              <button
                id="landing-choir-register-toggle"
                type="button"
                phx-click="toggle_landing_choir_register_button"
                phx-value-enabled={
                  if(@landing_choir_register_button_enabled, do: "false", else: "true")
                }
                class={[
                  "inline-flex items-center justify-center gap-3 rounded-full px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 focus:outline-none focus:ring-4",
                  @landing_choir_register_button_enabled &&
                    "bg-[#159a50] hover:bg-[#118243] focus:ring-[#159a50]/20",
                  !@landing_choir_register_button_enabled &&
                    "bg-[#5261d6] hover:bg-[#3d49b2] focus:ring-[#5261d6]/20"
                ]}
              >
                <.icon
                  name={
                    if(@landing_choir_register_button_enabled,
                      do: "hero-eye",
                      else: "hero-eye-slash"
                    )
                  }
                  class="size-5"
                />
                {if(@landing_choir_register_button_enabled, do: "On: Visible", else: "Off: Hidden")}
              </button>
            </div>
          </section>

          <div class="mt-7 overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
            <div class="flex flex-col gap-4 border-b border-[#eef0f7] px-5 py-5 xl:flex-row xl:items-center xl:justify-between">
              <div>
                <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                  Choir membership
                </p>
                <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">
                  {@table_heading}
                </h3>
              </div>

              <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
                <div class="flex items-center gap-2 rounded-full bg-[#f5f6fb] px-4 py-3 text-sm font-bold text-[#727997]">
                  <.icon name="hero-table-cells" class="size-5 text-[#5261d6]" />
                  {@total_count} records
                </div>
              </div>
            </div>

            <.form
              for={@filter_form}
              id="congregation-register-filter-form"
              phx-change="search"
              class="grid gap-3 border-b border-[#eef0f7] bg-[#fbfcff] px-5 py-4 md:grid-cols-2 xl:grid-cols-6"
            >
              <div class="relative xl:col-span-2">
                <.icon
                  name="hero-magnifying-glass"
                  class="pointer-events-none absolute left-4 top-1/2 z-10 size-5 -translate-y-1/2 text-[#8b92ad]"
                />
                <.input
                  field={@filter_form[:q]}
                  type="search"
                  autocomplete="off"
                  placeholder="Search choir members..."
                  class="w-full rounded-xl border border-[#e2e6f3] bg-white py-3 pl-12 pr-4 text-sm font-semibold text-[#151936] outline-none transition placeholder:text-[#9aa0b8] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
                />
              </div>
              <.input
                field={@filter_form[:choir_category]}
                type="select"
                options={@choir_category_filter_options}
                class="w-full rounded-xl border border-[#e2e6f3] bg-white px-3.5 py-3 text-sm font-semibold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
              />
              <.input
                field={@filter_form[:choir_group]}
                type="select"
                options={@choir_group_filter_options}
                class="w-full rounded-xl border border-[#e2e6f3] bg-white px-3.5 py-3 text-sm font-semibold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
              />
              <.input
                field={@filter_form[:choir_level]}
                type="select"
                options={@choir_level_filter_options}
                class="w-full rounded-xl border border-[#e2e6f3] bg-white px-3.5 py-3 text-sm font-semibold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
              />
              <div class="flex gap-2">
                <.input
                  field={@filter_form[:status]}
                  type="select"
                  options={@status_filter_options}
                  class="w-full rounded-xl border border-[#e2e6f3] bg-white px-3.5 py-3 text-sm font-semibold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
                />
                <button
                  id="congregation-register-clear-filters"
                  type="button"
                  phx-click="clear_filters"
                  class="inline-flex size-12 shrink-0 items-center justify-center rounded-xl border border-[#e2e6f3] bg-white text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/15"
                  title="Clear filters"
                >
                  <.icon name="hero-x-mark" class="size-5" />
                </button>
              </div>
            </.form>

            <div class="max-w-full overflow-x-auto">
              <table class="w-full min-w-[76rem] text-left text-sm">
                <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                  <tr>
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
                        field="congregation"
                        label="Congregation"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="member"
                        label="Member"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="mobile_number"
                        label="Mobile"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="choir_category"
                        label="Category"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="choir_group"
                        label="Group"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="choir_levels"
                        label="Choir Level"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="member_number"
                        label="Member No."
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
                <tbody
                  id="congregation-registers"
                  phx-update="stream"
                  class="divide-y divide-[#eef0f7]"
                >
                  <tr id="congregation-registers-empty" class="hidden only:table-row">
                    <td colspan="10" class="px-5 py-12 text-center text-sm font-bold text-[#8b92ad]">
                      No choir register members found.
                    </td>
                  </tr>
                  <tr
                    :for={{id, register} <- @streams.congrgationregisters}
                    id={id}
                    class="transition hover:bg-[#fafbff]"
                  >
                    <td id={"transfer-status-#{register.id}"} class="px-5 py-4">
                      <span class={[
                        "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                        transferred?(register) && "bg-[#fff4e8] text-[#d86f00]",
                        !transferred?(register) && "bg-[#eafaf0] text-[#159a50]"
                      ]}>
                        {transfer_status_label(register.transfer_status)}
                      </span>
                    </td>
                    <td
                      id={"congregation-#{register.id}"}
                      class="px-5 py-4 font-semibold text-[#626987]"
                    >
                      {congregation_name(@congregation_names, register.congregation_id)}
                    </td>
                    <td class="px-5 py-4">
                      <div class="flex items-center gap-3">
                        <span class="grid size-10 shrink-0 place-items-center rounded-full bg-[#eef1ff] text-sm font-extrabold text-[#5261d6]">
                          {initials(register)}
                        </span>
                        <div>
                          <p class="font-extrabold text-[#151936]">{member_name(register)}</p>
                          <p class="mt-0.5 text-xs font-semibold text-[#8b92ad]">
                            ID #{register.id}
                          </p>
                        </div>
                      </div>
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {blank(register.mobile_number)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {blank(register.choir_category)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {blank(register.choir_group)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {choir_level_names(@choir_level_names, register)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {blank(register.member_number)}
                    </td>
                    <td class="px-5 py-4">
                      <span class={[
                        "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                        active_status?(register.status) && "bg-[#eafaf0] text-[#159a50]",
                        !active_status?(register.status) && "bg-[#eef4ff] text-[#4171d6]"
                      ]}>
                        {status_label(register.status)}
                      </span>
                    </td>
                    <td class="px-5 py-4">
                      <details class="relative">
                        <summary class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white shadow-[0_10px_20px_rgba(82,97,214,0.2)] transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden">
                          Options <.icon name="hero-chevron-down" class="size-4" />
                        </summary>
                        <div class="absolute right-0 z-20 mt-2 w-40 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                          <.link
                            patch={"#{@register_path}/#{register.id}/view"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-eye" class="size-4" /> View
                          </.link>
                          <.link
                            :if={@register_scope != :region or can?(@current_user, "update_region")}
                            patch={"#{@register_path}/#{register.id}/edit"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-pencil-square" class="size-4" /> Edit
                          </.link>
                          <.link
                            :if={@register_scope != :region or can?(@current_user, "update_region")}
                            id={"transfer-choir-register-#{register.id}"}
                            patch={"#{@register_path}/#{register.id}/transfer"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#d86f00] transition hover:bg-[#fff7e8]"
                          >
                            <.icon name="hero-arrow-path-rounded-square" class="size-4" /> Transfer
                          </.link>
                          <.link
                            :if={
                              (@register_scope != :region or
                                 can?(@current_user, "update_region")) and
                                active_status?(register.status)
                            }
                            phx-click="deactivate"
                            phx-value-id={register.id}
                            data-confirm="Deactivate this choir register member?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#d88400] transition hover:bg-[#fff7e8]"
                          >
                            <.icon name="hero-no-symbol" class="size-4" /> Deactivate
                          </.link>
                          <.link
                            :if={
                              (@register_scope != :region or
                                 can?(@current_user, "update_region")) and
                                !active_status?(register.status)
                            }
                            phx-click="active"
                            phx-value-id={register.id}
                            data-confirm="Activate this choir register member?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#159a50] transition hover:bg-[#eafaf0]"
                          >
                            <.icon name="hero-check-circle" class="size-4" /> Activate
                          </.link>
                          <.link
                            :if={@register_scope != :region or can?(@current_user, "delete_region")}
                            phx-click="delete"
                            phx-value-id={register.id}
                            data-confirm="Delete this choir register member?"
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
                id="congrgation-register-per-page-form"
                phx-change="per_page"
                class="flex items-center gap-2"
              >
                <label for="congrgation-register-per-page" class="text-sm font-bold text-[#727997]">
                  Rows
                </label>
                <select
                  id="congrgation-register-per-page"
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
                  id="congregation-register-prev-page"
                  type="button"
                  phx-click="page"
                  phx-value-page={@page - 1}
                  disabled={@page <= 1}
                  class="inline-flex items-center gap-2 rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
                >
                  <.icon name="hero-chevron-left" class="size-4" /> Previous
                </button>
                <button
                  id="congregation-register-next-page"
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
    register_scope = register_scope(socket.assigns.live_action)
    action_kind = action_kind(socket.assigns.live_action)

    {:ok,
     socket
     |> assign_register_scope(register_scope)
     |> assign(:action_kind, action_kind)
     |> assign(:page_title, register_heading(register_scope))
     |> assign(:congrgation_register, nil)
     |> assign(:form, nil)
     |> assign(:congregation_options, congregation_options())
     |> assign(:choir_level_options, choir_level_options())
     |> assign(:choir_category_options, @choir_category_options)
     |> assign(:choir_group_options, @choir_group_options)
     |> assign(:transfer_area_id, nil)
     |> assign(:transfer_district_id, nil)
     |> assign(:transfer_area_options, transfer_area_options())
     |> assign(:transfer_district_options, [])
     |> assign(:congregation_names, %{})
     |> assign(:choir_level_names, %{})
     |> assign(:audit_user_names, %{})
     |> assign(:filters, @filter_defaults)
     |> assign(:sort_by, "inserted_at")
     |> assign(:sort_dir, "desc")
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> assign(
       :landing_choir_register_button_enabled,
       SiteSettings.landing_choir_register_button_enabled?()
     )
     |> load_registers()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    register_scope = register_scope(socket.assigns.live_action)
    action_kind = action_kind(socket.assigns.live_action)

    {:noreply,
     socket
     |> assign_register_scope(register_scope)
     |> assign(:action_kind, action_kind)
     |> apply_action(action_kind, params)}
  end

  defp apply_action(socket, :new, _params) do
    register = %CongrgationRegister{status: "D"}

    socket
    |> assign(:page_title, "Create Choir Register Member")
    |> assign(:congrgation_register, register)
    |> assign(:form, to_form(CongrgationRegisterService.change_congrgation_register(register)))
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    register = CongrgationRegisterService.get_congrgation_register!(id)

    socket
    |> assign(:page_title, "Edit Choir Register Member")
    |> assign(:congrgation_register, register)
    |> merge_congregation_names([register])
    |> merge_choir_level_names([register])
    |> merge_audit_user_names([register])
    |> assign(:form, to_form(CongrgationRegisterService.change_congrgation_register(register)))
  end

  defp apply_action(socket, :transfer, %{"id" => id}) do
    register = CongrgationRegisterService.get_congrgation_register!(id)
    location = CongregationService.congregation_location(register.congregation_id)

    socket
    |> assign(:page_title, "Transfer Choir Register Member")
    |> assign(:congrgation_register, register)
    |> merge_congregation_names([register])
    |> merge_choir_level_names([register])
    |> merge_audit_user_names([register])
    |> assign_transfer_location(location)
    |> assign(:form, to_form(CongrgationRegisterService.change_congrgation_register(register)))
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    register = CongrgationRegisterService.get_congrgation_register!(id)

    socket
    |> assign(:page_title, "View Choir Register Member")
    |> assign(:congrgation_register, register)
    |> merge_congregation_names([register])
    |> merge_choir_level_names([register])
    |> merge_audit_user_names([register])
    |> assign(:form, nil)
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, socket.assigns.register_heading)
    |> assign(:congrgation_register, nil)
    |> assign(:form, nil)
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    {:ok, _} =
      CongrgationRegisterService.soft_delete_congrgation_register(
        id,
        UserAuth.current_user_id(socket)
      )

    {:noreply,
     socket
     |> put_flash(:info, "Choir register member deleted successfully")
     |> load_registers()}
  end

  @impl true
  def handle_event("active", %{"id" => id}, socket) do
    {:ok, _} =
      CongrgationRegisterService.activate_congrgation_register(
        id,
        UserAuth.current_user_id(socket)
      )

    {:noreply,
     socket
     |> put_flash(:info, "Choir register member activated successfully")
     |> load_registers()}
  end

  @impl true
  def handle_event("deactivate", %{"id" => id}, socket) do
    {:ok, _} =
      CongrgationRegisterService.deactivate_congrgation_register(
        id,
        UserAuth.current_user_id(socket)
      )

    {:noreply,
     socket
     |> put_flash(:info, "Choir register member deactivated successfully")
     |> load_registers()}
  end

  @impl true
  def handle_event("validate", %{"transfer" => _transfer} = event_params, socket) do
    {:noreply, assign_transfer_selection(socket, event_params)}
  end

  @impl true
  def handle_event("validate", %{"congrgation_register" => params} = event_params, socket) do
    changeset =
      CongrgationRegisterService.change_congrgation_register(
        socket.assigns.congrgation_register,
        params
      )

    {:noreply,
     socket
     |> assign_transfer_selection(event_params)
     |> assign(form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"congrgation_register" => params}, socket) do
    save_register(socket, socket.assigns.action_kind, params)
  end

  @impl true
  def handle_event("search", %{"filter" => filters}, socket) do
    {:noreply,
     socket
     |> assign(:filters, normalize_filters(filters))
     |> assign(:page, 1)
     |> load_registers()}
  end

  @impl true
  def handle_event("clear_filters", _params, socket) do
    {:noreply,
     socket
     |> assign(:filters, @filter_defaults)
     |> assign(:page, 1)
     |> load_registers()}
  end

  @impl true
  def handle_event("toggle_landing_choir_register_button", %{"enabled" => enabled}, socket) do
    if admin?(socket.assigns.current_user) do
      {:ok, _setting} =
        SiteSettings.set_landing_choir_register_button_enabled(
          enabled,
          UserAuth.current_user_id(socket)
        )

      enabled? = SiteSettings.landing_choir_register_button_enabled?()

      {:noreply,
       socket
       |> assign(:landing_choir_register_button_enabled, enabled?)
       |> put_flash(
         :info,
         "Landing choir member registration #{if(enabled?, do: "enabled", else: "disabled")}."
       )}
    else
      {:noreply, put_flash(socket, :error, "Only administrators can update this setting.")}
    end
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
     |> load_registers()}
  end

  def handle_event("sort", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("page", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(:page, parse_page(page))
     |> load_registers()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_registers()}
  end

  def handle_event("per_page", %{"per_page" => per_page}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_registers()}
  end

  defp save_register(socket, :edit, params) do
    params = UserAuth.put_current_user_audit_attrs(params, socket, :update)

    case CongrgationRegisterService.update_congrgation_register(
           socket.assigns.congrgation_register,
           params
         ) do
      {:ok, _register} ->
        {:noreply,
         socket
         |> put_flash(:info, "Choir register member updated successfully")
         |> load_registers()
         |> push_patch(to: socket.assigns.register_path)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_register(socket, :transfer, params) do
    params =
      params
      |> Map.put("transfer_status", "transferred")
      |> UserAuth.put_current_user_audit_attrs(socket, :update)

    case CongrgationRegisterService.update_congrgation_register(
           socket.assigns.congrgation_register,
           params
         ) do
      {:ok, _register} ->
        {:noreply,
         socket
         |> put_flash(:info, "Choir register member transferred successfully")
         |> load_registers()
         |> push_patch(to: socket.assigns.register_path)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_register(socket, :new, params) do
    params = UserAuth.put_current_user_audit_attrs(params, socket, :create)

    case CongrgationRegisterService.create_congrgation_register(params) do
      {:ok, _register} ->
        {:noreply,
         socket
         |> put_flash(:info, "Choir register member created successfully")
         |> load_registers()
         |> push_patch(to: socket.assigns.register_path)}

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
  attr :congregation_options, :list, required: true
  attr :choir_level_options, :list, required: true
  attr :choir_category_options, :list, required: true
  attr :choir_group_options, :list, required: true
  attr :action_kind, :atom, required: true
  attr :transfer_area_id, :any, default: nil
  attr :transfer_district_id, :any, default: nil
  attr :transfer_area_options, :list, default: []
  attr :transfer_district_options, :list, default: []

  defp register_form(assigns) do
    ~H"""
    <.form
      for={@form}
      id="congregation-register-form"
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
        <div :if={@action_kind == :transfer}>
          <label for="transfer-area-id" class="mb-2 block text-sm font-bold text-[#11152b]">
            Apostle area
          </label>
          <select
            id="transfer-area-id"
            name="transfer[area_id]"
            class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
          >
            <option value="">Select area</option>
            <option
              :for={{label, value} <- @transfer_area_options}
              value={value}
              selected={to_string(value) == to_string(@transfer_area_id)}
            >
              {label}
            </option>
          </select>
        </div>
        <div :if={@action_kind == :transfer}>
          <label for="transfer-district-id" class="mb-2 block text-sm font-bold text-[#11152b]">
            Apostle district
          </label>
          <select
            id="transfer-district-id"
            name="transfer[district_id]"
            class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
          >
            <option value="">Select district</option>
            <option
              :for={{label, value} <- @transfer_district_options}
              value={value}
              selected={to_string(value) == to_string(@transfer_district_id)}
            >
              {label}
            </option>
          </select>
        </div>
        <.input
          field={@form[:congregation_id]}
          type="select"
          label="Congregation"
          prompt="Select congregation"
          options={@congregation_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:first_name]}
          type="text"
          label="First name"
          placeholder="First name"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#159a50] focus:ring-4 focus:ring-[#159a50]/15"
        />
        <div class="rounded-lg border border-[#dce3ef] bg-[#f8fbff] px-3.5 py-3">
          <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#8b92ad]">
            Member number
          </p>
          <p class="mt-2 text-sm font-extrabold text-[#11152b]">
            {member_number_preview(@form[:member_number].value)}
          </p>
          <p class="mt-1 text-xs font-semibold text-[#66708f]">
            The system assigns a random 6-digit number when this member is saved.
          </p>
        </div>
        <.input
          field={@form[:last_name]}
          type="text"
          label="Last name"
          placeholder="Last name"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#159a50] focus:ring-4 focus:ring-[#159a50]/15"
        />
        <.input
          field={@form[:mobile_number]}
          type="tel"
          label="Mobile number"
          placeholder="e.g. 0970000000"
          autocomplete="tel"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#ff9818] focus:ring-4 focus:ring-[#ff9818]/15"
        />
        <.input
          field={@form[:choir_category]}
          type="select"
          label="Choir category"
          prompt="Select category"
          options={@choir_category_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:choir_group]}
          type="select"
          label="Choir group"
          prompt="Select group"
          options={@choir_group_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:choir_level_ids]}
          type="hidden"
        />
        <div class="sm:col-span-2">
          <p class="mb-2 text-sm font-bold text-[#11152b]">Choir levels</p>
          <div class="grid gap-2 rounded-lg border border-[#dce3ef] bg-white p-3 sm:grid-cols-2">
            <label
              :for={{label, value} <- @choir_level_options}
              class="flex items-center gap-3 rounded-lg border border-[#edf0f7] px-3 py-2 text-sm font-semibold text-[#313957] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff]"
            >
              <input
                type="checkbox"
                name="congrgation_register[choir_level_ids_list][]"
                value={value}
                checked={choir_level_checked?(@form, value)}
                class="size-4 rounded border-[#cfd6e8] text-[#5261d6] focus:ring-[#5261d6]/20"
              />
              <span>{label}</span>
            </label>
            <input type="hidden" name="congrgation_register[choir_level_ids_list][]" value="" />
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
          <.icon name="hero-check" class="size-5" /> Save Member
        </.button>
      </footer>
    </.form>
    """
  end

  attr :register, :any, required: true
  attr :congregation_names, :map, required: true
  attr :choir_level_names, :map, required: true
  attr :audit_user_names, :map, required: true

  defp register_view(assigns) do
    ~H"""
    <div class="grid gap-4 sm:grid-cols-2">
      <.detail
        label="Congregation"
        value={congregation_name(@congregation_names, @register.congregation_id)}
      />
      <.detail label="Member" value={member_name(@register)} />
      <.detail label="Mobile number" value={@register.mobile_number} />
      <.detail label="Choir category" value={@register.choir_category} />
      <.detail label="Choir group" value={@register.choir_group} />
      <.detail
        label="Choir level"
        value={choir_level_names(@choir_level_names, @register)}
      />
      <.detail label="Member number" value={@register.member_number} />
      <.detail label="Transfer status" value={transfer_status_label(@register.transfer_status)} />
      <.detail label="Status" value={status_label(@register.status)} />
      <.detail label="Maker" value={audit_name(@audit_user_names, @register.created_by)} />
      <.detail label="Checker" value={audit_name(@audit_user_names, @register.updated_by)} />
      <.detail label="Date Created" value={format_datetime(@register.inserted_at)} />
      <.detail label="Last Modified" value={format_datetime(@register.updated_at)} />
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

  defp assign_register_scope(socket, scope) do
    socket
    |> assign(:register_scope, scope)
    |> assign(:register_path, register_path(scope))
    |> assign(:register_label, register_label(scope))
    |> assign(:register_heading, register_heading(scope))
    |> assign(:table_heading, table_heading(scope))
  end

  defp register_scope(action)
       when action in [:region, :region_new, :region_edit, :region_transfer, :region_view],
       do: :region

  defp register_scope(action)
       when action in [
              :area_register,
              :area_register_new,
              :area_register_edit,
              :area_register_transfer,
              :area_register_view
            ],
       do: :area

  defp register_scope(action)
       when action in [
              :district_register,
              :district_register_new,
              :district_register_edit,
              :district_register_transfer,
              :district_register_view
            ],
       do: :district

  defp register_scope(_action), do: :congregation

  defp action_kind(action)
       when action in [:new, :region_new, :area_register_new, :district_register_new],
       do: :new

  defp action_kind(action)
       when action in [:edit, :region_edit, :area_register_edit, :district_register_edit],
       do: :edit

  defp action_kind(action)
       when action in [
              :transfer,
              :region_transfer,
              :area_register_transfer,
              :district_register_transfer
            ],
       do: :transfer

  defp action_kind(action)
       when action in [:view, :region_view, :area_register_view, :district_register_view],
       do: :view

  defp action_kind(_action), do: :index

  defp register_path(:region), do: ~p"/region"
  defp register_path(:area), do: ~p"/apostle_area_register"
  defp register_path(:district), do: ~p"/apostle_district_register"
  defp register_path(:congregation), do: ~p"/apostle_congregation_register"

  defp register_label(:region), do: "Region"
  defp register_label(:area), do: "Apostle Area"
  defp register_label(:district), do: "District"
  defp register_label(:congregation), do: "Congregation"

  defp register_heading(scope), do: "#{register_label(scope)} Choir Register"

  defp table_heading(:region), do: "Region register"
  defp table_heading(:area), do: "Apostle area register"
  defp table_heading(:district), do: "District register"
  defp table_heading(:congregation), do: "Congregation register"

  defp load_registers(socket) do
    registers =
      CongrgationRegisterService.list_congrgationregisters()
      |> Enum.reject(&deleted_status?(&1.status))

    congregation_names = congregation_name_map(registers)
    choir_level_names = choir_level_name_map(registers)

    scoped_registers =
      registers
      |> filter_registers_by_scope(socket.assigns.register_scope, choir_level_names)

    registers =
      scoped_registers
      |> filter_registers(socket.assigns.filters, congregation_names, choir_level_names)
      |> sort_registers(
        socket.assigns.sort_by,
        socket.assigns.sort_dir,
        congregation_names,
        choir_level_names
      )

    total_count = length(registers)
    total_pages = total_pages(total_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    page_registers =
      registers
      |> Enum.drop((page - 1) * socket.assigns.per_page)
      |> Enum.take(socket.assigns.per_page)

    socket
    |> assign(:filter_form, to_form(socket.assigns.filters, as: :filter))
    |> assign_filter_options(scoped_registers, choir_level_names)
    |> assign(:total_count, total_count)
    |> assign(:total_pages, total_pages)
    |> assign(:page, page)
    |> assign(
      :per_page_form,
      to_form(%{"value" => Integer.to_string(socket.assigns.per_page)}, as: :per_page)
    )
    |> assign(:congregation_names, congregation_names)
    |> assign(:choir_level_names, choir_level_names)
    |> assign(:audit_user_names, audit_user_names(page_registers))
    |> stream(:congrgationregisters, page_registers, reset: true)
  end

  defp merge_congregation_names(socket, records) do
    assign(
      socket,
      :congregation_names,
      Map.merge(socket.assigns[:congregation_names] || %{}, congregation_name_map(records))
    )
  end

  defp congregation_name_map(records) do
    records
    |> Enum.map(& &1.congregation_id)
    |> CongregationService.congregation_name_map()
  end

  defp congregation_name(_names, nil), do: "-"
  defp congregation_name(names, id), do: Map.get(names, id, "Congregation #{id}")

  defp merge_choir_level_names(socket, records) do
    assign(
      socket,
      :choir_level_names,
      Map.merge(socket.assigns[:choir_level_names] || %{}, choir_level_name_map(records))
    )
  end

  defp choir_level_name_map(records) do
    records
    |> Enum.flat_map(&choir_level_ids/1)
    |> ChoirLevelRegisterService.choir_level_name_map()
  end

  defp choir_level_name(_names, nil), do: "-"
  defp choir_level_name(names, id), do: Map.get(names, id, "Choir Level #{id}")

  defp choir_level_names(names, register) do
    register
    |> choir_level_ids()
    |> Enum.map(&choir_level_name(names, &1))
    |> Enum.reject(&(&1 == "-"))
    |> case do
      [] -> "-"
      values -> Enum.join(values, ", ")
    end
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

  defp congregation_options do
    CongregationService.list_congregations()
    |> congregation_options_from_records()
  end

  defp congregation_options_by_district(nil), do: []

  defp congregation_options_by_district(district_id) do
    CongregationService.list_congregations_by_district(district_id)
    |> congregation_options_from_records()
  end

  defp congregation_options_from_records(congregations) do
    congregations
    |> Enum.reject(&deleted_status?(&1.status))
    |> Enum.sort_by(&normalize(&1.congrgation_name))
    |> Enum.map(fn congregation ->
      {congregation.congrgation_name, congregation.id}
    end)
  end

  defp transfer_area_options do
    Apostlearea.list_active_apostlearea()
    |> Enum.map(&{&1.apostlearea_name, &1.id})
  end

  defp transfer_district_options(nil), do: []

  defp transfer_district_options(area_id) do
    ApostledistrictService.list_apostledistricts_by_area(area_id)
    |> Enum.map(&{&1.apostledistrict_name, &1.id})
  end

  defp assign_transfer_location(socket, nil), do: socket

  defp assign_transfer_location(socket, location) do
    socket
    |> assign(:transfer_area_id, location.area_id)
    |> assign(:transfer_district_id, location.district_id)
    |> assign(:transfer_district_options, transfer_district_options(location.area_id))
    |> assign(:congregation_options, congregation_options_by_district(location.district_id))
  end

  defp assign_transfer_selection(
         %{assigns: %{action_kind: :transfer}} = socket,
         %{"transfer" => transfer}
       ) do
    area_id = parse_optional_id(transfer["area_id"])
    requested_district_id = parse_optional_id(transfer["district_id"])

    district_options = transfer_district_options(area_id)
    district_ids = Enum.map(district_options, &elem(&1, 1))
    district_id = if requested_district_id in district_ids, do: requested_district_id

    socket
    |> assign(:transfer_area_id, area_id)
    |> assign(:transfer_district_id, district_id)
    |> assign(:transfer_district_options, district_options)
    |> assign(:congregation_options, congregation_options_by_district(district_id))
  end

  defp assign_transfer_selection(socket, _event_params), do: socket

  defp parse_optional_id(nil), do: nil
  defp parse_optional_id(""), do: nil

  defp parse_optional_id(value) do
    case Integer.parse(to_string(value)) do
      {id, ""} -> id
      _invalid -> nil
    end
  end

  defp choir_level_options do
    ChoirLevelRegisterService.list_active_choirlevels()
    |> Enum.map(fn choir_level ->
      {choir_level.level_name, choir_level.id}
    end)
  end

  defp assign_filter_options(socket, registers, choir_level_names) do
    socket
    |> assign(
      :choir_category_filter_options,
      filter_options("All categories", @choir_category_options, registers, & &1.choir_category)
    )
    |> assign(
      :choir_group_filter_options,
      filter_options("All groups", @choir_group_options, registers, & &1.choir_group)
    )
    |> assign(
      :choir_level_filter_options,
      choir_level_filter_options(registers, choir_level_names)
    )
    |> assign(:status_filter_options, [
      {"All statuses", "all"},
      {"Active", "active"},
      {"Inactive", "inactive"}
    ])
  end

  defp filter_options(all_label, defaults, registers, value_fun) do
    values =
      registers
      |> Enum.map(value_fun)
      |> Enum.concat(defaults)
      |> Enum.map(&to_string/1)
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))
      |> Enum.uniq_by(&normalize/1)
      |> Enum.sort_by(&normalize/1)
      |> Enum.map(&{&1, &1})

    [{all_label, "all"} | values]
  end

  defp choir_level_filter_options(registers, choir_level_names) do
    register_options =
      registers
      |> Enum.flat_map(&choir_level_ids/1)
      |> Enum.uniq()
      |> Enum.map(&{choir_level_name(choir_level_names, &1), Integer.to_string(&1)})

    active_options =
      choir_level_options()
      |> Enum.map(fn {label, id} -> {label, Integer.to_string(id)} end)

    options =
      (active_options ++ register_options)
      |> Enum.reject(fn {label, _id} -> label in [nil, "", "-"] end)
      |> Enum.uniq_by(fn {_label, id} -> id end)
      |> Enum.sort_by(fn {label, _id} -> normalize(label) end)

    [{"All choir levels", "all"} | options]
  end

  defp filter_registers_by_scope(registers, :congregation, choir_level_names) do
    filter_registers_by_level(registers, choir_level_names, ["congregation"])
  end

  defp filter_registers_by_scope(registers, :district, choir_level_names) do
    filter_registers_by_level(registers, choir_level_names, ["district"])
  end

  defp filter_registers_by_scope(registers, :area, choir_level_names) do
    filter_registers_by_level(registers, choir_level_names, ["area", "apostle area"])
  end

  defp filter_registers_by_scope(registers, :region, choir_level_names) do
    filter_registers_by_level(registers, choir_level_names, ["region"])
  end

  defp filter_registers_by_level(registers, choir_level_names, expected_levels) do
    Enum.filter(registers, fn register ->
      register
      |> choir_level_ids()
      |> Enum.map(&choir_level_name(choir_level_names, &1))
      |> Enum.any?(&level_matches?(&1, expected_levels))
    end)
  end

  defp filter_registers(registers, filters, congregation_names, choir_level_names) do
    filters = normalize_filters(filters)

    registers
    |> filter_by_search(filters["q"], congregation_names, choir_level_names)
    |> filter_by_exact(:choir_category, filters["choir_category"])
    |> filter_by_exact(:choir_group, filters["choir_group"])
    |> filter_by_choir_level(filters["choir_level"])
    |> filter_by_status(filters["status"])
  end

  defp filter_by_search(registers, search, congregation_names, choir_level_names) do
    search = search |> to_string() |> String.trim() |> String.downcase()

    if search == "" do
      registers
    else
      Enum.filter(registers, fn register ->
        [
          congregation_name(congregation_names, register.congregation_id),
          member_name(register),
          register.first_name,
          register.last_name,
          register.mobile_number,
          register.choir_category,
          register.choir_group,
          choir_level_names(choir_level_names, register),
          register.member_number,
          transfer_status_label(register.transfer_status),
          register.created_by,
          register.updated_by,
          register.status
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

  defp filter_by_exact(registers, _field, value) when value in [nil, "", "all"], do: registers

  defp filter_by_exact(registers, field, value) do
    normalized_value = normalize(value)

    Enum.filter(registers, fn register ->
      register
      |> Map.get(field)
      |> normalize()
      |> Kernel.==(normalized_value)
    end)
  end

  defp filter_by_choir_level(registers, value) when value in [nil, "", "all"], do: registers

  defp filter_by_choir_level(registers, value) do
    case Integer.parse(to_string(value)) do
      {choir_level_id, ""} ->
        Enum.filter(registers, fn register ->
          choir_level_id in choir_level_ids(register)
        end)

      _ ->
        registers
    end
  end

  defp filter_by_status(registers, value) when value in [nil, "", "all"], do: registers

  defp filter_by_status(registers, "active"),
    do: Enum.filter(registers, &active_status?(&1.status))

  defp filter_by_status(registers, "inactive"),
    do: Enum.reject(registers, &active_status?(&1.status))

  defp filter_by_status(registers, _value), do: registers

  defp normalize_filters(filters) do
    Map.merge(@filter_defaults, filters || %{})
    |> Map.update!("q", &String.trim(to_string(&1)))
    |> Map.update!("choir_category", &normalize_filter_value/1)
    |> Map.update!("choir_group", &normalize_filter_value/1)
    |> Map.update!("choir_level", &normalize_filter_value/1)
    |> Map.update!("status", &normalize_status_filter_value/1)
  end

  defp normalize_filter_value(value) do
    value = value |> to_string() |> String.trim()
    if value == "", do: "all", else: value
  end

  defp normalize_status_filter_value(value) do
    case normalize_filter_value(value) |> normalize() do
      "active" -> "active"
      "inactive" -> "inactive"
      _ -> "all"
    end
  end

  defp sort_registers(registers, sort_by, sort_dir, congregation_names, choir_level_names) do
    sorted =
      Enum.sort_by(registers, &sort_value(&1, sort_by, congregation_names, choir_level_names))

    if sort_dir == "desc", do: Enum.reverse(sorted), else: sorted
  end

  defp sort_value(register, "congregation", congregation_names, _choir_level_names),
    do: normalize(congregation_name(congregation_names, register.congregation_id))

  defp sort_value(register, "member", _congregation_names, _choir_level_names),
    do: normalize(member_name(register))

  defp sort_value(register, "first_name", _congregation_names, _choir_level_names),
    do: normalize(register.first_name)

  defp sort_value(register, "last_name", _congregation_names, _choir_level_names),
    do: normalize(register.last_name)

  defp sort_value(register, "mobile_number", _congregation_names, _choir_level_names),
    do: normalize(register.mobile_number)

  defp sort_value(register, "choir_category", _congregation_names, _choir_level_names),
    do: normalize(register.choir_category)

  defp sort_value(register, "choir_group", _congregation_names, _choir_level_names),
    do: normalize(register.choir_group)

  defp sort_value(register, "choir_levels", _congregation_names, choir_level_names),
    do: normalize(choir_level_names(choir_level_names, register))

  defp sort_value(register, "member_number", _congregation_names, _choir_level_names),
    do: normalize(register.member_number)

  defp sort_value(register, "transfer_status", _congregation_names, _choir_level_names),
    do: normalize(register.transfer_status)

  defp sort_value(register, "created_by", _congregation_names, _choir_level_names),
    do: register.created_by || 0

  defp sort_value(register, "updated_by", _congregation_names, _choir_level_names),
    do: register.updated_by || 0

  defp sort_value(register, "status", _congregation_names, _choir_level_names),
    do: normalize(register.status)

  defp sort_value(register, "inserted_at", _congregation_names, _choir_level_names),
    do: register.inserted_at || ~U[1970-01-01 00:00:00Z]

  defp sort_value(register, "updated_at", _congregation_names, _choir_level_names),
    do: register.updated_at || ~U[1970-01-01 00:00:00Z]

  defp sort_value(register, _sort_by, _congregation_names, _choir_level_names),
    do: register.id || 0

  defp normalize(value), do: value |> to_string() |> String.downcase()

  defp level_matches?(level_name, expected_levels) do
    level_name = normalize_level_name(level_name)

    level_name == "all" or
      Enum.any?(expected_levels, fn expected_level ->
        String.contains?(level_name, normalize_level_name(expected_level))
      end)
  end

  defp normalize_level_name(value),
    do: value |> normalize() |> String.replace(~r/\s+/, " ") |> String.trim()

  defp choir_level_checked?(form, value) do
    selected =
      form
      |> selected_choir_level_ids()
      |> Enum.map(&to_string/1)
      |> MapSet.new()

    MapSet.member?(selected, to_string(value))
  end

  defp selected_choir_level_ids(form) do
    ids =
      form[:choir_level_ids_list].value ||
        form[:choir_level_ids].value ||
        form[:choir_level_id].value

    parse_choir_level_ids(ids)
  end

  defp choir_level_ids(register) do
    ids =
      case Map.get(register, :choir_level_ids) do
        nil -> Map.get(register, :choir_level_id)
        "" -> Map.get(register, :choir_level_id)
        value -> value
      end

    parse_choir_level_ids(ids)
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
    |> Enum.map(&parse_integer_string/1)
    |> Enum.reject(&is_nil/1)
    |> Enum.uniq()
  end

  defp parse_integer_string(value) do
    case Integer.parse(value) do
      {id, ""} -> id
      _ -> nil
    end
  end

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

  defp initials(register) do
    [register.first_name, register.last_name]
    |> Enum.map(&(&1 |> to_string() |> String.first()))
    |> Enum.reject(&is_nil/1)
    |> Enum.join()
    |> String.upcase()
    |> case do
      "" -> "M"
      value -> value
    end
  end

  defp member_name(register) do
    [register.first_name, register.last_name]
    |> Enum.map(&(&1 |> to_string() |> String.trim()))
    |> Enum.reject(&(&1 == ""))
    |> Enum.join(" ")
    |> case do
      "" -> "Unnamed member"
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
  defp transferred?(register), do: register.transfer_status == "transferred"

  defp transfer_status_label("transferred"), do: "Transferred"
  defp transfer_status_label(_status), do: "Available"

  defp status_label(status) do
    cond do
      active_status?(status) -> "Active"
      deleted_status?(status) -> "Deleted"
      true -> "Inactive"
    end
  end

  defp modal_subtitle(:new), do: "Add a choir member without leaving the register."
  defp modal_subtitle(:edit), do: "Update member details; checker is set from your login."
  defp modal_subtitle(:transfer), do: "Update this member's register and placement details."
  defp modal_subtitle(:view), do: "Review choir member and audit fields."
  defp modal_subtitle(_action), do: nil

  defp modal_icon(:new), do: "hero-plus"
  defp modal_icon(:edit), do: "hero-pencil-square"
  defp modal_icon(:transfer), do: "hero-arrow-path-rounded-square"
  defp modal_icon(:view), do: "hero-eye"
  defp modal_icon(_action), do: "hero-window"

  defp member_number_preview(nil), do: "Auto generated"
  defp member_number_preview(""), do: "Auto generated"
  defp member_number_preview(value), do: value

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value
end
