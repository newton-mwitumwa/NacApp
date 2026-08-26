defmodule NacAppWeb.OrchestraMemberLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.ApostledistrictService
  alias NacApp.Apostlearea
  alias NacApp.CongregationService
  alias NacApp.OrchestraInstrumentService
  alias NacApp.OrchestraMemberService
  alias NacApp.OrchestraMemberService.OrchestraMember
  alias NacApp.User
  alias NacAppWeb.UserAuth

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 100, 200, 500, 1000]

  @sortable_fields ~w(
    man_number member_name phone_number district congregation area first_instr second_instr
    third_instr fouth_instr instrument_name instrument_category assigned_to ownership status created_by updated_by
  )

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.record_modal
        :if={@live_action in [:new, :edit, :view]}
        title={@page_title}
        subtitle={modal_subtitle(@live_action)}
        icon={modal_icon(@live_action)}
        return_to={~p"/orchestra_members"}
        wide={@live_action != :view}
      >
        <%= if @live_action == :view do %>
          <.orchestra_member_view
            member={@orchestra_member}
            area_names={@area_names}
            district_names={@district_names}
            congregation_names={@congregation_names}
            instrument_labels={@instrument_labels}
            audit_user_names={@audit_user_names}
          />
        <% else %>
          <.orchestra_member_form
            form={@form}
            return_to={~p"/orchestra_members"}
            area_options={@area_options}
            district_options={@district_options}
            congregation_options={@congregation_options}
            instrument_options={@instrument_options}
            ownership_options={@ownership_options}
            status_options={@status_options}
          />
        <% end %>
      </.record_modal>

      <main
        id="orchestra-members-index-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="w-full">
          <div class="page-header flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h2 class="main-content-title text-3xl font-extrabold tracking-normal text-[#11152b]">
                Orchestra Members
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
                  Register
                </li>
                <li class="text-[#c5cada]">/</li>
                <li class="breadcrumb-item active text-[#5f6682]" aria-current="page">
                  Orchestra Register
                </li>
              </ol>
            </div>

            <.link
              patch={~p"/orchestra_members/new"}
              class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/20"
            >
              <.icon name="hero-plus" class="size-5" /> New Orchestra Member
            </.link>
          </div>

          <div class="mt-7 overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
            <div class="flex flex-col gap-4 border-b border-[#eef0f7] px-5 py-5 xl:flex-row xl:items-center xl:justify-between">
              <div>
                <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                  Orchestra register
                </p>
                <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">
                  Orchestra member register
                </h3>
              </div>

              <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
                <.form
                  for={@filter_form}
                  id="orchestra-members-filter-form"
                  phx-change="filter"
                  class="grid gap-3 sm:grid-cols-2 xl:grid-cols-8"
                >
                  <div class="relative sm:col-span-2">
                    <.icon
                      name="hero-magnifying-glass"
                      class="pointer-events-none absolute left-4 top-1/2 size-5 -translate-y-1/2 text-[#8b92ad]"
                    />
                    <.input
                      field={@filter_form[:q]}
                      type="search"
                      autocomplete="off"
                      placeholder="Search orchestra members..."
                      class="w-full rounded-full border border-[#e2e6f3] bg-[#f9faff] py-3 pl-12 pr-4 text-sm font-semibold text-[#151936] outline-none transition placeholder:text-[#9aa0b8] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
                    />
                  </div>
                  <.input
                    field={@filter_form[:status]}
                    type="select"
                    options={filter_status_options()}
                    class="rounded-full border border-[#e2e6f3] bg-[#f9faff] px-4 py-3 text-sm font-bold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
                  />
                  <.input
                    field={@filter_form[:ownership]}
                    type="select"
                    options={filter_ownership_options()}
                    class="rounded-full border border-[#e2e6f3] bg-[#f9faff] px-4 py-3 text-sm font-bold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
                  />
                  <.input
                    field={@filter_form[:assignment]}
                    type="select"
                    options={filter_assignment_options()}
                    class="rounded-full border border-[#e2e6f3] bg-[#f9faff] px-4 py-3 text-sm font-bold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
                  />
                  <.input
                    field={@filter_form[:area_id]}
                    type="select"
                    options={filter_area_options()}
                    class="rounded-full border border-[#e2e6f3] bg-[#f9faff] px-4 py-3 text-sm font-bold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
                  />
                  <.input
                    field={@filter_form[:district_id]}
                    type="select"
                    options={filter_district_options()}
                    class="rounded-full border border-[#e2e6f3] bg-[#f9faff] px-4 py-3 text-sm font-bold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
                  />
                  <.input
                    field={@filter_form[:congregation_id]}
                    type="select"
                    options={filter_congregation_options()}
                    class="rounded-full border border-[#e2e6f3] bg-[#f9faff] px-4 py-3 text-sm font-bold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
                  />
                </.form>

                <div class="flex items-center gap-2 rounded-full bg-[#f5f6fb] px-4 py-3 text-sm font-bold text-[#727997]">
                  <.icon name="hero-table-cells" class="size-5 text-[#5261d6]" />
                  {@total_count} records
                </div>
              </div>
            </div>

            <div class="max-w-full overflow-x-auto">
              <table id="orchestra-members-table" class="w-full min-w-[120rem] text-left text-sm">
                <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                  <tr>
                    <th :for={{field, label} <- @table_columns} class="px-5 py-4">
                      <.sort_button
                        field={field}
                        label={label}
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">Actions</th>
                  </tr>
                </thead>
                <tbody id="orchestra-members" phx-update="stream" class="divide-y divide-[#eef0f7]">
                  <tr id="orchestra-members-empty" class="hidden only:table-row">
                    <td
                      colspan={@table_colspan + 1}
                      class="px-5 py-12 text-center text-sm font-bold text-[#8b92ad]"
                    >
                      No orchestra members found.
                    </td>
                  </tr>
                  <tr
                    :for={{id, member} <- @streams.orchestra_members}
                    id={id}
                    class="transition hover:bg-[#fafbff]"
                  >
                    <td class="px-5 py-4 font-extrabold text-[#151936]">
                      {blank(member.man_number)}
                    </td>
                    <td class="px-5 py-4 font-extrabold text-[#151936]">
                      {blank(member.member_name)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {blank(member.phone_number)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {district_name(@district_names, member.district_id)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {congregation_name(@congregation_names, member.congregation_id)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {area_name(@area_names, member.area_id)}
                    </td>
                    <td
                      :if={Enum.member?(@visible_instr_columns, "first_instr")}
                      class="px-5 py-4 font-semibold text-[#626987]"
                    >
                      <.check_value checked={member.first_instr} />
                    </td>
                    <td
                      :if={Enum.member?(@visible_instr_columns, "second_instr")}
                      class="px-5 py-4 font-semibold text-[#626987]"
                    >
                      <.check_value checked={member.second_instr} />
                    </td>
                    <td
                      :if={Enum.member?(@visible_instr_columns, "third_instr")}
                      class="px-5 py-4 font-semibold text-[#626987]"
                    >
                      <.check_value checked={member.third_instr} />
                    </td>
                    <td
                      :if={Enum.member?(@visible_instr_columns, "fouth_instr")}
                      class="px-5 py-4 font-semibold text-[#626987]"
                    >
                      <.check_value checked={member.fouth_instr} />
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {blank(member.instrument_name)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {blank(member.instrument_category)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {assigned_label(@instrument_labels, member)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {ownership_label(member.ownership)}
                    </td>
                    <td class="px-5 py-4">
                      <span class={[
                        "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                        active_status?(member.status) && "bg-[#eafaf0] text-[#159a50]",
                        !active_status?(member.status) && "bg-[#eef4ff] text-[#4171d6]"
                      ]}>
                        {status_label(member.status)}
                      </span>
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {audit_name(@audit_user_names, member.created_by)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {audit_name(@audit_user_names, member.updated_by)}
                    </td>
                    <td class="px-5 py-4">
                      <details class="relative">
                        <summary class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white shadow-[0_10px_20px_rgba(82,97,214,0.2)] transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden">
                          Options <.icon name="hero-chevron-down" class="size-4" />
                        </summary>
                        <div class="absolute right-0 z-20 mt-2 w-44 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                          <.link
                            patch={~p"/orchestra_members/#{member}/view"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-eye" class="size-4" /> View
                          </.link>
                          <.link
                            patch={~p"/orchestra_members/#{member}/edit"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-pencil-square" class="size-4" /> Edit
                          </.link>
                          <.link
                            :if={active_status?(member.status)}
                            phx-click="deactivate"
                            phx-value-id={member.id}
                            data-confirm="Deactivate this orchestra member?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#d88400] transition hover:bg-[#fff7e8]"
                          >
                            <.icon name="hero-no-symbol" class="size-4" /> Deactivate
                          </.link>
                          <.link
                            :if={!active_status?(member.status)}
                            phx-click="active"
                            phx-value-id={member.id}
                            data-confirm="Activate this orchestra member?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#159a50] transition hover:bg-[#eafaf0]"
                          >
                            <.icon name="hero-check-circle" class="size-4" /> Activate
                          </.link>
                          <.link
                            phx-click="delete"
                            phx-value-id={member.id}
                            data-confirm="Delete this orchestra member?"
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
                id="orchestra-members-per-page-form"
                phx-change="per_page"
                class="flex items-center gap-2"
              >
                <label for="orchestra-members-per-page" class="text-sm font-bold text-[#727997]">
                  Rows
                </label>
                <select
                  id="orchestra-members-per-page"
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
                  id="orchestra-members-prev-page"
                  type="button"
                  phx-click="page"
                  phx-value-page={@page - 1}
                  disabled={@page <= 1}
                  class="inline-flex items-center gap-2 rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
                >
                  <.icon name="hero-chevron-left" class="size-4" /> Previous
                </button>
                <button
                  id="orchestra-members-next-page"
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
     |> assign(:page_title, "Orchestra Members")
     |> assign(:orchestra_member, nil)
     |> assign(:form, nil)
     |> assign(:audit_user_names, %{})
     |> assign(:area_names, %{})
     |> assign(:district_names, %{})
     |> assign(:congregation_names, %{})
     |> assign(:instrument_labels, %{})
     |> assign(:area_options, area_options())
     |> assign(:district_options, district_options())
     |> assign(:congregation_options, congregation_options())
     |> assign(:instrument_options, instrument_options())
     |> assign(:ownership_options, ownership_options())
     |> assign(:status_options, status_options())
     |> assign(:search, "")
     |> assign(:status_filter, "")
     |> assign(:ownership_filter, "")
     |> assign(:assignment_filter, "")
     |> assign(:area_filter, "")
     |> assign(:district_filter, "")
     |> assign(:congregation_filter, "")
     |> assign(:sort_by, "man_number")
     |> assign(:sort_dir, "asc")
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> load_orchestra_members()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :new, _params) do
    orchestra_member = %OrchestraMember{ownership: "church", status: "D"}

    socket
    |> assign(:page_title, "Add Orchestra Member")
    |> assign(:orchestra_member, orchestra_member)
    |> assign(:form, to_form(OrchestraMemberService.change_orchestra_member(orchestra_member)))
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    orchestra_member = OrchestraMemberService.get_orchestra_member!(id)

    socket
    |> assign(:page_title, "Edit Orchestra Member")
    |> assign(:orchestra_member, orchestra_member)
    |> merge_lookup_names([orchestra_member])
    |> assign(:form, to_form(OrchestraMemberService.change_orchestra_member(orchestra_member)))
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    orchestra_member = OrchestraMemberService.get_orchestra_member!(id)

    socket
    |> assign(:page_title, "View Orchestra Member")
    |> assign(:orchestra_member, orchestra_member)
    |> merge_lookup_names([orchestra_member])
    |> assign(:form, nil)
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Orchestra Members")
    |> assign(:orchestra_member, nil)
    |> assign(:form, nil)
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    {:ok, _member} =
      OrchestraMemberService.soft_delete_orchestra_member(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Orchestra member deleted successfully")
     |> load_orchestra_members()}
  end

  @impl true
  def handle_event("active", %{"id" => id}, socket) do
    {:ok, _member} =
      OrchestraMemberService.activate_orchestra_member(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Orchestra member activated successfully")
     |> load_orchestra_members()}
  end

  @impl true
  def handle_event("deactivate", %{"id" => id}, socket) do
    {:ok, _member} =
      OrchestraMemberService.deactivate_orchestra_member(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Orchestra member deactivated successfully")
     |> load_orchestra_members()}
  end

  @impl true
  def handle_event("search", %{"filter" => %{"q" => search}}, socket) do
    {:noreply,
     socket
     |> assign(:search, search)
     |> assign(:page, 1)
     |> load_orchestra_members()}
  end

  @impl true
  def handle_event("filter", %{"filter" => filters}, socket) do
    {:noreply,
     socket
     |> assign(:search, Map.get(filters, "q", ""))
     |> assign(:status_filter, Map.get(filters, "status", ""))
     |> assign(:ownership_filter, Map.get(filters, "ownership", ""))
     |> assign(:assignment_filter, Map.get(filters, "assignment", ""))
     |> assign(:area_filter, Map.get(filters, "area_id", ""))
     |> assign(:district_filter, Map.get(filters, "district_id", ""))
     |> assign(:congregation_filter, Map.get(filters, "congregation_id", ""))
     |> assign(:page, 1)
     |> load_orchestra_members()}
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
     |> load_orchestra_members()}
  end

  def handle_event("sort", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("page", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(:page, parse_page(page))
     |> load_orchestra_members()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_orchestra_members()}
  end

  @impl true
  def handle_event("validate", %{"orchestra_member" => params}, socket) do
    params = put_instrument_name_from_assignment(params)

    changeset =
      OrchestraMemberService.change_orchestra_member(socket.assigns.orchestra_member, params)

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"orchestra_member" => params}, socket) do
    save_orchestra_member(socket, socket.assigns.live_action, params)
  end

  defp save_orchestra_member(socket, :new, params) do
    current_user_id = UserAuth.current_user_id(socket)

    params =
      params
      |> put_instrument_name_from_assignment()
      |> UserAuth.put_current_user_audit_attrs(socket, :create)
      |> Map.put("updated_by", current_user_id)

    case OrchestraMemberService.create_orchestra_member(params) do
      {:ok, _member} ->
        {:noreply,
         socket
         |> put_flash(:info, "Orchestra member added successfully")
         |> load_orchestra_members()
         |> push_patch(to: ~p"/orchestra_members")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_orchestra_member(socket, :edit, params) do
    params =
      params
      |> put_instrument_name_from_assignment()
      |> Map.put("updated_by", UserAuth.current_user_id(socket))

    case OrchestraMemberService.update_orchestra_member(socket.assigns.orchestra_member, params) do
      {:ok, _member} ->
        {:noreply,
         socket
         |> put_flash(:info, "Orchestra member updated successfully")
         |> load_orchestra_members()
         |> push_patch(to: ~p"/orchestra_members")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp put_instrument_name_from_assignment(params) do
    assigned_to = params |> Map.get("assigned_to", "") |> to_string() |> String.trim()

    if assigned_to == "" do
      params
    else
      Map.put(params, "instrument_name", assigned_to)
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

  attr :checked, :boolean, required: true

  defp check_value(assigns) do
    ~H"""
    <span
      :if={@checked}
      class="inline-flex size-7 items-center justify-center rounded-full bg-[#eafaf0] text-[#159a50]"
      aria-label="Selected"
    >
      <.icon name="hero-check" class="size-4" />
    </span>
    <span :if={!@checked} aria-label="Not selected"></span>
    """
  end

  attr :form, :any, required: true
  attr :return_to, :string, required: true
  attr :area_options, :list, required: true
  attr :district_options, :list, required: true
  attr :congregation_options, :list, required: true
  attr :instrument_options, :list, required: true
  attr :ownership_options, :list, required: true
  attr :status_options, :list, required: true

  defp orchestra_member_form(assigns) do
    ~H"""
    <.form
      for={@form}
      id="orchestra-member-form"
      phx-change="validate"
      phx-submit="save"
      class="space-y-6"
    >
      <div class="hidden">
        <.input field={@form[:created_by]} type="number" />
        <.input field={@form[:updated_by]} type="number" />
      </div>

      <div class="grid gap-4 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 sm:grid-cols-2 sm:p-5">
        <div class="rounded-lg border border-[#dce3ef] bg-[#f8fbff] px-3.5 py-3">
          <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#8b92ad]">
            Man number
          </p>
          <p class="mt-2 text-sm font-extrabold text-[#11152b]">
            {man_number_preview(@form[:man_number].value)}
          </p>
          <p class="mt-1 text-xs font-semibold text-[#66708f]">
            The system assigns a random 6-digit number when this orchestra member is saved.
          </p>
        </div>
        <.input
          field={@form[:member_name]}
          type="text"
          label="Full Names"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:phone_number]}
          type="text"
          label="Phone number"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:area_id]}
          type="select"
          label="Area"
          options={@area_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:district_id]}
          type="select"
          label="District"
          options={@district_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:congregation_id]}
          type="select"
          label="Congragations"
          options={@congregation_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <fieldset class="space-y-3 rounded-lg border border-[#dce3ef] bg-white p-4 sm:col-span-2">
          <legend class="px-1 text-sm font-extrabold text-[#11152b]">Instrument level</legend>
          <div class="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
            <.input
              field={@form[:first_instr]}
              type="checkbox"
              label="First Voice"
              class="size-4 rounded border-[#cfd6e6] text-[#5261d6] focus:ring-[#5261d6]/20"
            />
            <.input
              field={@form[:second_instr]}
              type="checkbox"
              label="Second Voice"
              class="size-4 rounded border-[#cfd6e6] text-[#5261d6] focus:ring-[#5261d6]/20"
            />
            <.input
              field={@form[:third_instr]}
              type="checkbox"
              label="Third Voice"
              class="size-4 rounded border-[#cfd6e6] text-[#5261d6] focus:ring-[#5261d6]/20"
            />
            <.input
              field={@form[:fouth_instr]}
              type="checkbox"
              label="Fouth Voice"
              class="size-4 rounded border-[#cfd6e6] text-[#5261d6] focus:ring-[#5261d6]/20"
            />
          </div>
        </fieldset>
        <div class="hidden">
          <.input field={@form[:instrument_name]} type="text" />
        </div>
        <.input
          field={@form[:instrument_category]}
          type="text"
          label="Instrument category"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:assigned_to]}
          type="select"
          label="Assigned"
          prompt="Select instrument"
          options={@instrument_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:ownership]}
          type="select"
          label="Church/Personal"
          options={@ownership_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:status]}
          type="select"
          label="Status"
          options={@status_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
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
          class="inline-flex items-center justify-center gap-2 rounded-lg bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_12px_26px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2]"
        >
          <.icon name="hero-check" class="size-5" /> Save Orchestra Member
        </.button>
      </footer>
    </.form>
    """
  end

  attr :member, :any, required: true
  attr :area_names, :map, required: true
  attr :district_names, :map, required: true
  attr :congregation_names, :map, required: true
  attr :instrument_labels, :map, required: true
  attr :audit_user_names, :map, required: true

  defp orchestra_member_view(assigns) do
    ~H"""
    <div class="grid gap-4 sm:grid-cols-2">
      <.detail label="Man Number" value={@member.man_number} />
      <.detail label="Full Names" value={@member.member_name} />
      <.detail label="Phone Number" value={@member.phone_number} />
      <.detail label="Area" value={area_name(@area_names, @member.area_id)} />
      <.detail label="District" value={district_name(@district_names, @member.district_id)} />
      <.detail
        label="Congragations"
        value={congregation_name(@congregation_names, @member.congregation_id)}
      />
      <.detail label="First Instr" value={checked_label(@member.first_instr)} />
      <.detail label="Second Instr" value={checked_label(@member.second_instr)} />
      <.detail label="Third Instr" value={checked_label(@member.third_instr)} />
      <.detail label="Fouth Instr" value={checked_label(@member.fouth_instr)} />
      <.detail label="Instrument Name" value={@member.instrument_name} />
      <.detail label="Instrument Category" value={@member.instrument_category} />
      <.detail label="Assigned" value={assigned_label(@instrument_labels, @member)} />
      <.detail label="Church/Personal" value={ownership_label(@member.ownership)} />
      <.detail label="Status" value={status_label(@member.status)} />
      <.detail label="CreatedBy" value={audit_name(@audit_user_names, @member.created_by)} />
      <.detail label="UpdatedBy" value={audit_name(@audit_user_names, @member.updated_by)} />
      <.detail label="Date Created" value={format_datetime(@member.inserted_at)} />
      <.detail label="Last Modified" value={format_datetime(@member.updated_at)} />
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

  defp load_orchestra_members(socket) do
    members =
      OrchestraMemberService.list_orchestra_members()
      |> Enum.reject(&deleted_status?(&1.status))

    lookup_names = lookup_name_maps(members)

    members =
      members
      |> filter_orchestra_members(socket.assigns.search, socket.assigns, lookup_names)
      |> sort_orchestra_members(socket.assigns.sort_by, socket.assigns.sort_dir, lookup_names)

    total_count = length(members)
    total_pages = total_pages(total_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    page_members =
      members
      |> Enum.drop((page - 1) * socket.assigns.per_page)
      |> Enum.take(socket.assigns.per_page)

    page_lookup_names = lookup_name_maps(page_members)
    visible_instr_columns = visible_instr_columns(page_members)
    table_columns = table_columns(visible_instr_columns)

    socket
    |> assign(
      :filter_form,
      to_form(
        %{
          "q" => socket.assigns.search,
          "status" => socket.assigns.status_filter,
          "ownership" => socket.assigns.ownership_filter,
          "assignment" => socket.assigns.assignment_filter,
          "area_id" => socket.assigns.area_filter,
          "district_id" => socket.assigns.district_filter,
          "congregation_id" => socket.assigns.congregation_filter
        },
        as: :filter
      )
    )
    |> assign(:total_count, total_count)
    |> assign(:total_pages, total_pages)
    |> assign(:page, page)
    |> assign(
      :per_page_form,
      to_form(%{"value" => Integer.to_string(socket.assigns.per_page)}, as: :per_page)
    )
    |> assign(:audit_user_names, page_lookup_names.audit_user_names)
    |> assign(:area_names, page_lookup_names.area_names)
    |> assign(:district_names, page_lookup_names.district_names)
    |> assign(:congregation_names, page_lookup_names.congregation_names)
    |> assign(:instrument_labels, page_lookup_names.instrument_labels)
    |> assign(:visible_instr_columns, visible_instr_columns)
    |> assign(:table_columns, table_columns)
    |> assign(:table_colspan, length(table_columns))
    |> stream(:orchestra_members, page_members, reset: true)
  end

  defp table_columns(visible_instr_columns) do
    base_columns = [
      {"man_number", "Man Number"},
      {"member_name", "Full Names"},
      {"phone_number", "Phone Number"},
      {"district", "District"},
      {"congregation", "Congragations"},
      {"area", "Area"}
    ]

    instrument_columns =
      Enum.filter(instrument_columns(), fn {field, _label} ->
        field in visible_instr_columns
      end)

    base_columns ++
      instrument_columns ++
      [
        {"instrument_name", "Instrument Name"},
        {"instrument_category", "Instrument Category"},
        {"assigned_to", "Assigned"},
        {"ownership", "Church/Personal"},
        {"status", "Status"},
        {"created_by", "CreatedBy"},
        {"updated_by", "UpdatedBy"}
      ]
  end

  defp instrument_columns do
    [
      {"first_instr", "First Instr"},
      {"second_instr", "Second Instr"},
      {"third_instr", "Third Instr"},
      {"fouth_instr", "Fouth Instr"}
    ]
  end

  defp visible_instr_columns(members) do
    Enum.filter(instrument_columns(), fn {field, _label} ->
      Enum.any?(members, &checked_instrument?(&1, field))
    end)
    |> Enum.map(fn {field, _label} -> field end)
  end

  defp checked_instrument?(member, "first_instr"), do: member.first_instr
  defp checked_instrument?(member, "second_instr"), do: member.second_instr
  defp checked_instrument?(member, "third_instr"), do: member.third_instr
  defp checked_instrument?(member, "fouth_instr"), do: member.fouth_instr

  defp area_options do
    Apostlearea.list_active_apostlearea()
    |> Enum.map(&{&1.apostlearea_name, &1.id})
  end

  defp district_options do
    ApostledistrictService.list_active_apostledistricts()
    |> Enum.map(&{&1.apostledistrict_name, &1.id})
  end

  defp congregation_options do
    CongregationService.list_active_congregations()
    |> Enum.map(&{&1.congrgation_name, &1.id})
  end

  defp instrument_options do
    OrchestraInstrumentService.list_orchestra_instruments()
    |> Enum.reject(&deleted_status?(&1.status))
    |> Enum.sort_by(&normalize(&1.instrument_name))
    |> Enum.map(fn instrument ->
      label = instrument_label(instrument)

      {label, label}
    end)
    |> Enum.uniq_by(fn {_label, value} -> value end)
  end

  defp instrument_label(instrument) do
    [instrument.instrument_name, instrument.asset_tag]
    |> Enum.reject(&blank_value?/1)
    |> Enum.join(" - ")
  end

  defp instrument_label_map do
    OrchestraInstrumentService.list_orchestra_instruments()
    |> Enum.reject(&deleted_status?(&1.status))
    |> Enum.flat_map(fn instrument ->
      label = instrument_label(instrument)

      [
        {normalize(instrument.instrument_name), label},
        {normalize(label), label}
      ]
    end)
    |> Map.new()
  end

  defp assigned_label(instrument_labels, member) do
    assigned_to = member.assigned_to |> to_string() |> String.trim()

    cond do
      assigned_to == "" ->
        "-"

      true ->
        Map.get(instrument_labels, normalize(assigned_to), assigned_to)
    end
  end

  defp status_options do
    [{"Active", "A"}, {"Inactive", "D"}]
  end

  defp ownership_options do
    [{"Church", "church"}, {"Personal", "personal"}]
  end

  defp filter_status_options do
    [{"All Statuses", ""}, {"Active", "A"}, {"Inactive", "D"}]
  end

  defp filter_ownership_options do
    [{"All Ownership", ""}, {"Church", "church"}, {"Personal", "personal"}]
  end

  defp filter_assignment_options do
    [{"All Assignments", ""}, {"Assigned", "assigned"}, {"Returned", "returned"}]
  end

  defp filter_area_options do
    [{"All Areas", ""} | area_options()]
  end

  defp filter_district_options do
    [{"All Districts", ""} | district_options()]
  end

  defp filter_congregation_options do
    [{"All Congregations", ""} | congregation_options()]
  end

  defp lookup_name_maps(records) do
    %{
      audit_user_names: audit_user_names(records),
      area_names: area_names(records),
      district_names: district_names(records),
      congregation_names: congregation_names(records),
      instrument_labels: instrument_label_map()
    }
  end

  defp merge_lookup_names(socket, records) do
    names = lookup_name_maps(records)

    socket
    |> assign(
      :audit_user_names,
      Map.merge(socket.assigns.audit_user_names, names.audit_user_names)
    )
    |> assign(:area_names, Map.merge(socket.assigns.area_names, names.area_names))
    |> assign(:district_names, Map.merge(socket.assigns.district_names, names.district_names))
    |> assign(
      :congregation_names,
      Map.merge(socket.assigns.congregation_names, names.congregation_names)
    )
    |> assign(
      :instrument_labels,
      Map.merge(socket.assigns.instrument_labels, names.instrument_labels)
    )
  end

  defp audit_user_names(records) do
    records
    |> Enum.flat_map(&[&1.created_by, &1.updated_by])
    |> User.user_name_map()
  end

  defp area_names(records) do
    records
    |> Enum.map(& &1.area_id)
    |> Apostlearea.apostlearea_name_map()
  end

  defp district_names(records) do
    records
    |> Enum.map(& &1.district_id)
    |> ApostledistrictService.apostledistrict_name_map()
  end

  defp congregation_names(records) do
    records
    |> Enum.map(& &1.congregation_id)
    |> CongregationService.congregation_name_map()
  end

  defp filter_orchestra_members(members, search, filters, names) do
    search = search |> to_string() |> String.trim() |> String.downcase()

    Enum.filter(members, fn member ->
      matches_member_filters?(member, filters) and
        (search == "" or member_matches_search?(member, search, names))
    end)
  end

  defp matches_member_filters?(member, filters) do
    status_filter = filters.status_filter |> to_string()
    ownership_filter = filters.ownership_filter |> to_string()
    assignment_filter = filters.assignment_filter |> to_string()
    area_filter = filters.area_filter |> to_string()
    district_filter = filters.district_filter |> to_string()
    congregation_filter = filters.congregation_filter |> to_string()

    status_match? = status_filter == "" or member.status == status_filter
    ownership_match? = ownership_filter == "" or member.ownership == ownership_filter
    area_match? = area_filter == "" or to_string(member.area_id) == area_filter
    district_match? = district_filter == "" or to_string(member.district_id) == district_filter

    congregation_match? =
      congregation_filter == "" or to_string(member.congregation_id) == congregation_filter

    assignment_match? =
      case assignment_filter do
        "" ->
          true

        "assigned" ->
          !blank_value?(member.assigned_to) and normalize(member.assigned_to) != "returned"

        "returned" ->
          normalize(member.assigned_to) == "returned"

        _invalid ->
          true
      end

    status_match? and ownership_match? and area_match? and district_match? and
      congregation_match? and assignment_match?
  end

  defp member_matches_search?(member, search, names) do
    [
      member.man_number,
      member.member_name,
      member.phone_number,
      district_name(names.district_names, member.district_id),
      congregation_name(names.congregation_names, member.congregation_id),
      area_name(names.area_names, member.area_id),
      checked_label(member.first_instr),
      checked_label(member.second_instr),
      checked_label(member.third_instr),
      checked_label(member.fouth_instr),
      member.instrument_name,
      member.instrument_category,
      assigned_label(names.instrument_labels, member),
      ownership_label(member.ownership),
      member.status,
      audit_name(names.audit_user_names, member.created_by),
      audit_name(names.audit_user_names, member.updated_by)
    ]
    |> Enum.any?(fn value ->
      value
      |> to_string()
      |> String.downcase()
      |> String.contains?(search)
    end)
  end

  defp sort_orchestra_members(members, sort_by, sort_dir, names) do
    sorted = Enum.sort_by(members, &sort_value(&1, sort_by, names))
    if sort_dir == "desc", do: Enum.reverse(sorted), else: sorted
  end

  defp sort_value(member, "man_number", _names), do: normalize(member.man_number)
  defp sort_value(member, "member_name", _names), do: normalize(member.member_name)
  defp sort_value(member, "phone_number", _names), do: normalize(member.phone_number)
  defp sort_value(member, "first_instr", _names), do: member.first_instr
  defp sort_value(member, "second_instr", _names), do: member.second_instr
  defp sort_value(member, "third_instr", _names), do: member.third_instr
  defp sort_value(member, "fouth_instr", _names), do: member.fouth_instr
  defp sort_value(member, "instrument_name", _names), do: normalize(member.instrument_name)

  defp sort_value(member, "instrument_category", _names),
    do: normalize(member.instrument_category)

  defp sort_value(member, "assigned_to", names),
    do: normalize(assigned_label(names.instrument_labels, member))

  defp sort_value(member, "ownership", _names), do: normalize(ownership_label(member.ownership))

  defp sort_value(member, "status", _names), do: normalize(member.status)

  defp sort_value(member, "district", names),
    do: normalize(district_name(names.district_names, member.district_id))

  defp sort_value(member, "congregation", names),
    do: normalize(congregation_name(names.congregation_names, member.congregation_id))

  defp sort_value(member, "area", names),
    do: normalize(area_name(names.area_names, member.area_id))

  defp sort_value(member, "created_by", names),
    do: normalize(audit_name(names.audit_user_names, member.created_by))

  defp sort_value(member, "updated_by", names),
    do: normalize(audit_name(names.audit_user_names, member.updated_by))

  defp sort_value(member, _sort_by, _names), do: member.id || 0

  defp audit_name(_names, nil), do: "-"
  defp audit_name(names, id), do: Map.get(names, id, "User #{id}")

  defp area_name(_names, nil), do: "-"
  defp area_name(names, id), do: Map.get(names, id, "Area #{id}")

  defp district_name(_names, nil), do: "-"
  defp district_name(names, id), do: Map.get(names, id, "District #{id}")

  defp congregation_name(_names, nil), do: "-"
  defp congregation_name(names, id), do: Map.get(names, id, "Congragation #{id}")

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

  defp active_status?(status), do: status in ["A", "active", "Active"]
  defp deleted_status?(status), do: status in ["DEL", "deleted", "Deleted"]

  defp format_datetime(nil), do: "-"

  defp format_datetime(%DateTime{} = datetime),
    do: Calendar.strftime(datetime, "%d/%m/%Y %H:%M:%S")

  defp format_datetime(%NaiveDateTime{} = datetime),
    do: Calendar.strftime(datetime, "%d/%m/%Y %H:%M:%S")

  defp ownership_label("church"), do: "Church"
  defp ownership_label("personal"), do: "Personal"
  defp ownership_label(value), do: blank(value)

  defp status_label(status) do
    cond do
      active_status?(status) -> "Active"
      deleted_status?(status) -> "Deleted"
      true -> "Inactive"
    end
  end

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value

  defp blank_value?(nil), do: true
  defp blank_value?(""), do: true
  defp blank_value?(_value), do: false

  defp man_number_preview(nil), do: "Auto generated"
  defp man_number_preview(""), do: "Auto generated"
  defp man_number_preview(value), do: value

  defp checked_label(true), do: "Selected"
  defp checked_label(_value), do: "Not selected"

  defp modal_subtitle(:new), do: "Add an orchestra member to the register."
  defp modal_subtitle(:edit), do: "Update the orchestra member details."
  defp modal_subtitle(:view), do: "Review the orchestra member and audit fields."
  defp modal_subtitle(_action), do: nil

  defp modal_icon(:new), do: "hero-plus"
  defp modal_icon(:edit), do: "hero-pencil-square"
  defp modal_icon(:view), do: "hero-eye"
  defp modal_icon(_action), do: "hero-window"
end
