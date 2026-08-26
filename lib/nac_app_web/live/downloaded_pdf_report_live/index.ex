defmodule NacAppWeb.DownloadedPdfReportLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.DownloadedPdfReportService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <main
        id="downloaded-pdf-report-page"
        class="min-h-screen bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="mx-auto max-w-7xl">
          <div>
            <p class="text-xs font-extrabold uppercase tracking-[0.18em] text-[#5261d6]">
              Reports
            </p>
            <h1 class="mt-2 text-3xl font-extrabold tracking-normal text-[#11152b]">
              Downloaded PDF Reports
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
              <li class="text-[#5f6682]">Downloaded PDF Reports</li>
            </ol>
          </div>

          <section class="mt-7 overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_24px_70px_rgba(20,27,72,0.1)]">
            <div class="border-b border-[#eef0f7] px-5 py-4">
              <p class="text-[0.68rem] font-extrabold uppercase tracking-[0.18em] text-[#626987]">
                Print history
              </p>
              <h2 class="mt-1 text-xl font-extrabold text-[#11152b]">
                PDF Report Downloads
              </h2>
            </div>

            <div class="overflow-x-auto">
              <table id="downloaded-pdf-report-table" class="w-full min-w-[48rem] text-left text-sm">
                <thead class="bg-[#f5f7ff] text-[0.68rem] font-extrabold uppercase tracking-wide text-[#626987]">
                  <tr>
                    <th class="px-4 py-3">Downloaded By</th>
                    <th class="px-4 py-3">PDF Report</th>
                    <th class="px-4 py-3">Date Downloaded</th>
                  </tr>
                </thead>
                <tbody
                  id="downloaded-pdf-report-rows"
                  phx-update="stream"
                  class="divide-y divide-[#eef0f7]"
                >
                  <tr :for={{id, report} <- @streams.downloaded_pdf_reports} id={id}>
                    <td class="px-4 py-3 font-extrabold text-[#11152b]">
                      {report.downloaded_by_name}
                    </td>
                    <td class="px-4 py-3">
                      <span class="inline-flex items-center gap-2 font-extrabold text-[#5261d6]">
                        <.icon name="hero-document-text" class="size-4" /> {report.pdf_report}
                      </span>
                    </td>
                    <td class="px-4 py-3 font-bold text-[#626987]">
                      {format_datetime(report.date_downloaded)}
                    </td>
                  </tr>
                  <tr id="downloaded-pdf-report-empty-row" class="hidden only:table-row">
                    <td colspan="3" class="px-4 py-10 text-center font-bold text-[#626987]">
                      No downloaded PDF reports found.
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
    reports = DownloadedPdfReportService.list_downloaded_pdf_reports()

    {:ok,
     socket
     |> assign(:page_title, "Downloaded PDF Reports")
     |> stream(:downloaded_pdf_reports, reports, reset: true)}
  end

  defp format_datetime(nil), do: "-"
  defp format_datetime(%DateTime{} = datetime), do: Calendar.strftime(datetime, "%d %b %Y %H:%M")

  defp format_datetime(%NaiveDateTime{} = datetime),
    do: Calendar.strftime(datetime, "%d %b %Y %H:%M")
end
