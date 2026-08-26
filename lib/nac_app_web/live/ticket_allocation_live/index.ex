defmodule NacAppWeb.TicketAllocationLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.TicketAllocationService
  alias NacApp.TicketAllocationService.TicketAllocation
  alias NacApp.TicketClassService
  alias NacApp.ProgramEventService
  alias NacApp.User
  alias NacAppWeb.UserAuth

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 200, 500, 1000, 2000, 5000, 10000]
  @sortable_fields ~w(receipt_number class_name first_name last_name created_by updated_by status inserted_at updated_at)

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.record_modal
        :if={@live_action in [:new, :edit, :view, :print_setup]}
        title={@page_title}
        subtitle={modal_subtitle(@live_action)}
        icon={modal_icon(@live_action)}
        return_to={~p"/ticket_allocation"}
        wide={@live_action in [:new, :edit]}
      >
        <%= case @live_action do %>
          <% :view -> %>
            <.ticket_allocation_view
              ticket_allocation={@ticket_allocation}
              ticket_class_names={@ticket_class_names}
              audit_user_names={@audit_user_names}
            />
          <% :print_setup -> %>
            <.ticket_print_setup_form
              form={@print_setup_form}
              ticket_class_options={@ticket_class_options}
              program_event_options={@program_event_options}
              return_to={~p"/ticket_allocation"}
              ticket_allocation={@ticket_allocation}
              print_filter_options={TicketAllocationService.print_filter_options()}
              print_filter_label={TicketAllocationService.print_filter_label(@print_filter)}
            />
          <% _ -> %>
            <.ticket_allocation_form
              form={@form}
              return_to={~p"/ticket_allocation"}
              ticket_class_options={@ticket_class_options}
              receipt_preview={@receipt_preview}
            />
        <% end %>
      </.record_modal>

      <main
        id="ticket-allocations-index-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="w-full">
          <div class="page-header flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h2 class="main-content-title text-3xl font-extrabold tracking-normal text-[#11152b]">
                Ticket Allocations
              </h2>
              <ol class="breadcrumb mt-3 flex flex-wrap items-center gap-2 text-sm font-semibold text-[#8b92ad]">
                <li>
                  <.link
                    navigate={~p"/dashboard"}
                    class="text-[#5261d6] transition hover:text-[#10143b]"
                  >
                    Home
                  </.link>
                </li>
                <li class="text-[#c5cada]">/</li>
                <li class="text-[#5f6682]">Ticket Management</li>
                <li class="text-[#c5cada]">/</li>
                <li class="text-[#5f6682]">Ticket Allocation</li>
              </ol>
            </div>

            <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
              <.link
                patch={~p"/ticket_allocation/print-setup"}
                class="inline-flex items-center justify-center gap-2 rounded-full border border-[#dde2ef] bg-white px-5 py-3 text-sm font-extrabold text-[#10143b] shadow-[0_12px_24px_rgba(20,27,72,0.08)] transition hover:-translate-y-0.5 hover:border-[#ff9818] hover:text-[#ff9818] focus:outline-none focus:ring-4 focus:ring-[#ff9818]/15"
              >
                <.icon name="hero-printer" class="size-5" /> Print Multiple
              </.link>
              <.link
                patch={~p"/ticket_allocation/new"}
                class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/20"
              >
                <.icon name="hero-plus" class="size-5" /> New Ticket Allocation
              </.link>
            </div>
          </div>

          <div class="mt-7 overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
            <div class="flex flex-col gap-4 border-b border-[#eef0f7] px-5 py-5 xl:flex-row xl:items-center xl:justify-between">
              <div>
                <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                  Ticket management
                </p>
                <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">
                  Ticket allocation maintenance
                </h3>
              </div>

              <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
                <.form
                  for={@filter_form}
                  id="ticket-allocations-search-form"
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
                    placeholder="Search ticket allocations..."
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
              <table id="ticket-allocations-table" class="w-full min-w-[74rem] text-left text-sm">
                <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                  <tr>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="receipt_number"
                        label="Receipt"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="class_name"
                        label="Class"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="first_name"
                        label="First Name"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="last_name"
                        label="Last Name"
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
                <tbody id="ticket-allocations" phx-update="stream" class="divide-y divide-[#eef0f7]">
                  <tr id="ticket-allocations-empty" class="hidden only:table-row">
                    <td colspan="7" class="px-5 py-12 text-center text-sm font-bold text-[#8b92ad]">
                      No ticket allocations found.
                    </td>
                  </tr>
                  <tr
                    :for={{id, ticket_allocation} <- @streams.ticket_allocations}
                    id={id}
                    class="transition hover:bg-[#fafbff]"
                  >
                    <td class="px-5 py-4">
                      <div class="flex items-center gap-3">
                        <span class="grid size-10 shrink-0 place-items-center rounded-full bg-[#eef1ff] text-sm font-extrabold text-[#5261d6]">
                          {initials(ticket_allocation.receipt_number)}
                        </span>
                        <div>
                          <p class="font-extrabold text-[#151936]">
                            {ticket_allocation.receipt_number}
                          </p>
                          <p class="mt-0.5 text-xs font-semibold text-[#8b92ad]">
                            ID #{ticket_allocation.id}
                          </p>
                        </div>
                      </div>
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {ticket_class_name(@ticket_class_names, ticket_allocation.class_id)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {ticket_allocation.first_name}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {ticket_allocation.last_name}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {format_datetime(ticket_allocation.updated_at)}
                    </td>
                    <td class="px-5 py-4">
                      <span class={[
                        "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                        active_status?(ticket_allocation.status) && "bg-[#eafaf0] text-[#159a50]",
                        !active_status?(ticket_allocation.status) && "bg-[#eef4ff] text-[#4171d6]"
                      ]}>
                        {status_label(ticket_allocation.status)}
                      </span>
                    </td>
                    <td class="px-5 py-4">
                      <details class="relative">
                        <summary class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white shadow-[0_10px_20px_rgba(82,97,214,0.2)] transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden">
                          Options <.icon name="hero-chevron-down" class="size-4" />
                        </summary>
                        <div class="absolute right-0 z-20 mt-2 w-40 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                          <.link
                            patch={~p"/ticket_allocation/#{ticket_allocation}/view"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-eye" class="size-4" /> View
                          </.link>
                          <.link
                            patch={~p"/ticket_allocation/#{ticket_allocation}/edit"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-pencil-square" class="size-4" /> Edit
                          </.link>
                          <.link
                            patch={~p"/ticket_allocation/#{ticket_allocation}/print-setup"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#11152b] transition hover:bg-[#f7f8fd]"
                          >
                            <.icon name="hero-printer" class="size-4" /> Print
                          </.link>
                          <.link
                            :if={active_status?(ticket_allocation.status)}
                            phx-click="deactivate"
                            phx-value-id={ticket_allocation.id}
                            data-confirm="Deactivate this ticket allocation?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#d88400] transition hover:bg-[#fff7e8]"
                          >
                            <.icon name="hero-no-symbol" class="size-4" /> Deactivate
                          </.link>
                          <.link
                            :if={!active_status?(ticket_allocation.status)}
                            phx-click="active"
                            phx-value-id={ticket_allocation.id}
                            data-confirm="Activate this ticket allocation?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#159a50] transition hover:bg-[#eafaf0]"
                          >
                            <.icon name="hero-check-circle" class="size-4" /> Activate
                          </.link>
                          <.link
                            phx-click="delete"
                            phx-value-id={ticket_allocation.id}
                            data-confirm="Delete this ticket allocation?"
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
                id="ticket-allocation-per-page-form"
                phx-change="per_page"
                class="flex items-center gap-2"
              >
                <label for="ticket-allocation-per-page" class="text-sm font-bold text-[#727997]">
                  Rows
                </label>
                <select
                  id="ticket-allocation-per-page"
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
                  id="ticket-allocations-prev-page"
                  type="button"
                  phx-click="page"
                  phx-value-page={@page - 1}
                  disabled={@page <= 1}
                  class="inline-flex items-center gap-2 rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
                >
                  <.icon name="hero-chevron-left" class="size-4" /> Previous
                </button>
                <button
                  id="ticket-allocations-next-page"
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
     |> assign(:page_title, "Ticket Allocations")
     |> assign(:ticket_allocation, nil)
     |> assign(:form, nil)
     |> assign(:ticket_class_options, ticket_class_options())
     |> assign(:program_event_options, program_event_options())
     |> assign(:ticket_class_names, %{})
     |> assign(:audit_user_names, %{})
     |> assign(:receipt_preview, nil)
     |> assign(:print_filter, "all")
     |> assign(:print_setup_form, to_form(default_print_setup_params(), as: :ticket_print))
     |> assign(:search, "")
     |> assign(:sort_by, "inserted_at")
     |> assign(:sort_dir, "desc")
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> load_ticket_allocations()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :new, _params) do
    receipt_number = TicketAllocationService.next_receipt_number()
    ticket_allocation = %TicketAllocation{status: "D", receipt_number: receipt_number}

    socket
    |> assign(:page_title, "Create Ticket Allocation")
    |> assign(:ticket_allocation, ticket_allocation)
    |> assign(:receipt_preview, receipt_number)
    |> assign(:form, to_form(TicketAllocationService.change_ticket_allocation(ticket_allocation)))
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    ticket_allocation = TicketAllocationService.get_ticket_allocation!(id)

    socket
    |> assign(:page_title, "Edit Ticket Allocation")
    |> assign(:ticket_allocation, ticket_allocation)
    |> assign(:receipt_preview, ticket_allocation.receipt_number)
    |> merge_ticket_class_names([ticket_allocation])
    |> merge_audit_user_names([ticket_allocation])
    |> assign(:form, to_form(TicketAllocationService.change_ticket_allocation(ticket_allocation)))
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    ticket_allocation = TicketAllocationService.get_ticket_allocation!(id)

    socket
    |> assign(:page_title, "View Ticket Allocation")
    |> assign(:ticket_allocation, ticket_allocation)
    |> assign(:receipt_preview, ticket_allocation.receipt_number)
    |> merge_ticket_class_names([ticket_allocation])
    |> merge_audit_user_names([ticket_allocation])
    |> assign(:form, nil)
  end

  defp apply_action(socket, :print_setup, %{"id" => id}) do
    ticket_allocation = TicketAllocationService.get_ticket_allocation!(id)

    socket
    |> assign(:page_title, "Print Ticket Details")
    |> assign(:ticket_allocation, ticket_allocation)
    |> assign(:receipt_preview, ticket_allocation.receipt_number)
    |> merge_ticket_class_names([ticket_allocation])
    |> assign(:print_filter, "all")
    |> assign(
      :print_setup_form,
      to_form(default_print_setup_params(ticket_allocation), as: :ticket_print)
    )
    |> assign(:form, nil)
  end

  defp apply_action(socket, :print_setup, params) do
    print_filter =
      params
      |> Map.get("print_filter", "")
      |> to_string()
      |> String.trim()

    socket
    |> assign(:page_title, "Print Ticket Details")
    |> assign(:ticket_allocation, nil)
    |> assign(:receipt_preview, nil)
    |> assign_print_filter(print_filter)
    |> assign(
      :print_setup_form,
      to_form(default_print_setup_params(nil, print_filter), as: :ticket_print)
    )
    |> assign(:form, nil)
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Ticket Allocations")
    |> assign(:ticket_allocation, nil)
    |> assign(:receipt_preview, nil)
    |> assign(:form, nil)
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    {:ok, _} =
      TicketAllocationService.soft_delete_ticket_allocation(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Ticket allocation deleted successfully")
     |> load_ticket_allocations()}
  end

  @impl true
  def handle_event("active", %{"id" => id}, socket) do
    {:ok, _} =
      TicketAllocationService.activate_ticket_allocation(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Ticket allocation activated successfully")
     |> load_ticket_allocations()}
  end

  @impl true
  def handle_event("deactivate", %{"id" => id}, socket) do
    {:ok, _} =
      TicketAllocationService.deactivate_ticket_allocation(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Ticket allocation deactivated successfully")
     |> load_ticket_allocations()}
  end

  @impl true
  def handle_event("validate", %{"ticket_allocation" => params}, socket) do
    changeset =
      TicketAllocationService.change_ticket_allocation(socket.assigns.ticket_allocation, params)

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"ticket_allocation" => params}, socket) do
    save_ticket_allocation(socket, socket.assigns.live_action, params)
  end

  @impl true
  def handle_event("search", %{"filter" => %{"q" => search}}, socket) do
    {:noreply,
     socket
     |> assign(:search, search)
     |> assign(:page, 1)
     |> load_ticket_allocations()}
  end

  @impl true
  def handle_event("prepare_print", %{"ticket_print" => params}, socket) do
    params = normalize_print_setup_params(params)
    missing_fields = missing_print_setup_fields(params, socket)

    if missing_fields == [] do
      print_filter = normalize_print_filter(Map.get(params, "print_filter", ""))
      params = Map.put(params, "print_filter", print_filter)

      {:noreply,
       socket
       |> assign_print_filter(print_filter)
       |> push_navigate(to: print_destination_path(socket, params))}
    else
      {:noreply,
       socket
       |> put_flash(
         :error,
         "Choose #{format_missing_fields(missing_fields)} before printing."
       )
       |> assign(:print_setup_form, to_form(params, as: :ticket_print))}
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
     |> load_ticket_allocations()}
  end

  def handle_event("sort", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("page", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(:page, parse_page(page))
     |> load_ticket_allocations()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_ticket_allocations()}
  end

  def handle_event("per_page", %{"per_page" => per_page}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_ticket_allocations()}
  end

  defp save_ticket_allocation(socket, :edit, params) do
    params =
      params
      |> UserAuth.put_current_user_audit_attrs(socket, :update)
      |> Map.put("receipt_number", socket.assigns.ticket_allocation.receipt_number)

    case TicketAllocationService.update_ticket_allocation(
           socket.assigns.ticket_allocation,
           params
         ) do
      {:ok, _ticket_allocation} ->
        {:noreply,
         socket
         |> put_flash(:info, "Ticket allocation updated successfully")
         |> load_ticket_allocations()
         |> push_patch(to: ~p"/ticket_allocation")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_ticket_allocation(socket, :new, params) do
    current_user_id = UserAuth.current_user_id(socket)

    params =
      params
      |> UserAuth.put_current_user_audit_attrs(socket, :create)
      |> Map.put("updated_by", current_user_id)
      |> Map.put("receipt_number", socket.assigns.receipt_preview)

    case TicketAllocationService.create_ticket_allocation(params) do
      {:ok, _ticket_allocation} ->
        {:noreply,
         socket
         |> put_flash(:info, "Ticket allocation created successfully")
         |> load_ticket_allocations()
         |> push_patch(to: ~p"/ticket_allocation")}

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
  attr :ticket_class_options, :list, required: true
  attr :receipt_preview, :any, required: true

  defp ticket_allocation_form(assigns) do
    ~H"""
    <.form
      for={@form}
      id="ticket-allocation-form"
      phx-change="validate"
      phx-submit="save"
      class="space-y-6"
    >
      <div class="hidden">
        <.input field={@form[:receipt_number]} type="text" />
        <.input field={@form[:created_by]} type="number" />
        <.input field={@form[:updated_by]} type="number" />
        <.input field={@form[:status]} type="text" />
      </div>

      <div class="grid gap-5 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 sm:grid-cols-2 sm:p-5">
        <div class="sm:col-span-2 rounded-xl border border-[#dfe5f2] bg-white p-4">
          <p class="text-xs font-extrabold uppercase tracking-[0.16em] text-[#8b92ad]">
            Receipt number
          </p>
          <p class="mt-2 font-mono text-2xl font-extrabold text-[#11152b]">
            {blank(@receipt_preview)}
          </p>
        </div>

        <.input
          field={@form[:class_id]}
          type="select"
          label="Ticket class"
          prompt="Select ticket class"
          options={@ticket_class_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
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
          <.icon name="hero-check" class="size-5" /> Save Ticket Allocation
        </.button>
      </footer>
    </.form>
    """
  end

  attr :ticket_allocation, :any, required: true
  attr :ticket_class_names, :map, required: true
  attr :audit_user_names, :map, required: true

  defp ticket_allocation_view(assigns) do
    ~H"""
    <div class="grid gap-4 sm:grid-cols-2">
      <.detail label="Receipt Number" value={@ticket_allocation.receipt_number} />
      <.detail
        label="Ticket Class"
        value={ticket_class_name(@ticket_class_names, @ticket_allocation.class_id)}
      />
      <.detail label="First Name" value={@ticket_allocation.first_name} />
      <.detail label="Last Name" value={@ticket_allocation.last_name} />
      <.detail label="Status" value={status_label(@ticket_allocation.status)} />
      <.detail label="Maker" value={audit_name(@audit_user_names, @ticket_allocation.created_by)} />
      <.detail label="Checker" value={audit_name(@audit_user_names, @ticket_allocation.updated_by)} />
      <.detail label="Date Created" value={format_datetime(@ticket_allocation.inserted_at)} />
      <.detail label="Last Modified" value={format_datetime(@ticket_allocation.updated_at)} />
      <div class="sm:col-span-2">
        <.link
          patch={~p"/ticket_allocation/#{@ticket_allocation}/print-setup"}
          class="inline-flex w-full items-center justify-center gap-2 rounded-lg bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_12px_26px_rgba(82,97,214,0.22)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2]"
        >
          <.icon name="hero-printer" class="size-5" /> Print Ticket
        </.link>
      </div>
    </div>
    """
  end

  attr :form, :any, required: true
  attr :ticket_class_options, :list, required: true
  attr :program_event_options, :list, required: true
  attr :return_to, :string, required: true
  attr :ticket_allocation, :any, default: nil
  attr :print_filter_options, :list, required: true
  attr :print_filter_label, :string, required: true

  defp ticket_print_setup_form(assigns) do
    ~H"""
    <.form
      for={@form}
      id="ticket-print-setup-form"
      phx-submit="prepare_print"
      class="space-y-6"
    >
      <div class="rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4">
        <p class="text-xs font-extrabold uppercase tracking-[0.16em] text-[#8b92ad]">
          Printing
        </p>
        <p class="mt-2 text-sm font-extrabold text-[#11152b]">
          <%= if @ticket_allocation do %>
            {full_name(@ticket_allocation)} · {blank(@ticket_allocation.receipt_number)}
          <% else %>
            {@print_filter_label}
          <% end %>
        </p>
      </div>

      <div class="grid gap-5 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 sm:grid-cols-2 sm:p-5">
        <.input
          :if={is_nil(@ticket_allocation)}
          field={@form[:print_filter]}
          type="select"
          label="Print tickets for"
          options={@print_filter_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:program_event_id]}
          type="select"
          label="Program Event"
          prompt="Choose option"
          options={@program_event_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:event_title]}
          type="text"
          label="Event ticket"
          placeholder="e.g. Thanksgiving Concert"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:ticket_class_id]}
          type="select"
          label="Class"
          prompt="Select class"
          options={@ticket_class_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:event_date]}
          type="date"
          label="Date"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:event_time]}
          type="time"
          label="Time"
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
          phx-disable-with="Preparing..."
          variant="primary"
          class="inline-flex items-center justify-center gap-2 rounded-lg bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_12px_26px_rgba(82,97,214,0.22)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2]"
        >
          <.icon name="hero-printer" class="size-5" /> Continue to Print
        </.button>
      </footer>
    </.form>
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

  defp load_ticket_allocations(socket) do
    ticket_allocations =
      TicketAllocationService.list_ticketallocation()
      |> Enum.reject(&deleted_status?(&1.status))

    ticket_class_names = ticket_class_name_map(ticket_allocations)

    ticket_allocations =
      ticket_allocations
      |> filter_ticket_allocations(socket.assigns.search, ticket_class_names)
      |> sort_ticket_allocations(
        socket.assigns.sort_by,
        socket.assigns.sort_dir,
        ticket_class_names
      )

    total_count = length(ticket_allocations)
    total_pages = total_pages(total_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    page_ticket_allocations =
      ticket_allocations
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
    |> assign(:ticket_class_names, ticket_class_names)
    |> assign(:audit_user_names, audit_user_names(page_ticket_allocations))
    |> stream(:ticket_allocations, page_ticket_allocations, reset: true)
  end

  defp assign_print_filter(socket, filter) do
    filter = normalize_print_filter(filter)

    assign(socket, :print_filter, filter)
  end

  defp print_destination_path(
         %{assigns: %{ticket_allocation: %TicketAllocation{} = ticket}},
         params
       ) do
    ~p"/ticket/print/#{ticket}?#{params}"
  end

  defp print_destination_path(socket, params) do
    filter = Map.get(params, "print_filter", socket.assigns.print_filter)
    query_params = Map.put(params, "print_filter", filter)

    ~p"/ticket/print-multiple?#{query_params}"
  end

  defp default_print_setup_params(ticket_allocation \\ nil, print_filter \\ "all") do
    %{
      "event_title" => "Event Ticket",
      "event_date" => Date.to_iso8601(Date.utc_today()),
      "event_time" => "",
      "ticket_class_id" => default_ticket_class_id(ticket_allocation),
      "program_event_id" => "",
      "print_filter" => normalize_print_filter(print_filter)
    }
  end

  defp default_ticket_class_id(%TicketAllocation{class_id: class_id}) when not is_nil(class_id),
    do: to_string(class_id)

  defp default_ticket_class_id(_ticket_allocation), do: ""

  defp normalize_print_setup_params(params) do
    %{
      "event_title" => params |> Map.get("event_title", "") |> to_string() |> String.trim(),
      "event_date" => params |> Map.get("event_date", "") |> to_string() |> String.trim(),
      "event_time" => params |> Map.get("event_time", "") |> to_string() |> String.trim(),
      "ticket_class_id" =>
        params |> Map.get("ticket_class_id", "") |> to_string() |> String.trim(),
      "program_event_id" =>
        params |> Map.get("program_event_id", "") |> to_string() |> String.trim(),
      "print_filter" => params |> Map.get("print_filter", "") |> to_string() |> String.trim()
    }
  end

  defp missing_print_setup_fields(params, socket) do
    socket
    |> required_print_setup_fields()
    |> Enum.filter(fn {field, _label} -> Map.get(params, field) == "" end)
    |> Enum.map(fn {_field, label} -> label end)
  end

  defp required_print_setup_fields(%{assigns: %{ticket_allocation: nil}}) do
    [
      {"event_title", "event ticket"},
      {"event_date", "date"},
      {"event_time", "time"},
      {"ticket_class_id", "class"}
    ]
  end

  defp required_print_setup_fields(_socket) do
    [
      {"event_title", "event ticket"},
      {"event_date", "date"},
      {"event_time", "time"},
      {"ticket_class_id", "class"}
    ]
  end

  defp format_missing_fields([field]), do: field

  defp format_missing_fields(fields) do
    {last_field, leading_fields} = List.pop_at(fields, -1)

    "#{Enum.join(leading_fields, ", ")} and #{last_field}"
  end

  defp normalize_print_filter(filter) do
    allowed_filters =
      TicketAllocationService.print_filter_options()
      |> Enum.map(fn {_label, value} -> value end)
      |> MapSet.new()

    filter = to_string(filter)

    if MapSet.member?(allowed_filters, filter), do: filter, else: "all"
  end

  defp merge_ticket_class_names(socket, records) do
    assign(
      socket,
      :ticket_class_names,
      Map.merge(socket.assigns[:ticket_class_names] || %{}, ticket_class_name_map(records))
    )
  end

  defp ticket_class_name_map(records) do
    ids =
      records
      |> Enum.map(& &1.class_id)
      |> Enum.reject(&is_nil/1)
      |> MapSet.new()

    TicketClassService.list_ticketclasses()
    |> Enum.filter(&MapSet.member?(ids, &1.id))
    |> Enum.map(&{&1.id, &1.class_name})
    |> Map.new()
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

  defp ticket_class_name(_names, nil), do: "-"
  defp ticket_class_name(names, id), do: Map.get(names, id, "Ticket Class #{id}")

  defp ticket_class_options do
    TicketClassService.list_ticketclasses()
    |> Enum.reject(&deleted_status?(&1.status))
    |> Enum.sort_by(&normalize(&1.class_name))
    |> Enum.map(&{&1.class_name, &1.id})
  end

  defp program_event_options do
    ProgramEventService.list_active_program_events()
    |> Enum.map(&{"#{&1.program_code} - #{&1.program_name}", &1.id})
  end

  defp filter_ticket_allocations(ticket_allocations, search, ticket_class_names) do
    search = search |> to_string() |> String.trim() |> String.downcase()

    if search == "" do
      ticket_allocations
    else
      Enum.filter(ticket_allocations, fn ticket_allocation ->
        [
          ticket_allocation.receipt_number,
          ticket_class_name(ticket_class_names, ticket_allocation.class_id),
          ticket_allocation.first_name,
          ticket_allocation.last_name,
          ticket_allocation.created_by,
          ticket_allocation.updated_by,
          ticket_allocation.status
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

  defp sort_ticket_allocations(ticket_allocations, sort_by, sort_dir, ticket_class_names) do
    sorted = Enum.sort_by(ticket_allocations, &sort_value(&1, sort_by, ticket_class_names))

    if sort_dir == "desc", do: Enum.reverse(sorted), else: sorted
  end

  defp sort_value(ticket_allocation, "receipt_number", _names),
    do: normalize(ticket_allocation.receipt_number)

  defp sort_value(ticket_allocation, "class_name", names),
    do: normalize(ticket_class_name(names, ticket_allocation.class_id))

  defp sort_value(ticket_allocation, "first_name", _names),
    do: normalize(ticket_allocation.first_name)

  defp sort_value(ticket_allocation, "last_name", _names),
    do: normalize(ticket_allocation.last_name)

  defp sort_value(ticket_allocation, "created_by", _names), do: ticket_allocation.created_by || 0
  defp sort_value(ticket_allocation, "updated_by", _names), do: ticket_allocation.updated_by || 0
  defp sort_value(ticket_allocation, "status", _names), do: normalize(ticket_allocation.status)

  defp sort_value(ticket_allocation, "inserted_at", _names),
    do: ticket_allocation.inserted_at || ~U[1970-01-01 00:00:00Z]

  defp sort_value(ticket_allocation, "updated_at", _names),
    do: ticket_allocation.updated_at || ~U[1970-01-01 00:00:00Z]

  defp sort_value(ticket_allocation, _sort_by, _names), do: ticket_allocation.id || 0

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
      "" -> "TA"
      value -> value
    end
  end

  defp full_name(ticket_allocation) do
    [ticket_allocation.first_name, ticket_allocation.last_name]
    |> Enum.reject(&blank_value?/1)
    |> Enum.join(" ")
    |> blank()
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

  defp modal_subtitle(:new), do: "Create a ticket allocation with an automatic receipt number."

  defp modal_subtitle(:edit),
    do: "Update ticket details while keeping the receipt number unchanged."

  defp modal_subtitle(:view), do: "Review the ticket allocation and audit fields."
  defp modal_subtitle(_action), do: nil

  defp modal_icon(:new), do: "hero-plus"
  defp modal_icon(:edit), do: "hero-pencil-square"
  defp modal_icon(:view), do: "hero-eye"
  defp modal_icon(_action), do: "hero-window"

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value

  defp blank_value?(nil), do: true
  defp blank_value?(""), do: true
  defp blank_value?(_value), do: false
end
