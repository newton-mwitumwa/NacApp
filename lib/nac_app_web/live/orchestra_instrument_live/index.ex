defmodule NacAppWeb.OrchestraInstrumentLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.CongregationService
  alias NacApp.OrchestraInstrumentService
  alias NacApp.OrchestraInstrumentService.OrchestraInstrument
  alias NacApp.OrchestraMemberService
  alias NacApp.User
  alias NacAppWeb.UserAuth

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 100, 200, 500, 1000]

  @sortable_fields ~w(
    id asset_tag instrument_name model serial_number condition status congregation
    department given_to ownership updated_by created_by inserted_at updated_at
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
        return_to={~p"/orchestra_instruments"}
        wide={@live_action != :view}
      >
        <%= if @live_action == :view do %>
          <.instrument_view
            instrument={@orchestra_instrument}
            audit_user_names={@audit_user_names}
            congregation_names={@congregation_names}
            instrument_given_to={@instrument_given_to}
          />
        <% else %>
          <.instrument_form
            form={@form}
            return_to={~p"/orchestra_instruments"}
            congregation_options={@congregation_options}
            condition_options={@condition_options}
            ownership_options={@ownership_options}
            status_options={@status_options}
          />
        <% end %>
      </.record_modal>

      <main
        id="orchestra-instruments-index-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="w-full">
          <div class="page-header flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h2 class="main-content-title text-3xl font-extrabold tracking-normal text-[#11152b]">
                Instruments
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
              patch={~p"/orchestra_instruments/new"}
              class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/20"
            >
              <.icon name="hero-plus" class="size-5" /> New Instrument
            </.link>
          </div>

          <div class="mt-7 overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
            <div class="flex flex-col gap-4 border-b border-[#eef0f7] px-5 py-5 xl:flex-row xl:items-center xl:justify-between">
              <div>
                <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                  Orchestra register
                </p>
                <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">
                  Instrument register
                </h3>
              </div>

              <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
                <.form
                  for={@filter_form}
                  id="orchestra-instruments-filter-form"
                  phx-change="filter"
                  class="grid gap-3 sm:grid-cols-2 xl:grid-cols-6"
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
                      placeholder="Search instruments..."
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
                    field={@filter_form[:availability]}
                    type="select"
                    options={filter_availability_options()}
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
              <table
                id="orchestra-instruments-table"
                class="w-full min-w-[96rem] text-left text-sm"
              >
                <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                  <tr>
                    <th :for={{field, label} <- table_columns()} class="px-5 py-4">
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
                <tbody
                  id="orchestra-instruments"
                  phx-update="stream"
                  class="divide-y divide-[#eef0f7]"
                >
                  <tr id="orchestra-instruments-empty" class="hidden only:table-row">
                    <td colspan="14" class="px-5 py-12 text-center text-sm font-bold text-[#8b92ad]">
                      No instruments found.
                    </td>
                  </tr>
                  <tr
                    :for={{id, instrument} <- @streams.orchestra_instruments}
                    id={id}
                    class="transition hover:bg-[#fafbff]"
                  >
                    <td class="px-5 py-4 font-extrabold text-[#151936]">{instrument.id}</td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {blank(instrument.asset_tag)}
                    </td>
                    <td class="px-5 py-4">
                      <p class="font-extrabold text-[#151936]">{instrument.instrument_name}</p>
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">{blank(instrument.model)}</td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {blank(instrument.serial_number)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {blank(instrument.condition)}
                    </td>
                    <td class="px-5 py-4">
                      <span class={[
                        "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                        active_status?(instrument.status) && "bg-[#eafaf0] text-[#159a50]",
                        !active_status?(instrument.status) && "bg-[#eef4ff] text-[#4171d6]"
                      ]}>
                        {status_label(instrument.status)}
                      </span>
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {congregation_name(@congregation_names, instrument.congregation_id)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {blank(instrument.department)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {instrument_given_to(@instrument_given_to, instrument)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {ownership_label(instrument.ownership)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {audit_name(@audit_user_names, instrument.updated_by)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {audit_name(@audit_user_names, instrument.created_by)}
                    </td>
                    <td class="px-5 py-4">
                      <details class="relative">
                        <summary class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white shadow-[0_10px_20px_rgba(82,97,214,0.2)] transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden">
                          Options <.icon name="hero-chevron-down" class="size-4" />
                        </summary>
                        <div class="absolute right-0 z-20 mt-2 w-44 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                          <.link
                            patch={~p"/orchestra_instruments/#{instrument}/view"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-eye" class="size-4" /> View
                          </.link>
                          <.link
                            patch={~p"/orchestra_instruments/#{instrument}/edit"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-pencil-square" class="size-4" /> Edit
                          </.link>
                          <.link
                            phx-click="return"
                            phx-value-id={instrument.id}
                            data-confirm="Return this instrument?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-arrow-uturn-left" class="size-4" /> Return
                          </.link>
                          <.link
                            :if={active_status?(instrument.status)}
                            phx-click="deactivate"
                            phx-value-id={instrument.id}
                            data-confirm="Deactivate this instrument?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#d88400] transition hover:bg-[#fff7e8]"
                          >
                            <.icon name="hero-no-symbol" class="size-4" /> Deactivate
                          </.link>
                          <.link
                            :if={!active_status?(instrument.status)}
                            phx-click="active"
                            phx-value-id={instrument.id}
                            data-confirm="Activate this instrument?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#159a50] transition hover:bg-[#eafaf0]"
                          >
                            <.icon name="hero-check-circle" class="size-4" /> Activate
                          </.link>
                          <.link
                            phx-click="delete"
                            phx-value-id={instrument.id}
                            data-confirm="Delete this instrument?"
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
                id="orchestra-instruments-per-page-form"
                phx-change="per_page"
                class="flex items-center gap-2"
              >
                <label for="orchestra-instruments-per-page" class="text-sm font-bold text-[#727997]">
                  Rows
                </label>
                <select
                  id="orchestra-instruments-per-page"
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
                  id="orchestra-instruments-prev-page"
                  type="button"
                  phx-click="page"
                  phx-value-page={@page - 1}
                  disabled={@page <= 1}
                  class="inline-flex items-center gap-2 rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
                >
                  <.icon name="hero-chevron-left" class="size-4" /> Previous
                </button>
                <button
                  id="orchestra-instruments-next-page"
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
     |> assign(:page_title, "Instruments")
     |> assign(:orchestra_instrument, nil)
     |> assign(:form, nil)
     |> assign(:audit_user_names, %{})
     |> assign(:congregation_names, %{})
     |> assign(:congregation_options, congregation_options())
     |> assign(:condition_options, condition_options())
     |> assign(:ownership_options, ownership_options())
     |> assign(:status_options, status_options())
     |> assign(:search, "")
     |> assign(:status_filter, "")
     |> assign(:ownership_filter, "")
     |> assign(:availability_filter, "")
     |> assign(:congregation_filter, "")
     |> assign(:sort_by, "id")
     |> assign(:sort_dir, "asc")
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> load_orchestra_instruments()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :new, _params) do
    orchestra_instrument = %OrchestraInstrument{ownership: "church", status: "D"}

    socket
    |> assign(:page_title, "Add Instrument")
    |> assign(:orchestra_instrument, orchestra_instrument)
    |> assign(
      :form,
      to_form(OrchestraInstrumentService.change_orchestra_instrument(orchestra_instrument))
    )
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    orchestra_instrument = OrchestraInstrumentService.get_orchestra_instrument!(id)

    socket
    |> assign(:page_title, "Edit Instrument")
    |> assign(:orchestra_instrument, orchestra_instrument)
    |> merge_lookup_names([orchestra_instrument])
    |> assign(
      :form,
      to_form(OrchestraInstrumentService.change_orchestra_instrument(orchestra_instrument))
    )
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    orchestra_instrument = OrchestraInstrumentService.get_orchestra_instrument!(id)

    socket
    |> assign(:page_title, "View Instrument")
    |> assign(:orchestra_instrument, orchestra_instrument)
    |> merge_lookup_names([orchestra_instrument])
    |> assign(:instrument_given_to, instrument_given_to_map())
    |> assign(:form, nil)
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Instruments")
    |> assign(:orchestra_instrument, nil)
    |> assign(:form, nil)
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    {:ok, _instrument} =
      OrchestraInstrumentService.soft_delete_orchestra_instrument(
        id,
        UserAuth.current_user_id(socket)
      )

    {:noreply,
     socket
     |> put_flash(:info, "Instrument deleted successfully")
     |> load_orchestra_instruments()}
  end

  @impl true
  def handle_event("active", %{"id" => id}, socket) do
    {:ok, _instrument} =
      OrchestraInstrumentService.activate_orchestra_instrument(
        id,
        UserAuth.current_user_id(socket)
      )

    {:noreply,
     socket
     |> put_flash(:info, "Instrument activated successfully")
     |> load_orchestra_instruments()}
  end

  @impl true
  def handle_event("deactivate", %{"id" => id}, socket) do
    {:ok, _instrument} =
      OrchestraInstrumentService.deactivate_orchestra_instrument(
        id,
        UserAuth.current_user_id(socket)
      )

    {:noreply,
     socket
     |> put_flash(:info, "Instrument deactivated successfully")
     |> load_orchestra_instruments()}
  end

  @impl true
  def handle_event("return", %{"id" => id}, socket) do
    user_id = UserAuth.current_user_id(socket)

    {:ok, instrument} =
      OrchestraInstrumentService.return_orchestra_instrument(
        id,
        user_id
      )

    :ok = OrchestraMemberService.mark_instrument_returned(instrument, user_id)

    {:noreply,
     socket
     |> put_flash(:info, "Instrument returned successfully")
     |> load_orchestra_instruments()}
  end

  @impl true
  def handle_event("search", %{"filter" => %{"q" => search}}, socket) do
    {:noreply,
     socket
     |> assign(:search, search)
     |> assign(:page, 1)
     |> load_orchestra_instruments()}
  end

  @impl true
  def handle_event("filter", %{"filter" => filters}, socket) do
    {:noreply,
     socket
     |> assign(:search, Map.get(filters, "q", ""))
     |> assign(:status_filter, Map.get(filters, "status", ""))
     |> assign(:ownership_filter, Map.get(filters, "ownership", ""))
     |> assign(:availability_filter, Map.get(filters, "availability", ""))
     |> assign(:congregation_filter, Map.get(filters, "congregation_id", ""))
     |> assign(:page, 1)
     |> load_orchestra_instruments()}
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
     |> load_orchestra_instruments()}
  end

  def handle_event("sort", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("page", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(:page, parse_page(page))
     |> load_orchestra_instruments()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_orchestra_instruments()}
  end

  @impl true
  def handle_event("validate", %{"orchestra_instrument" => params}, socket) do
    changeset =
      OrchestraInstrumentService.change_orchestra_instrument(
        socket.assigns.orchestra_instrument,
        params
      )

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"orchestra_instrument" => params}, socket) do
    save_orchestra_instrument(socket, socket.assigns.live_action, params)
  end

  defp save_orchestra_instrument(socket, :new, params) do
    current_user_id = UserAuth.current_user_id(socket)

    params =
      params
      |> UserAuth.put_current_user_audit_attrs(socket, :create)
      |> Map.put("updated_by", current_user_id)

    case OrchestraInstrumentService.create_orchestra_instrument(params) do
      {:ok, _instrument} ->
        {:noreply,
         socket
         |> put_flash(:info, "Instrument added successfully")
         |> load_orchestra_instruments()
         |> push_patch(to: ~p"/orchestra_instruments")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_orchestra_instrument(socket, :edit, params) do
    params = Map.put(params, "updated_by", UserAuth.current_user_id(socket))

    case OrchestraInstrumentService.update_orchestra_instrument(
           socket.assigns.orchestra_instrument,
           params
         ) do
      {:ok, _instrument} ->
        {:noreply,
         socket
         |> put_flash(:info, "Instrument updated successfully")
         |> load_orchestra_instruments()
         |> push_patch(to: ~p"/orchestra_instruments")}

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
  attr :condition_options, :list, required: true
  attr :ownership_options, :list, required: true
  attr :status_options, :list, required: true

  defp instrument_form(assigns) do
    ~H"""
    <.form
      for={@form}
      id="orchestra-instrument-form"
      phx-change="validate"
      phx-submit="save"
      class="space-y-6"
    >
      <div class="hidden">
        <.input field={@form[:created_by]} type="number" />
        <.input field={@form[:updated_by]} type="number" />
      </div>

      <div class="grid gap-4 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 sm:grid-cols-2 sm:p-5">
        <.input
          field={@form[:asset_tag]}
          type="text"
          label="Asset tag"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:instrument_name]}
          type="text"
          label="Instrument name"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:model]}
          type="text"
          label="Model"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:serial_number]}
          type="text"
          label="Serial number"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:condition]}
          type="select"
          label="Condition"
          options={@condition_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:status]}
          type="select"
          label="Status"
          options={@status_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:congregation_id]}
          type="select"
          label="Congrgation"
          options={@congregation_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:department]}
          type="text"
          label="Department"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:ownership]}
          type="select"
          label="Ownership"
          options={@ownership_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <div class="rounded-lg border border-[#dce3ef] bg-[#f8fbff] px-3.5 py-3">
          <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#8b92ad]">
            Given to
          </p>
          <p class="mt-2 text-sm font-extrabold text-[#11152b]">Available</p>
          <p class="mt-1 text-xs font-semibold text-[#66708f]">
            This is assigned automatically from Orchestra Members.
          </p>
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
          class="inline-flex items-center justify-center gap-2 rounded-lg bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_12px_26px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2]"
        >
          <.icon name="hero-check" class="size-5" /> Save Instrument
        </.button>
      </footer>
    </.form>
    """
  end

  attr :instrument, :any, required: true
  attr :audit_user_names, :map, required: true
  attr :congregation_names, :map, required: true
  attr :instrument_given_to, :map, required: true

  defp instrument_view(assigns) do
    ~H"""
    <div class="grid gap-4 sm:grid-cols-2">
      <.detail label="Instrument ID" value={@instrument.id} />
      <.detail label="Asset Tag" value={@instrument.asset_tag} />
      <.detail label="Instrument Name" value={@instrument.instrument_name} />
      <.detail label="Model" value={@instrument.model} />
      <.detail label="Serial Number" value={@instrument.serial_number} />
      <.detail label="Condition" value={@instrument.condition} />
      <.detail label="Status" value={status_label(@instrument.status)} />
      <.detail
        label="Congrgation"
        value={congregation_name(@congregation_names, @instrument.congregation_id)}
      />
      <.detail label="Department" value={@instrument.department} />
      <.detail label="Given To" value={instrument_given_to(@instrument_given_to, @instrument)} />
      <.detail label="Ownership" value={ownership_label(@instrument.ownership)} />
      <.detail label="UpdatedBy" value={audit_name(@audit_user_names, @instrument.updated_by)} />
      <.detail label="CreatedBy" value={audit_name(@audit_user_names, @instrument.created_by)} />
      <.detail label="Date Created" value={format_datetime(@instrument.inserted_at)} />
      <.detail label="Last Modified" value={format_datetime(@instrument.updated_at)} />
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

  defp load_orchestra_instruments(socket) do
    instruments =
      OrchestraInstrumentService.list_orchestra_instruments()
      |> Enum.reject(&deleted_status?(&1.status))

    audit_user_names = audit_user_names(instruments)
    congregation_names = congregation_names(instruments)
    instrument_given_to = instrument_given_to_map()

    instruments =
      instruments
      |> filter_orchestra_instruments(
        socket.assigns.search,
        socket.assigns,
        audit_user_names,
        congregation_names,
        instrument_given_to
      )
      |> sort_orchestra_instruments(
        socket.assigns.sort_by,
        socket.assigns.sort_dir,
        audit_user_names,
        congregation_names,
        instrument_given_to
      )

    total_count = length(instruments)
    total_pages = total_pages(total_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    page_instruments =
      instruments
      |> Enum.drop((page - 1) * socket.assigns.per_page)
      |> Enum.take(socket.assigns.per_page)

    socket
    |> assign(
      :filter_form,
      to_form(
        %{
          "q" => socket.assigns.search,
          "status" => socket.assigns.status_filter,
          "ownership" => socket.assigns.ownership_filter,
          "availability" => socket.assigns.availability_filter,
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
    |> assign(:audit_user_names, audit_user_names(page_instruments))
    |> assign(:congregation_names, congregation_names(page_instruments))
    |> assign(:instrument_given_to, instrument_given_to)
    |> stream(:orchestra_instruments, page_instruments, reset: true)
  end

  defp table_columns do
    [
      {"id", "Instrument ID"},
      {"asset_tag", "Asset Tag"},
      {"instrument_name", "Instrument Name"},
      {"model", "Model"},
      {"serial_number", "Serial Number"},
      {"condition", "Condition"},
      {"status", "Status"},
      {"congregation", "Congrgation"},
      {"department", "Department"},
      {"given_to", "Given To"},
      {"ownership", "Ownership"},
      {"updated_by", "UpdatedBy"},
      {"created_by", "CreatedBy"}
    ]
  end

  defp congregation_options do
    CongregationService.list_active_congregations()
    |> Enum.map(&{&1.congrgation_name, &1.id})
  end

  defp condition_options do
    [
      {"Excellent", "Excellent"},
      {"Good", "Good"},
      {"Fair", "Fair"},
      {"Needs repair", "Needs repair"},
      {"Retired", "Retired"}
    ]
  end

  defp status_options do
    [{"Active", "A"}, {"Inactive", "D"}]
  end

  defp ownership_options do
    [{"Church", "church"}, {"Church Member", "church_member"}]
  end

  defp filter_status_options do
    [{"All Statuses", ""}, {"Active", "A"}, {"Inactive", "D"}]
  end

  defp filter_ownership_options do
    [{"All Ownership", ""}, {"Church", "church"}, {"Church Member", "church_member"}]
  end

  defp filter_availability_options do
    [{"All Availability", ""}, {"Available", "available"}, {"Assigned", "assigned"}]
  end

  defp filter_congregation_options do
    [{"All Congregations", ""} | congregation_options()]
  end

  defp audit_user_names(records) do
    records
    |> Enum.flat_map(&[&1.created_by, &1.updated_by])
    |> User.user_name_map()
  end

  defp congregation_names(records) do
    records
    |> Enum.map(& &1.congregation_id)
    |> CongregationService.congregation_name_map()
  end

  defp merge_lookup_names(socket, records) do
    socket
    |> assign(
      :audit_user_names,
      Map.merge(socket.assigns.audit_user_names, audit_user_names(records))
    )
    |> assign(
      :congregation_names,
      Map.merge(socket.assigns.congregation_names, congregation_names(records))
    )
  end

  defp instrument_given_to_map do
    OrchestraMemberService.list_orchestra_members()
    |> Enum.reject(&deleted_status?(&1.status))
    |> Enum.reject(&blank_value?(&1.instrument_name))
    |> Enum.group_by(&normalize(&1.instrument_name), & &1.man_number)
    |> Map.new(fn {instrument_name, man_numbers} ->
      man_numbers =
        man_numbers
        |> Enum.reject(&blank_value?/1)
        |> Enum.uniq()
        |> Enum.join(", ")

      {instrument_name, man_numbers}
    end)
  end

  defp instrument_given_to(instrument_given_to, instrument) do
    persisted_given_to = instrument.given_to |> to_string() |> String.trim()

    if persisted_given_to != "" do
      persisted_given_to
    else
      case Map.get(instrument_given_to, normalize(instrument.instrument_name)) do
        nil -> "Available"
        "" -> "Available"
        man_numbers -> man_numbers
      end
    end
  end

  defp filter_orchestra_instruments(
         instruments,
         search,
         filters,
         audit_user_names,
         congregation_names,
         instrument_given_to
       ) do
    search = search |> to_string() |> String.trim() |> String.downcase()

    Enum.filter(instruments, fn instrument ->
      given_to = instrument_given_to(instrument_given_to, instrument)

      matches_instrument_filters?(instrument, given_to, filters) and
        (search == "" or
           instrument_matches_search?(
             instrument,
             given_to,
             search,
             audit_user_names,
             congregation_names
           ))
    end)
  end

  defp matches_instrument_filters?(instrument, given_to, filters) do
    status_filter = filters.status_filter |> to_string()
    ownership_filter = filters.ownership_filter |> to_string()
    availability_filter = filters.availability_filter |> to_string()
    congregation_filter = filters.congregation_filter |> to_string()

    status_match? = status_filter == "" or instrument.status == status_filter
    ownership_match? = ownership_filter == "" or instrument.ownership == ownership_filter

    congregation_match? =
      congregation_filter == "" or to_string(instrument.congregation_id) == congregation_filter

    availability_match? =
      case availability_filter do
        "" -> true
        "available" -> normalize(given_to) in ["", "available", "returned"]
        "assigned" -> normalize(given_to) not in ["", "available", "returned"]
        _invalid -> true
      end

    status_match? and ownership_match? and congregation_match? and availability_match?
  end

  defp instrument_matches_search?(
         instrument,
         given_to,
         search,
         audit_user_names,
         congregation_names
       ) do
    [
      instrument.id,
      instrument.asset_tag,
      instrument.instrument_name,
      instrument.model,
      instrument.serial_number,
      instrument.condition,
      instrument.status,
      congregation_name(congregation_names, instrument.congregation_id),
      instrument.department,
      given_to,
      ownership_label(instrument.ownership),
      audit_name(audit_user_names, instrument.updated_by),
      audit_name(audit_user_names, instrument.created_by)
    ]
    |> Enum.any?(fn value ->
      value
      |> to_string()
      |> String.downcase()
      |> String.contains?(search)
    end)
  end

  defp sort_orchestra_instruments(
         instruments,
         sort_by,
         sort_dir,
         audit_user_names,
         congregation_names,
         instrument_given_to
       ) do
    sorted =
      Enum.sort_by(
        instruments,
        &sort_value(&1, sort_by, audit_user_names, congregation_names, instrument_given_to)
      )

    if sort_dir == "desc", do: Enum.reverse(sorted), else: sorted
  end

  defp sort_value(instrument, "id", _audit_user_names, _congregation_names, _instrument_given_to),
    do: instrument.id || 0

  defp sort_value(
         instrument,
         "asset_tag",
         _audit_user_names,
         _congregation_names,
         _instrument_given_to
       ),
       do: normalize(instrument.asset_tag)

  defp sort_value(
         instrument,
         "instrument_name",
         _audit_user_names,
         _congregation_names,
         _instrument_given_to
       ),
       do: normalize(instrument.instrument_name)

  defp sort_value(
         instrument,
         "model",
         _audit_user_names,
         _congregation_names,
         _instrument_given_to
       ),
       do: normalize(instrument.model)

  defp sort_value(
         instrument,
         "serial_number",
         _audit_user_names,
         _congregation_names,
         _instrument_given_to
       ),
       do: normalize(instrument.serial_number)

  defp sort_value(
         instrument,
         "condition",
         _audit_user_names,
         _congregation_names,
         _instrument_given_to
       ),
       do: normalize(instrument.condition)

  defp sort_value(
         instrument,
         "status",
         _audit_user_names,
         _congregation_names,
         _instrument_given_to
       ),
       do: normalize(instrument.status)

  defp sort_value(
         instrument,
         "department",
         _audit_user_names,
         _congregation_names,
         _instrument_given_to
       ),
       do: normalize(instrument.department)

  defp sort_value(
         instrument,
         "given_to",
         _audit_user_names,
         _congregation_names,
         instrument_given_to
       ),
       do: normalize(instrument_given_to(instrument_given_to, instrument))

  defp sort_value(
         instrument,
         "ownership",
         _audit_user_names,
         _congregation_names,
         _instrument_given_to
       ),
       do: normalize(ownership_label(instrument.ownership))

  defp sort_value(
         instrument,
         "congregation",
         _audit_user_names,
         congregation_names,
         _instrument_given_to
       ),
       do: normalize(congregation_name(congregation_names, instrument.congregation_id))

  defp sort_value(
         instrument,
         "updated_by",
         audit_user_names,
         _congregation_names,
         _instrument_given_to
       ),
       do: normalize(audit_name(audit_user_names, instrument.updated_by))

  defp sort_value(
         instrument,
         "created_by",
         audit_user_names,
         _congregation_names,
         _instrument_given_to
       ),
       do: normalize(audit_name(audit_user_names, instrument.created_by))

  defp sort_value(
         instrument,
         _sort_by,
         _audit_user_names,
         _congregation_names,
         _instrument_given_to
       ),
       do: instrument.id || 0

  defp audit_name(_names, nil), do: "-"
  defp audit_name(names, id), do: Map.get(names, id, "User #{id}")

  defp congregation_name(_names, nil), do: "-"
  defp congregation_name(names, id), do: Map.get(names, id, "Congrgation #{id}")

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
  defp ownership_label("church_member"), do: "Church Member"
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

  defp modal_subtitle(:new), do: "Add an instrument to the orchestra register."
  defp modal_subtitle(:edit), do: "Update the instrument details."
  defp modal_subtitle(:view), do: "Review the instrument and assignment details."
  defp modal_subtitle(_action), do: nil

  defp modal_icon(:new), do: "hero-plus"
  defp modal_icon(:edit), do: "hero-pencil-square"
  defp modal_icon(:view), do: "hero-eye"
  defp modal_icon(_action), do: "hero-window"
end
