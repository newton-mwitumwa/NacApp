defmodule NacAppWeb.MusicPdfReportLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.DownloadedPdfReportService
  alias NacApp.PdfMusicService

  @default_filters %{
    "q" => "",
    "status" => "all",
    "province" => "all",
    "from_date" => "",
    "to_date" => ""
  }

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <main
        id="music-pdf-report-page"
        class="min-h-screen bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="mx-auto max-w-7xl">
          <div class="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between print:hidden">
            <div>
              <p class="text-xs font-extrabold uppercase tracking-[0.18em] text-[#5261d6]">
                Reports
              </p>
              <h1 class="mt-2 text-3xl font-extrabold tracking-normal text-[#11152b]">
                Music PDF Reports
              </h1>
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
                <li class="text-[#5f6682]">Reports</li>
                <li class="text-[#c5cada]">/</li>
                <li class="text-[#5f6682]">Music PDF Reports</li>
              </ol>
            </div>

            <div class="flex flex-col gap-3 sm:flex-row">
              <a
                id="music-pdf-report-export"
                href={@csv_href}
                download="music-pdf-report.csv"
                class="inline-flex items-center justify-center gap-2 rounded-full border border-[#dde2ef] bg-white px-5 py-3 text-sm font-extrabold text-[#5261d6] shadow-sm transition hover:-translate-y-0.5 hover:bg-[#f7f8ff]"
              >
                <.icon name="hero-arrow-down-tray" class="size-5" /> Export CSV
              </a>
              <button
                id="music-pdf-report-print"
                type="button"
                phx-click="record_pdf_report_download"
                phx-hook="PrintPage"
                data-print-log="true"
                class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2]"
              >
                <.icon name="hero-printer" class="size-5" /> Print Report
              </button>
            </div>
          </div>

          <section class="mt-7 rounded-2xl border border-[#e8ebf6] bg-white p-5 shadow-[0_20px_60px_rgba(20,27,72,0.08)] print:hidden">
            <.form
              for={@filter_form}
              id="music-pdf-report-filter-form"
              phx-change="filter"
              class="grid gap-4 md:grid-cols-2 xl:grid-cols-[1fr_12rem_14rem_12rem_12rem]"
            >
              <.input
                field={@filter_form[:q]}
                type="text"
                label="Search"
                placeholder="Hymn title, province, PDF path"
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#9ba3bd] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
              <.input
                field={@filter_form[:status]}
                type="select"
                label="Status"
                options={[
                  {"All statuses", "all"},
                  {"Pending", "pending"},
                  {"Approved", "approved"},
                  {"Referred", "referred"}
                ]}
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
              <.input
                field={@filter_form[:province]}
                type="select"
                label="Province"
                options={@province_options}
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
              <.input
                field={@filter_form[:from_date]}
                type="date"
                label="From"
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
              <.input
                field={@filter_form[:to_date]}
                type="date"
                label="To"
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
            </.form>
          </section>

          <section
            id="music-pdf-report"
            class="mt-7 bg-white p-4 shadow-[0_24px_70px_rgba(20,27,72,0.1)] sm:p-7 print:mt-0 print:p-0 print:shadow-none"
          >
            <div class="border border-[#11152b] bg-white px-5 py-5 text-[#11152b] print:border-black print:px-3 print:py-2">
              <div class="grid gap-4 md:grid-cols-[1fr_auto] md:items-center">
                <div>
                  <p class="text-[0.68rem] font-extrabold uppercase tracking-[0.26em] text-[#626987] print:text-black">
                    PDF Music Management
                  </p>
                  <h2 class="mt-2 text-2xl font-extrabold tracking-normal print:mt-1 print:text-lg">
                    Music PDF Report
                  </h2>
                  <p class="mt-2 text-sm font-bold text-[#4b536f] print:text-[10px] print:text-black">
                    Generated from PDF Music Management records
                  </p>
                </div>

                <div class="border border-[#dfe5f3] px-5 py-3 text-center print:border-black print:px-3 print:py-1.5">
                  <span class="block text-[0.68rem] font-extrabold uppercase tracking-[0.18em] text-[#8b92ad] print:text-black">
                    Total PDFs
                  </span>
                  <span
                    id="music-pdf-report-total"
                    class="mt-1 block text-2xl font-extrabold print:text-base"
                  >
                    {@summary.total}
                  </span>
                </div>
              </div>
            </div>

            <div class="grid gap-0 border-x border-b border-[#11152b] bg-white md:grid-cols-4 print:border-black">
              <.summary_field label="Approved" value={@summary.approved} />
              <.summary_field label="Pending" value={@summary.pending} />
              <.summary_field label="Referred" value={@summary.referred} />
              <.summary_field label="Provinces" value={@summary.provinces} />
            </div>

            <div class="overflow-hidden border-x border-b border-[#11152b] bg-white print:border-black">
              <table id="music-pdf-report-table" class="w-full text-left text-sm">
                <thead class="bg-[#f5f7ff] text-[0.68rem] font-extrabold uppercase tracking-wide text-[#626987] print:border-b print:border-black print:bg-white print:text-black">
                  <tr>
                    <th class="px-3 py-2 print:px-2 print:py-1">Province</th>
                    <th class="px-3 py-2 print:px-2 print:py-1">Hymn Title</th>
                    <th class="px-3 py-2 print:px-2 print:py-1">PDF</th>
                    <th class="px-3 py-2 print:px-2 print:py-1">Status</th>
                    <th class="px-3 py-2 print:px-2 print:py-1">Date Created</th>
                  </tr>
                </thead>
                <tbody
                  id="music-pdf-report-rows"
                  phx-update="stream"
                  class="divide-y divide-[#dfe3ef] print:divide-black"
                >
                  <tr :for={{id, pdf_music} <- @streams.pdf_music_report} id={id}>
                    <td class="px-3 py-2.5 font-bold print:px-2 print:py-1">
                      {blank(pdf_music.province)}
                    </td>
                    <td class="px-3 py-2.5 font-extrabold text-[#11152b] print:px-2 print:py-1">
                      {blank(pdf_music.hymn_title)}
                    </td>
                    <td class="px-3 py-2.5 print:px-2 print:py-1">
                      <.pdf_link path={pdf_music.pdf_music_copy} />
                    </td>
                    <td class="px-3 py-2.5 print:px-2 print:py-1">
                      <span class="font-extrabold">{status_label(pdf_music.status)}</span>
                    </td>
                    <td class="px-3 py-2.5 font-bold text-[#626987] print:px-2 print:py-1 print:text-black">
                      {format_datetime(pdf_music.inserted_at)}
                    </td>
                  </tr>
                  <tr id="music-pdf-report-empty-row" class="hidden only:table-row">
                    <td colspan="5" class="px-3 py-8 text-center font-bold text-[#626987]">
                      No PDF music records found.
                    </td>
                  </tr>
                </tbody>
              </table>
            </div>
          </section>
        </div>
      </main>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    filters = @default_filters

    {:ok,
     socket
     |> assign(:page_title, "Music PDF Reports")
     |> assign(:filters, filters)
     |> assign_report(filters)}
  end

  @impl true
  def handle_event("record_pdf_report_download", _params, socket) do
    user = socket.assigns[:current_user]

    DownloadedPdfReportService.create_downloaded_pdf_report(%{
      downloaded_by_id: user.id,
      downloaded_by_name: user_name(user),
      pdf_report: "Music PDF Report",
      report_path: ~p"/music_pdf_reports",
      date_downloaded: DateTime.utc_now() |> DateTime.truncate(:second)
    })

    {:noreply, socket}
  end

  @impl true
  def handle_event("filter", %{"music_pdf_report" => filters}, socket) do
    filters = normalize_filters(filters)

    {:noreply,
     socket
     |> assign(:filters, filters)
     |> assign_report(filters)}
  end

  attr :label, :string, required: true
  attr :value, :any, required: true

  defp summary_field(assigns) do
    ~H"""
    <div class="border-b border-[#11152b] bg-white p-4 last:border-b-0 md:border-b-0 md:border-r md:last:border-r-0 print:border-black print:p-2">
      <p class="text-[0.68rem] font-extrabold uppercase tracking-[0.18em] text-[#626987] print:text-black">
        {@label}
      </p>
      <p class="mt-2 text-xl font-extrabold text-[#11152b] print:mt-1 print:text-xs">
        {@value}
      </p>
    </div>
    """
  end

  attr :path, :any, required: true

  defp pdf_link(assigns) do
    ~H"""
    <%= if blank?(@path) do %>
      <span>-</span>
    <% else %>
      <a
        href={@path}
        target="_blank"
        rel="noopener"
        class="inline-flex items-center gap-2 font-extrabold text-[#5261d6] transition hover:text-[#3d49b2] print:text-black"
      >
        <.icon name="hero-document-text" class="size-4 print:hidden" /> Open PDF
      </a>
    <% end %>
    """
  end

  defp assign_report(socket, filters) do
    records =
      PdfMusicService.list_pdfmusics()
      |> apply_filters(filters)

    socket
    |> assign(:filter_form, to_form(filters, as: :music_pdf_report))
    |> assign(:province_options, province_options())
    |> assign(:summary, summary(records))
    |> assign(:csv_href, csv_href(records))
    |> stream(:pdf_music_report, records, reset: true)
  end

  defp apply_filters(records, filters) do
    filters = normalize_filters(filters)

    records
    |> filter_by_search(filters["q"])
    |> filter_by_status(filters["status"])
    |> filter_by_province(filters["province"])
    |> filter_by_created_from(filters["from_date"])
    |> filter_by_created_to(filters["to_date"])
  end

  defp filter_by_search(records, search) do
    search = search |> to_string() |> String.trim() |> String.downcase()

    if search == "" do
      records
    else
      Enum.filter(records, fn record ->
        [record.province, record.hymn_title, record.pdf_music_copy, record.status]
        |> Enum.any?(fn value ->
          value
          |> to_string()
          |> String.downcase()
          |> String.contains?(search)
        end)
      end)
    end
  end

  defp filter_by_status(records, status) when status in ["pending", "approved", "referred"] do
    Enum.filter(records, &(&1.status == status))
  end

  defp filter_by_status(records, _status), do: records

  defp filter_by_province(records, province) when province not in [nil, "", "all"] do
    Enum.filter(records, &(normalize(&1.province) == normalize(province)))
  end

  defp filter_by_province(records, _province), do: records

  defp filter_by_created_from(records, ""), do: records
  defp filter_by_created_from(records, nil), do: records

  defp filter_by_created_from(records, date_string) do
    case Date.from_iso8601(date_string) do
      {:ok, date} ->
        Enum.filter(records, fn record ->
          case date_from_datetime(record.inserted_at) do
            nil -> false
            inserted_date -> Date.compare(inserted_date, date) != :lt
          end
        end)

      {:error, _reason} ->
        records
    end
  end

  defp filter_by_created_to(records, ""), do: records
  defp filter_by_created_to(records, nil), do: records

  defp filter_by_created_to(records, date_string) do
    case Date.from_iso8601(date_string) do
      {:ok, date} ->
        Enum.filter(records, fn record ->
          case date_from_datetime(record.inserted_at) do
            nil -> false
            inserted_date -> Date.compare(inserted_date, date) != :gt
          end
        end)

      {:error, _reason} ->
        records
    end
  end

  defp province_options do
    provinces =
      PdfMusicService.list_pdfmusics()
      |> Enum.map(&blank_text(&1.province))
      |> Enum.reject(&(&1 == ""))
      |> Enum.uniq()
      |> Enum.sort_by(&String.downcase/1)
      |> Enum.map(&{&1, &1})

    [{"All provinces", "all"} | provinces]
  end

  defp summary(records) do
    %{
      total: length(records),
      approved: Enum.count(records, &(&1.status == "approved")),
      pending: Enum.count(records, &(&1.status == "pending")),
      referred: Enum.count(records, &(&1.status == "referred")),
      provinces:
        records
        |> Enum.map(&blank_text(&1.province))
        |> Enum.reject(&(&1 == ""))
        |> Enum.uniq()
        |> length()
    }
  end

  defp csv_href(records) do
    csv =
      [
        ["Province", "Hymn Title", "PDF Music Copy", "Status", "Date Created"]
        | Enum.map(records, fn record ->
            [
              record.province,
              record.hymn_title,
              record.pdf_music_copy,
              status_label(record.status),
              format_datetime(record.inserted_at)
            ]
          end)
      ]
      |> Enum.map(&csv_row/1)
      |> Enum.join("\n")

    "data:text/csv;charset=utf-8," <> URI.encode(csv)
  end

  defp csv_row(values) do
    values
    |> Enum.map(fn value ->
      escaped =
        value
        |> to_string()
        |> String.replace("\"", "\"\"")

      "\"#{escaped}\""
    end)
    |> Enum.join(",")
  end

  defp normalize_filters(filters) do
    filters = filters || %{}

    @default_filters
    |> Map.merge(%{
      "q" => blank_text(Map.get(filters, "q")),
      "status" =>
        allowed_value(
          Map.get(filters, "status"),
          ["all", "pending", "approved", "referred"],
          "all"
        ),
      "province" => blank_text(Map.get(filters, "province")) |> empty_to_default("all"),
      "from_date" => date_filter(Map.get(filters, "from_date")),
      "to_date" => date_filter(Map.get(filters, "to_date"))
    })
  end

  defp allowed_value(value, allowed, default) do
    value = to_string(value || "")
    if value in allowed, do: value, else: default
  end

  defp date_filter(value) do
    value = blank_text(value)

    case Date.from_iso8601(value) do
      {:ok, _date} -> value
      {:error, _reason} -> ""
    end
  end

  defp date_from_datetime(nil), do: nil
  defp date_from_datetime(%DateTime{} = datetime), do: DateTime.to_date(datetime)
  defp date_from_datetime(%NaiveDateTime{} = datetime), do: NaiveDateTime.to_date(datetime)

  defp format_datetime(nil), do: "-"
  defp format_datetime(%DateTime{} = datetime), do: Calendar.strftime(datetime, "%d %b %Y %H:%M")

  defp format_datetime(%NaiveDateTime{} = datetime),
    do: Calendar.strftime(datetime, "%d %b %Y %H:%M")

  defp status_label("approved"), do: "Approved"
  defp status_label("pending"), do: "Pending"
  defp status_label("referred"), do: "Referred"
  defp status_label(status), do: blank(status)

  defp blank?(value), do: blank_text(value) == ""
  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value |> to_string() |> String.trim() |> empty_to_dash()

  defp blank_text(nil), do: ""
  defp blank_text(value), do: value |> to_string() |> String.trim()

  defp empty_to_dash(""), do: "-"
  defp empty_to_dash(value), do: value

  defp empty_to_default("", default), do: default
  defp empty_to_default(value, _default), do: value

  defp normalize(value) do
    value
    |> to_string()
    |> String.downcase()
    |> String.replace(~r/\s+/, " ")
    |> String.trim()
  end

  defp user_name(user) do
    [user.first_name, user.second_name]
    |> Enum.map(&blank_text/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.join(" ")
    |> empty_to_default(user.email || "User #{user.id}")
  end
end
