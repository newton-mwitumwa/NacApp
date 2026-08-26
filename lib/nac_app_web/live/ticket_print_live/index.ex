defmodule NacAppWeb.TicketPrintLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.TicketAllocationService
  alias NacApp.TicketClassService
  alias NacAppWeb.TicketBarcode

  @impl true
  def mount(%{"id" => id} = params, _session, socket) do
    ticket_allocation = TicketAllocationService.get_ticket_allocation!(id)
    ticket_class_names = ticket_class_names()
    print_details = print_details(params, ticket_allocation, ticket_class_names)

    {:ok,
     assign(socket,
       ticket_allocation: ticket_allocation,
       print_details: print_details,
       selected_ticket_design: selected_ticket_design(params),
       page_title: "Print Ticket"
     )}
  end

  @impl true
  def handle_event("select_ticket_design", %{"ticket_design" => %{"value" => design}}, socket) do
    {:noreply, assign(socket, :selected_ticket_design, normalize_ticket_design(design))}
  end

  def handle_event("select_ticket_design", %{"value" => design}, socket) do
    {:noreply, assign(socket, :selected_ticket_design, normalize_ticket_design(design))}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <main class="ticket-print-container min-h-screen bg-[#eef2f7] px-4 py-8 text-[#10143b] sm:px-6 lg:px-8">
      <section class="ticket-print-shell mx-auto max-w-4xl">
        <div class="ticket-print-actions no-print mb-5 flex flex-col-reverse gap-3 sm:flex-row sm:justify-end">
          <form
            id="ticket-design-form"
            phx-change="select_ticket_design"
            class="mr-auto rounded-xl border border-[#dfe5f2] bg-white px-4 py-3 shadow-[0_12px_24px_rgba(20,27,72,0.08)]"
          >
            <label
              for="ticket-design-select"
              class="block text-[0.65rem] font-black uppercase tracking-[0.16em] text-[#8b92ad]"
            >
              Ticket design
            </label>
            <select
              id="ticket-design-select"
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
            id="ticket-print-button"
            type="button"
            phx-hook="PrintPage"
            class="inline-flex items-center justify-center gap-2 rounded-lg bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_12px_26px_rgba(82,97,214,0.22)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2]"
          >
            <.icon name="hero-printer" class="size-5" /> Print Ticket
          </button>
        </div>

        <article
          id="ticket-print-area"
          class={[
            "ticket-print-card ticket-cutout ticket-design relative overflow-hidden bg-white shadow-[0_24px_70px_rgba(16,20,59,0.16)]",
            ticket_design_class(@ticket_allocation, @selected_ticket_design)
          ]}
        >
          <div class="grid min-h-[15.5rem] grid-cols-1 md:grid-cols-[1fr_11.5rem]">
            <section class="relative px-5 py-5 sm:px-7">
              <div class="ticket-inner-frame flex min-h-[12rem] flex-col justify-between px-5 py-5 text-center">
                <header class="space-y-3">
                  <div class="flex items-center justify-center gap-4">
                    <span class="grid size-12 place-items-center overflow-hidden rounded-full bg-white p-1 shadow-[0_10px_24px_rgba(255,152,24,0.2)]">
                      <img src="/images/image2.png" alt="NAC logo" class="h-full w-full object-cover" />
                    </span>
                    <div class="text-left">
                      <p class="text-[0.65rem] font-black uppercase tracking-[0.2em] text-[#ff9818]">
                        New Apostolic Church
                      </p>
                      <p class="mt-1 text-xs font-extrabold uppercase text-[#10143b]">
                        {@print_details.ticket_class_name}
                      </p>
                    </div>
                  </div>

                  <div>
                    <h1 class="text-3xl font-black uppercase tracking-normal text-[#10143b] sm:text-5xl">
                      {@print_details.event_title}
                    </h1>
                    <p class="mx-auto mt-2 max-w-lg text-xs font-bold leading-5 text-[#66708f]">
                      This ticket admits {full_name(@ticket_allocation)} to a New Apostolic Church
                      event and must be presented at entry.
                    </p>
                  </div>
                </header>

                <div class="mt-4 border-y-2 border-[#e8edf7] py-3">
                  <div class="grid gap-5 text-left sm:grid-cols-[1fr_auto] sm:items-end">
                    <div>
                      <p class="text-[0.65rem] font-black uppercase tracking-[0.18em] text-[#ff9818]">
                        Ticket holder
                      </p>
                      <p class="mt-1 text-xl font-black uppercase text-[#10143b]">
                        {full_name(@ticket_allocation)}
                      </p>
                    </div>
                    <div class="text-left sm:text-right">
                      <p class="text-[0.65rem] font-black uppercase tracking-[0.18em] text-[#ff9818]">
                        Entry
                      </p>
                      <p class="mt-1 text-2xl font-black text-[#10143b]">Pass</p>
                    </div>
                  </div>
                </div>

                <dl class="mt-4 grid gap-3 text-center sm:grid-cols-4">
                  <.ticket_fact
                    label="Date"
                    value={@print_details.event_date}
                  />
                  <.ticket_fact
                    label="Time"
                    value={@print_details.event_time}
                  />
                  <.ticket_fact label="Class" value={@print_details.ticket_class_name} />
                  <.ticket_fact label="Status" value={status_label(@ticket_allocation.status)} />
                </dl>
              </div>
            </section>

            <aside class="ticket-stub relative border-t-2 border-dotted border-[#10143b]/45 bg-[#fff4e8] px-5 py-5 md:border-l-2 md:border-t-0">
              <div class="ticket-inner-frame flex min-h-[12rem] flex-row items-center justify-center gap-4 px-4 py-4 md:flex-col">
                <img
                  src={TicketBarcode.code128_data_uri(ticket_number(@ticket_allocation))}
                  alt={"Barcode for ticket #{ticket_number(@ticket_allocation)}"}
                  class="ticket-barcode-image h-28 w-16 shrink-0 object-contain md:h-32 md:w-20"
                />
                <div class="flex min-w-0 items-center gap-3 md:block md:text-center">
                  <p class="writing-mode-vertical text-[0.6rem] font-black uppercase tracking-[0.16em] text-[#ff9818] md:mx-auto">
                    Ticket Number
                  </p>
                  <p class="font-mono text-xs font-black tracking-[0.22em] text-[#10143b] md:mt-3 md:[writing-mode:vertical-rl]">
                    {ticket_number(@ticket_allocation)}
                  </p>
                </div>
              </div>
            </aside>
          </div>

          <section class="bg-[#10143b] px-5 py-2.5 text-white sm:px-7">
            <div class="flex flex-col gap-2 text-[0.65rem] font-black uppercase tracking-[0.16em] sm:flex-row sm:items-center sm:justify-between">
              <span>Reference: NAC-TKT-{@ticket_allocation.id}</span>
              <span>Printed: {format_datetime(DateTime.utc_now())}</span>
            </div>
          </section>
        </article>
      </section>
    </main>
    """
  end

  attr :label, :string, required: true
  attr :value, :any, required: true

  defp ticket_fact(assigns) do
    ~H"""
    <div>
      <dt class="text-[0.65rem] font-black uppercase tracking-[0.16em] text-[#ff9818]">
        {@label}
      </dt>
      <dd class="mt-1 text-xs font-black uppercase text-[#10143b]">{blank(@value)}</dd>
    </div>
    """
  end

  defp full_name(ticket_allocation) do
    [ticket_allocation.first_name, ticket_allocation.last_name]
    |> Enum.reject(&blank?/1)
    |> Enum.join(" ")
    |> blank()
  end

  defp ticket_class_names do
    TicketClassService.list_ticketclasses()
    |> Map.new(&{&1.id, &1.class_name})
  end

  defp print_details(params, ticket_allocation, ticket_class_names) do
    selected_class_id = parse_id(Map.get(params, "ticket_class_id"))
    class_id = selected_class_id || ticket_allocation.class_id

    %{
      event_title: params |> Map.get("event_title", "Event Ticket") |> blank(),
      event_date: params |> Map.get("event_date") |> format_event_date(),
      event_time: params |> Map.get("event_time") |> format_event_time(),
      ticket_class_name: Map.get(ticket_class_names, class_id, "-")
    }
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
