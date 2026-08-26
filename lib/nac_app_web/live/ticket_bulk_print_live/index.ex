defmodule NacAppWeb.TicketBulkPrintLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.TicketAllocationService
  alias NacApp.TicketClassService
  alias NacAppWeb.TicketBarcode

  @impl true
  def mount(params, _session, socket) do
    print_filter = Map.get(params, "print_filter", "all")
    program_event_id = Map.get(params, "program_event_id")

    ticket_allocations =
      TicketAllocationService.list_printable_ticket_allocations(print_filter, program_event_id)

    ticket_class_names = ticket_class_names()
    print_details = print_details(params, ticket_class_names)

    {:ok,
     assign(socket,
       ticket_allocations: ticket_allocations,
       ticket_class_names: ticket_class_names,
       print_details: print_details,
       selected_ticket_design: selected_ticket_design(params),
       print_filter: print_filter,
       print_filter_label: TicketAllocationService.print_filter_label(print_filter),
       page_title: "Print Multiple Tickets"
     )}
  end

  @impl true
  def handle_event("cancel_ticket", %{"id" => id}, socket) do
    ticket_allocations =
      Enum.reject(socket.assigns.ticket_allocations, fn ticket_allocation ->
        ticket_id(ticket_allocation) == id
      end)

    {:noreply, assign(socket, :ticket_allocations, ticket_allocations)}
  end

  def handle_event("select_ticket_design", %{"ticket_design" => %{"value" => design}}, socket) do
    {:noreply, assign(socket, :selected_ticket_design, normalize_ticket_design(design))}
  end

  def handle_event("select_ticket_design", %{"value" => design}, socket) do
    {:noreply, assign(socket, :selected_ticket_design, normalize_ticket_design(design))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <main class="ticket-bulk-print-container min-h-screen bg-[#eef2f7] px-4 py-8 text-[#10143b] sm:px-6 lg:px-8">
      <section class="mx-auto max-w-6xl">
        <div class="ticket-print-actions no-print mb-5 flex flex-col-reverse gap-3 sm:flex-row sm:justify-end">
          <div class="mr-auto rounded-xl border border-[#dfe5f2] bg-white px-4 py-3 shadow-[0_12px_24px_rgba(20,27,72,0.08)]">
            <p class="text-[0.65rem] font-black uppercase tracking-[0.16em] text-[#8b92ad]">
              Printing
            </p>
            <p class="mt-1 text-sm font-extrabold text-[#10143b]">
              {@print_filter_label} · {length(@ticket_allocations)} tickets
            </p>
          </div>
          <form
            id="ticket-bulk-design-form"
            phx-change="select_ticket_design"
            class="rounded-xl border border-[#dfe5f2] bg-white px-4 py-3 shadow-[0_12px_24px_rgba(20,27,72,0.08)]"
          >
            <label
              for="ticket-bulk-design-select"
              class="block text-[0.65rem] font-black uppercase tracking-[0.16em] text-[#8b92ad]"
            >
              Ticket design
            </label>
            <select
              id="ticket-bulk-design-select"
              name="ticket_design[value]"
              class="mt-1 w-full min-w-44 rounded-lg border border-[#dce3ef] bg-white px-3 py-2 text-sm font-extrabold text-[#10143b] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
            >
              <option
                :for={{label, value} <- ticket_design_options()}
                value={value}
                selected={@selected_ticket_design == value}
              >
                {label}
              </option>
            </select>
          </form>
          <.link
            navigate={~p"/ticket_allocation"}
            class="inline-flex items-center justify-center rounded-lg border border-[#dde2ef] bg-white px-5 py-3 text-sm font-extrabold text-[#313957] transition hover:bg-[#f7f9fc]"
          >
            Back
          </.link>
          <button
            id="ticket-bulk-print-button"
            type="button"
            phx-hook="PrintPage"
            disabled={@ticket_allocations == []}
            class="inline-flex items-center justify-center gap-2 rounded-lg bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_12px_26px_rgba(82,97,214,0.22)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2]"
          >
            <.icon name="hero-printer" class="size-5" /> Print Tickets
          </button>
        </div>

        <div
          :if={@ticket_allocations == []}
          class="rounded-2xl border border-[#e8ebf6] bg-white px-6 py-12 text-center shadow-[0_20px_60px_rgba(20,27,72,0.08)]"
        >
          <p class="text-sm font-extrabold text-[#66708f]">No printable tickets found.</p>
        </div>

        <section
          id="ticket-bulk-print-sheet"
          class="ticket-bulk-print-sheet grid gap-5 md:grid-cols-2"
        >
          <section
            :for={
              {ticket_group, page_number} <-
                Enum.with_index(Enum.chunk_every(@ticket_allocations, 4), 1)
            }
            id={"ticket-bulk-page-#{page_number}"}
            class="ticket-bulk-page contents"
          >
            <article
              :for={ticket_allocation <- ticket_group}
              id={"bulk-ticket-#{ticket_id(ticket_allocation)}"}
              class={[
                "ticket-bulk-card ticket-cutout ticket-design relative overflow-hidden bg-white shadow-[0_18px_46px_rgba(16,20,59,0.14)]",
                ticket_design_class(ticket_allocation, @selected_ticket_design)
              ]}
            >
              <button
                id={"cancel-bulk-ticket-#{ticket_id(ticket_allocation)}"}
                type="button"
                phx-click="cancel_ticket"
                phx-value-id={ticket_id(ticket_allocation)}
                class="no-print absolute right-4 top-4 z-20 inline-flex items-center justify-center gap-1.5 rounded-full border border-red-200 bg-white/95 px-3 py-1.5 text-[0.65rem] font-black uppercase tracking-wide text-red-600 shadow-[0_10px_22px_rgba(16,20,59,0.16)] transition hover:-translate-y-0.5 hover:border-red-300 hover:bg-red-50"
              >
                <.icon name="hero-x-mark" class="size-4" /> Cancel
              </button>
              <div class="grid min-h-[10.25rem] grid-cols-[1fr_7rem]">
                <section class="px-4 py-4">
                  <div class="ticket-inner-frame flex min-h-[7.85rem] flex-col justify-between px-4 py-3 text-center">
                    <header class="space-y-2">
                      <div class="flex items-center justify-center gap-3">
                        <span class="grid size-9 place-items-center overflow-hidden rounded-full bg-white p-1 shadow-[0_8px_18px_rgba(255,152,24,0.18)]">
                          <img
                            src="/images/image2.png"
                            alt="NAC logo"
                            class="h-full w-full object-cover"
                          />
                        </span>
                        <div class="text-left">
                          <p class="text-[0.55rem] font-black uppercase tracking-[0.18em] text-[#ff9818]">
                            New Apostolic Church
                          </p>
                          <p class="mt-0.5 text-[0.65rem] font-extrabold uppercase text-[#10143b]">
                            {print_detail_class(
                              @print_details,
                              @ticket_class_names,
                              ticket_allocation
                            )}
                          </p>
                        </div>
                      </div>

                      <div>
                        <h2 class="text-2xl font-black uppercase tracking-normal text-[#10143b]">
                          {@print_details.event_title}
                        </h2>
                        <p class="mx-auto mt-1 max-w-sm text-[0.65rem] font-bold leading-4 text-[#66708f]">
                          This ticket admits {full_name(ticket_allocation)} and must be presented at
                          entry.
                        </p>
                      </div>
                    </header>

                    <div class="mt-2 border-y border-[#e8edf7] py-2">
                      <div class="grid grid-cols-[1fr_auto] gap-3 text-left">
                        <div>
                          <p class="text-[0.52rem] font-black uppercase tracking-[0.16em] text-[#ff9818]">
                            Ticket holder
                          </p>
                          <p class="mt-0.5 text-sm font-black uppercase text-[#10143b]">
                            {full_name(ticket_allocation)}
                          </p>
                        </div>
                        <div class="text-right">
                          <p class="text-[0.52rem] font-black uppercase tracking-[0.16em] text-[#ff9818]">
                            Entry
                          </p>
                          <p class="mt-0.5 text-lg font-black text-[#10143b]">Pass</p>
                        </div>
                      </div>
                    </div>

                    <dl class="mt-2 grid grid-cols-4 gap-2 text-center">
                      <.ticket_fact
                        label="Date"
                        value={@print_details.event_date}
                      />
                      <.ticket_fact
                        label="Time"
                        value={@print_details.event_time}
                      />
                      <.ticket_fact
                        label="Class"
                        value={
                          print_detail_class(@print_details, @ticket_class_names, ticket_allocation)
                        }
                      />
                      <.ticket_fact label="Status" value={status_label(ticket_allocation.status)} />
                    </dl>
                  </div>
                </section>

                <aside class="ticket-stub relative border-l-2 border-dotted border-[#10143b]/45 bg-[#fff4e8] px-3 py-4">
                  <div class="ticket-inner-frame flex min-h-[7.85rem] flex-col items-center justify-center gap-3 px-2 py-3">
                    <img
                      src={TicketBarcode.code128_data_uri(ticket_number(ticket_allocation))}
                      alt={"Barcode for ticket #{ticket_number(ticket_allocation)}"}
                      class="ticket-barcode-image h-20 w-12 shrink-0 object-contain"
                    />
                    <p class="text-[0.5rem] font-black uppercase tracking-[0.14em] text-[#ff9818] [writing-mode:vertical-rl]">
                      Ticket Number
                    </p>
                    <p class="font-mono text-[0.65rem] font-black tracking-[0.18em] text-[#10143b] [writing-mode:vertical-rl]">
                      {ticket_number(ticket_allocation)}
                    </p>
                  </div>
                </aside>
              </div>

              <section class="bg-[#10143b] px-4 py-1.5 text-white">
                <div class="flex items-center justify-between gap-3 text-[0.52rem] font-black uppercase tracking-[0.14em]">
                  <span>Reference: NAC-TKT-{ticket_allocation.id}</span>
                  <span>{format_datetime(DateTime.utc_now())}</span>
                </div>
              </section>
            </article>
          </section>
        </section>
      </section>
    </main>
    """
  end

  attr :label, :string, required: true
  attr :value, :any, required: true

  defp ticket_fact(assigns) do
    ~H"""
    <div>
      <dt class="text-[0.5rem] font-black uppercase tracking-[0.12em] text-[#ff9818]">
        {@label}
      </dt>
      <dd class="mt-0.5 text-[0.6rem] font-black uppercase text-[#10143b]">{blank(@value)}</dd>
    </div>
    """
  end

  defp ticket_class_names do
    TicketClassService.list_ticketclasses()
    |> Map.new(&{&1.id, &1.class_name})
  end

  defp ticket_class_name(ticket_class_names, class_id) do
    Map.get(ticket_class_names, class_id, "-")
  end

  defp print_details(params, ticket_class_names) do
    %{
      event_title: params |> Map.get("event_title", "Event Ticket") |> blank(),
      event_date: params |> Map.get("event_date") |> format_event_date(),
      event_time: params |> Map.get("event_time") |> format_event_time(),
      ticket_class_id: parse_id(Map.get(params, "ticket_class_id")),
      ticket_class_name:
        ticket_class_name(ticket_class_names, parse_id(Map.get(params, "ticket_class_id")))
    }
  end

  defp print_detail_class(%{ticket_class_id: nil}, ticket_class_names, ticket_allocation),
    do: ticket_class_name(ticket_class_names, ticket_allocation.class_id)

  defp print_detail_class(
         %{ticket_class_name: class_name},
         _ticket_class_names,
         _ticket_allocation
       ),
       do: class_name

  defp full_name(ticket_allocation) do
    [ticket_allocation.first_name, ticket_allocation.last_name]
    |> Enum.reject(&blank?/1)
    |> Enum.join(" ")
    |> blank()
  end

  defp format_datetime(%DateTime{} = datetime) do
    Calendar.strftime(datetime, "%d/%m/%Y %H:%M:%S")
  end

  defp format_event_date(nil), do: "-"

  defp format_event_date(date) do
    case Date.from_iso8601(to_string(date)) do
      {:ok, date} -> Calendar.strftime(date, "%B %d, %Y")
      _ -> blank(date)
    end
  end

  defp format_event_time(nil), do: "-"

  defp format_event_time(time) do
    case Time.from_iso8601(to_string(time) <> ":00") do
      {:ok, time} -> Calendar.strftime(time, "%I:%M %p")
      _ -> blank(time)
    end
  end

  defp parse_id(nil), do: nil

  defp parse_id(value) do
    case Integer.parse(to_string(value)) do
      {id, ""} -> id
      _ -> nil
    end
  end

  defp ticket_number(ticket_allocation) do
    ticket_allocation.receipt_number
    |> blank()
    |> to_string()
  end

  defp ticket_id(ticket_allocation), do: ticket_allocation.id |> blank() |> to_string()

  defp ticket_design_class(_ticket_allocation, "design_" <> number), do: "ticket-design-#{number}"

  defp ticket_design_class(ticket_allocation, _selected_ticket_design) do
    design_number = ticket_allocation.id |> design_seed() |> rem(10) |> Kernel.+(1)
    "ticket-design-#{design_number}"
  end

  defp design_seed(value) when is_integer(value), do: value
  defp design_seed(nil), do: 0
  defp design_seed(value), do: :erlang.phash2(to_string(value), 10)

  defp selected_ticket_design(params) do
    design = params |> Map.get("ticket_design", "auto") |> to_string() |> String.trim()

    normalize_ticket_design(design)
  end

  defp normalize_ticket_design(design) do
    design = design |> to_string() |> String.trim()

    if design in Enum.map(1..10, &"design_#{&1}"), do: design, else: "auto"
  end

  defp ticket_design_options do
    [{"Auto rotate designs", "auto"}] ++
      Enum.map(1..10, &{"Design #{&1}", "design_#{&1}"})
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

  defp blank?(nil), do: true
  defp blank?(""), do: true
  defp blank?(_value), do: false

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value
end
