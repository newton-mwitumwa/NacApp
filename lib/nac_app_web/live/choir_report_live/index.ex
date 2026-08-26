defmodule NacAppWeb.ChoirReportLive.Index do
  use NacAppWeb, :live_view

  import Ecto.Query, warn: false

  alias NacApp.AttendanceRegisterService.AttendanceRegister
  alias NacApp.ChoirLeaderService.ChoirLeader
  alias NacApp.CongregationService
  alias NacApp.CongrgationRegisterService.CongrgationRegister
  alias NacApp.DownloadedPdfReportService
  alias NacApp.ProgramEventService
  alias NacApp.RehearsalPlanService.RehearsalPlan
  alias NacApp.Repo

  @voice_parts [
    {"Soprano", "soprano"},
    {"Alto", "alto"},
    {"Tenor", "tenor"},
    {"Bass", "bass"}
  ]

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <main
        id="choir-report-page"
        class="min-h-screen bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="mx-auto max-w-6xl">
          <div class="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between print:hidden">
            <div>
              <p class="text-xs font-extrabold uppercase tracking-[0.18em] text-[#5261d6]">
                Choir Reports
              </p>
              <h1 class="mt-2 text-3xl font-extrabold tracking-normal text-[#11152b]">
                Choir Rehearsal Report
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
                <li class="text-[#5f6682]">Choir Reports</li>
              </ol>
            </div>

            <button
              id="choir-report-print"
              type="button"
              phx-click="record_pdf_report_download"
              phx-hook="PrintPage"
              data-print-log="true"
              class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2]"
            >
              <.icon name="hero-printer" class="size-5" /> Print Report
            </button>
          </div>

          <section class="mt-7 rounded-2xl border border-[#e8ebf6] bg-white p-5 shadow-[0_20px_60px_rgba(20,27,72,0.08)] sm:p-6 print:hidden">
            <.form
              for={@filter_form}
              id="choir-report-filter-form"
              phx-change="select_event"
              class="space-y-5"
            >
              <div class="grid gap-4 md:grid-cols-2 xl:grid-cols-[1fr_13rem_16rem_1fr_13rem_auto]">
                <.input
                  field={@filter_form[:program_event_id]}
                  type="select"
                  label="Program Event"
                  prompt="Choose program event"
                  options={@program_event_options}
                  class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
                />
                <.input
                  field={@filter_form[:practice_date]}
                  type="date"
                  label="Practice Date"
                  class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
                />
                <.input
                  field={@filter_form[:rehearsal_time_duration]}
                  type="text"
                  label="Time and Duration"
                  placeholder="18:00 - 20:00"
                  class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#9ba3bd] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
                />
                <.input
                  field={@filter_form[:venue]}
                  type="select"
                  label="Venue"
                  prompt="Choose congregation"
                  options={@congregation_options}
                  class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
                />
                <.input
                  field={@filter_form[:apology_view]}
                  type="select"
                  label="Apologies"
                  options={[{"Names and apology", "details"}, {"Total only", "total"}]}
                  class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
                />
                <div class="flex items-end">
                  <.link
                    navigate={~p"/attendance_register"}
                    class="inline-flex items-center justify-center gap-2 rounded-full border border-[#dde2ef] bg-white px-5 py-3 text-sm font-extrabold text-[#5261d6] shadow-sm transition hover:-translate-y-0.5 hover:bg-[#f7f8ff]"
                  >
                    <.icon name="hero-clipboard-document-list" class="size-5" /> Attendance
                  </.link>
                </div>
              </div>

              <div class="rounded-2xl border border-[#dfe5f3] bg-gradient-to-b from-white to-[#fafbff] p-4 shadow-sm sm:p-5">
                <div class="mb-5 flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
                  <div class="flex items-center gap-3">
                    <span class="grid size-10 place-items-center rounded-xl bg-[#5261d6]/10 text-[#5261d6]">
                      <.icon name="hero-musical-note" class="size-5" />
                    </span>
                    <div>
                      <h3 class="text-sm font-extrabold uppercase tracking-[0.16em] text-[#626987]">
                        Report Leaders
                      </h3>
                      <p class="mt-1 text-xs font-semibold text-[#8b92ad]">
                        Select music leaders or type names that are not listed.
                      </p>
                    </div>
                  </div>
                </div>

                <div class="grid gap-5 xl:grid-cols-3">
                  <div class="rounded-xl border border-[#e6eaf5] bg-white p-4">
                    <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#626987]">
                      Rehearsal Conducted by
                    </p>

                    <input type="hidden" name="report_filter[conducted_by_ids][]" value="" />
                    <details id="report-filter-conducted-by-dropdown" class="group relative mt-3">
                      <summary class="flex cursor-pointer list-none items-center justify-between gap-3 rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-extrabold text-[#11152b] shadow-sm transition hover:border-[#5261d6]/50 hover:bg-[#fafbff]">
                        <span>
                          {selected_leader_count(@filter_form[:conducted_by_ids].value)} selected
                        </span>
                        <.icon
                          name="hero-chevron-down"
                          class="size-5 text-[#5261d6] transition group-open:rotate-180"
                        />
                      </summary>

                      <div
                        id="report-filter-conducted-by-options"
                        class="absolute z-20 mt-2 w-full overflow-hidden rounded-xl border border-[#dfe5f3] bg-white shadow-[0_18px_45px_rgba(20,27,72,0.16)]"
                      >
                        <div class="max-h-64 overflow-y-auto p-2">
                          <label
                            :for={{label, id} <- @music_leader_options}
                            for={"report-filter-conducted-by-#{id}"}
                            class="flex cursor-pointer items-start gap-3 rounded-lg p-3 text-sm font-bold text-[#11152b] transition hover:bg-[#f5f7ff]"
                          >
                            <input
                              id={"report-filter-conducted-by-#{id}"}
                              type="checkbox"
                              name="report_filter[conducted_by_ids][]"
                              value={id}
                              checked={leader_selected?(@filter_form[:conducted_by_ids].value, id)}
                              class="mt-0.5 size-4 rounded border-[#c8d0e3] text-[#5261d6] focus:ring-[#5261d6]/25"
                            />
                            <span class="leading-5">{label}</span>
                          </label>

                          <p
                            :if={@music_leader_options == []}
                            class="rounded-lg border border-dashed border-[#ccd3e6] px-3 py-4 text-center text-sm font-bold text-[#8b92ad]"
                          >
                            No music leaders found.
                          </p>
                        </div>
                      </div>
                    </details>

                    <.input
                      field={@filter_form[:conducted_by_other]}
                      type="textarea"
                      label="Type name if not listed"
                      rows="3"
                      placeholder="Enter names separated by comma or new line"
                      class="mt-3 min-h-24 w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#9ba3bd] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
                    />
                  </div>

                  <div class="rounded-xl border border-[#e6eaf5] bg-white p-4">
                    <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#626987]">
                      Assisted by
                    </p>

                    <input type="hidden" name="report_filter[assisted_by_ids][]" value="" />
                    <details id="report-filter-assisted-by-dropdown" class="group relative mt-3">
                      <summary class="flex cursor-pointer list-none items-center justify-between gap-3 rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-extrabold text-[#11152b] shadow-sm transition hover:border-[#5261d6]/50 hover:bg-[#fafbff]">
                        <span>
                          {selected_leader_count(@filter_form[:assisted_by_ids].value)} selected
                        </span>
                        <.icon
                          name="hero-chevron-down"
                          class="size-5 text-[#5261d6] transition group-open:rotate-180"
                        />
                      </summary>

                      <div
                        id="report-filter-assisted-by-options"
                        class="absolute z-20 mt-2 w-full overflow-hidden rounded-xl border border-[#dfe5f3] bg-white shadow-[0_18px_45px_rgba(20,27,72,0.16)]"
                      >
                        <div class="max-h-64 overflow-y-auto p-2">
                          <label
                            :for={{label, id} <- @music_leader_options}
                            for={"report-filter-assisted-by-#{id}"}
                            class="flex cursor-pointer items-start gap-3 rounded-lg p-3 text-sm font-bold text-[#11152b] transition hover:bg-[#f5f7ff]"
                          >
                            <input
                              id={"report-filter-assisted-by-#{id}"}
                              type="checkbox"
                              name="report_filter[assisted_by_ids][]"
                              value={id}
                              checked={leader_selected?(@filter_form[:assisted_by_ids].value, id)}
                              class="mt-0.5 size-4 rounded border-[#c8d0e3] text-[#5261d6] focus:ring-[#5261d6]/25"
                            />
                            <span class="leading-5">{label}</span>
                          </label>

                          <p
                            :if={@music_leader_options == []}
                            class="rounded-lg border border-dashed border-[#ccd3e6] px-3 py-4 text-center text-sm font-bold text-[#8b92ad]"
                          >
                            No music leaders found.
                          </p>
                        </div>
                      </div>
                    </details>

                    <.input
                      field={@filter_form[:assisted_by_other]}
                      type="textarea"
                      label="Type name if not listed"
                      rows="3"
                      placeholder="Enter names separated by comma or new line"
                      class="mt-3 min-h-24 w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#9ba3bd] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
                    />
                  </div>

                  <div class="rounded-xl border border-[#e6eaf5] bg-white p-4">
                    <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#626987]">
                      Music Leaders Present
                    </p>

                    <input
                      type="hidden"
                      name="report_filter[music_leader_present_ids][]"
                      value=""
                    />
                    <details
                      id="report-filter-music-leaders-present-dropdown"
                      class="group relative mt-3"
                    >
                      <summary class="flex cursor-pointer list-none items-center justify-between gap-3 rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-extrabold text-[#11152b] shadow-sm transition hover:border-[#5261d6]/50 hover:bg-[#fafbff]">
                        <span>
                          {selected_leader_count(@filter_form[:music_leader_present_ids].value)} selected
                        </span>
                        <.icon
                          name="hero-chevron-down"
                          class="size-5 text-[#5261d6] transition group-open:rotate-180"
                        />
                      </summary>

                      <div
                        id="report-filter-music-leaders-present-options"
                        class="absolute z-20 mt-2 w-full overflow-hidden rounded-xl border border-[#dfe5f3] bg-white shadow-[0_18px_45px_rgba(20,27,72,0.16)]"
                      >
                        <div class="max-h-64 overflow-y-auto p-2">
                          <label
                            :for={{label, id} <- @music_leader_options}
                            for={"report-filter-music-leader-present-#{id}"}
                            class="flex cursor-pointer items-start gap-3 rounded-lg p-3 text-sm font-bold text-[#11152b] transition hover:bg-[#f5f7ff]"
                          >
                            <input
                              id={"report-filter-music-leader-present-#{id}"}
                              type="checkbox"
                              name="report_filter[music_leader_present_ids][]"
                              value={id}
                              checked={
                                leader_selected?(@filter_form[:music_leader_present_ids].value, id)
                              }
                              class="mt-0.5 size-4 rounded border-[#c8d0e3] text-[#5261d6] focus:ring-[#5261d6]/25"
                            />
                            <span class="leading-5">{label}</span>
                          </label>

                          <p
                            :if={@music_leader_options == []}
                            class="rounded-lg border border-dashed border-[#ccd3e6] px-3 py-4 text-center text-sm font-bold text-[#8b92ad]"
                          >
                            No music leaders found.
                          </p>
                        </div>
                      </div>
                    </details>

                    <.input
                      field={@filter_form[:music_leader_present_other]}
                      type="textarea"
                      label="Type name if not listed"
                      rows="3"
                      placeholder="Enter names separated by comma or new line"
                      class="mt-3 min-h-24 w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#9ba3bd] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
                    />
                  </div>
                </div>
              </div>

              <div class="rounded-2xl border border-[#dfe5f3] bg-gradient-to-b from-white to-[#fafbff] p-4 shadow-sm sm:p-5">
                <div class="mb-5 flex items-center gap-3">
                  <span class="grid size-10 place-items-center rounded-xl bg-[#5261d6]/10 text-[#5261d6]">
                    <.icon name="hero-pencil-square" class="size-5" />
                  </span>
                  <div>
                    <h3 class="text-sm font-extrabold uppercase tracking-[0.16em] text-[#626987]">
                      Report Notes
                    </h3>
                    <p class="mt-1 text-xs font-semibold text-[#8b92ad]">
                      Type comments and announcements to print on the report.
                    </p>
                  </div>
                </div>

                <div class="grid gap-4 lg:grid-cols-2">
                  <.input
                    field={@filter_form[:comments]}
                    type="textarea"
                    label="Comments"
                    rows="4"
                    placeholder="Enter comments"
                    class="min-h-32 w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#9ba3bd] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
                  />
                  <.input
                    field={@filter_form[:announcements]}
                    type="textarea"
                    label="Announcements"
                    rows="4"
                    placeholder="Enter announcements"
                    class="min-h-32 w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#9ba3bd] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
                  />
                </div>
              </div>
            </.form>
          </section>

          <section
            id="choir-rehearsal-report"
            class="mt-7 bg-white p-4 shadow-[0_24px_70px_rgba(20,27,72,0.1)] sm:p-7 print:mx-auto print:mt-0 print:w-[180mm] print:p-0 print:text-[10px] print:shadow-none"
          >
            <div class="border border-[#11152b] bg-white px-5 py-5 text-[#11152b] print:border-black print:px-3 print:py-2">
              <div class="grid gap-4 sm:grid-cols-[1fr_auto_1fr] sm:items-center print:gap-2">
                <div class="justify-self-center sm:justify-self-start">
                  <span class="grid size-14 place-items-center overflow-hidden rounded-xl border border-[#dfe5f3] bg-white print:size-10 print:rounded-none print:border-black">
                    <img src={~p"/images/image2.png"} alt="NAC" class="h-full w-full object-cover" />
                  </span>
                </div>
                <div class="text-center">
                  <p class="text-[0.68rem] font-extrabold uppercase tracking-[0.26em] text-[#626987] print:text-black">
                    Choir Reports
                  </p>
                  <h2 class="mt-2 text-3xl font-extrabold tracking-normal print:mt-1 print:text-lg">
                    Choir Rehearsal Report
                  </h2>
                  <p class="mt-2 text-sm font-bold text-[#4b536f] print:mt-1 print:text-[10px] print:text-black">
                    {@report.program_name}
                  </p>
                </div>

                <div class="justify-self-center border border-[#dfe5f3] px-5 py-3 text-center sm:justify-self-end print:border-black print:px-3 print:py-1.5">
                  <span class="block text-[0.68rem] font-extrabold uppercase tracking-[0.18em] text-[#8b92ad] print:text-black">
                    Total Present
                  </span>
                  <span class="mt-1 block text-2xl font-extrabold text-[#11152b] print:text-base">
                    {@report.total_captured}
                  </span>
                </div>
              </div>
            </div>

            <div class="space-y-4 border-x border-b border-[#11152b] bg-white px-5 py-5 print:space-y-2 print:border-black print:px-3 print:py-2">
              <div
                :if={is_nil(@selected_program_event_id) or is_nil(@selected_practice_date)}
                id="choir-report-empty-state"
                class="border border-dashed border-[#9ca3b8] bg-white px-5 py-10 text-center print:border-black"
              >
                <.icon name="hero-calendar-days" class="mx-auto size-10 text-[#5261d6]" />
                <p class="mt-3 text-base font-extrabold text-[#11152b]">
                  Select a program event and practice date to generate the report.
                </p>
                <p class="mt-1 text-sm font-semibold text-[#727997]">
                  Only attendance and rehearsal details for that practice date will be included.
                </p>
              </div>

              <div
                :if={@selected_program_event_id && @selected_practice_date}
                class="space-y-4 print:space-y-2"
              >
                <div class="grid gap-0 border border-[#11152b] md:grid-cols-3 print:border-black">
                  <.report_field label="Date" value={@report.date} />
                  <.report_field label="Time and Duration of Rehearsal" value={@report.duration} />
                  <.report_field label="Venue" value={@report.venue} />
                </div>

                <div class="grid gap-4 print:grid-cols-[1fr_52mm] print:gap-2">
                  <div class="space-y-4 print:space-y-2">
                    <div class="border border-[#11152b] bg-white print:border-black">
                      <div class="border-b border-[#11152b] px-4 py-3 print:border-black print:px-2 print:py-1.5">
                        <div>
                          <p class="text-[0.68rem] font-extrabold uppercase tracking-[0.18em] text-[#626987] print:text-black">
                            Hymns Done
                          </p>
                          <h3 class="mt-1 text-base font-extrabold text-[#11152b] print:text-xs">
                            Rehearsal Plan
                          </h3>
                        </div>
                      </div>
                      <div class="min-h-28 bg-white p-4 text-left text-sm font-semibold leading-7 text-[#11152b] print:min-h-12 print:px-2 print:py-1.5 print:text-[10px] print:leading-4">
                        <p :for={line <- report_lines(@report.hymns_done)}>{line}</p>
                      </div>
                    </div>

                    <div class="grid gap-0 border border-[#11152b] sm:grid-cols-2 print:border-black">
                      <.report_field label="Rehearsal Conducted by" value={@report.conducted_by} />
                      <.report_field label="Assisted by" value={@report.assisted_by} />
                    </div>

                    <.report_block label="Comments" value={@report.comments} />
                    <.report_block label="Announcements" value={@report.announcements} />
                  </div>

                  <section
                    id="choir-report-attendance"
                    class="border border-[#11152b] bg-white print:border-black"
                  >
                    <div class="flex items-center justify-between gap-3 border-b border-[#11152b] px-4 py-3 print:border-black print:px-2 print:py-1.5">
                      <div class="flex items-center gap-2 print:block">
                        <span class="grid size-9 place-items-center rounded-lg bg-[#5261d6]/10 text-[#5261d6] print:hidden">
                          <.icon name="hero-users" class="size-5" />
                        </span>
                        <div>
                          <h3 class="text-base font-extrabold text-[#11152b] print:text-xs">
                            Attendance
                          </h3>
                          <p class="text-[0.68rem] font-bold uppercase tracking-[0.14em] text-[#626987] print:text-black">
                            Present members only
                          </p>
                        </div>
                      </div>
                      <span class="bg-[#f5f7ff] px-3 py-1 text-sm font-extrabold text-[#5261d6] print:border print:border-black print:bg-white print:px-2 print:py-0.5 print:text-[10px] print:text-black">
                        {@report.total_captured} present
                      </span>
                    </div>

                    <div class="overflow-hidden bg-white">
                      <table id="choir-report-voice-parts-table" class="w-full text-left text-sm">
                        <thead class="bg-[#f5f7ff] text-[0.68rem] font-extrabold uppercase tracking-wide text-[#626987] print:border-b print:border-black print:bg-white print:text-black">
                          <tr>
                            <th class="px-3 py-2 print:px-2 print:py-1">Voice</th>
                            <th class="px-3 py-2 text-right print:px-2 print:py-1">Present</th>
                          </tr>
                        </thead>
                        <tbody class="divide-y divide-[#dfe3ef] print:divide-black">
                          <tr
                            :for={{label, key} <- @voice_parts}
                            id={"choir-report-#{key}-row"}
                          >
                            <td class="px-3 py-2.5 font-extrabold text-[#11152b] print:px-2 print:py-1">
                              {label}
                            </td>
                            <td
                              id={"choir-report-#{key}-count"}
                              class="px-3 py-2.5 text-right font-extrabold text-[#5261d6] print:px-2 print:py-1 print:text-black"
                            >
                              {voice_part_count(@report.attendance_by_part, key)}
                            </td>
                          </tr>
                        </tbody>
                      </table>
                    </div>

                    <div class="border-t border-[#11152b] print:border-black">
                      <table id="choir-report-choir-groups-table" class="w-full text-left text-sm">
                        <thead class="bg-[#f5f7ff] text-[0.68rem] font-extrabold uppercase tracking-wide text-[#626987] print:border-b print:border-black print:bg-white print:text-black">
                          <tr>
                            <th class="px-3 py-2 print:px-2 print:py-1">Choir Group</th>
                            <th class="px-3 py-2 text-right print:px-2 print:py-1">Present</th>
                          </tr>
                        </thead>
                        <tbody class="divide-y divide-[#dfe3ef] print:divide-black">
                          <tr
                            :for={group <- @report.choir_group_stats}
                            id={"choir-report-group-#{group.slug}"}
                          >
                            <td class="px-3 py-2.5 font-extrabold text-[#11152b] print:px-2 print:py-1">
                              {group.name}
                            </td>
                            <td class="px-3 py-2.5 text-right font-extrabold text-[#5261d6] print:px-2 print:py-1 print:text-black">
                              {group.count}
                            </td>
                          </tr>
                          <tr :if={@report.choir_group_stats == []}>
                            <td
                              colspan="2"
                              class="px-3 py-4 text-center font-bold text-[#626987] print:px-2 print:py-2"
                            >
                              No present choir groups captured.
                            </td>
                          </tr>
                        </tbody>
                      </table>
                    </div>

                    <div class="border-t border-[#11152b] text-sm font-bold text-[#11152b] print:border-black">
                      <p class="bg-[#f5f7ff] px-4 py-3 print:bg-white print:px-2 print:py-1">
                        Total:
                        <span id="choir-report-overall-total">
                          {@report.total_captured}
                        </span>
                      </p>
                    </div>
                  </section>
                </div>

                <div class="grid gap-4 lg:grid-cols-2 print:grid-cols-2 print:gap-2">
                  <.report_block label="Apologies" value={@report.apologies} />
                  <.report_block label="Music Leaders Present" value={@report.music_leaders_present} />
                </div>

                <div class="pt-2 text-[0.68rem] font-bold text-[#626987] print:pt-0 print:text-[9px] print:text-black">
                  Prepared from Choir Reports
                </div>
              </div>
            </div>
          </section>
        </div>
      </main>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    selected_program_event_id = params |> Map.get("program_event_id") |> parse_id()
    selected_practice_date = params |> Map.get("practice_date") |> parse_date()

    {:ok,
     socket
     |> assign(:page_title, "Choir Reports")
     |> assign(:voice_parts, @voice_parts)
     |> assign(:program_event_options, program_event_options())
     |> assign(:congregation_options, congregation_options())
     |> assign(:music_leader_options, music_leader_options())
     |> assign_report(selected_program_event_id, selected_practice_date, leader_filters(params))}
  end

  @impl true
  def handle_event("select_event", %{"report_filter" => filters}, socket) do
    {:noreply,
     assign_report(
       socket,
       parse_id(Map.get(filters, "program_event_id")),
       parse_date(Map.get(filters, "practice_date")),
       leader_filters(filters)
     )}
  end

  @impl true
  def handle_event("record_pdf_report_download", _params, socket) do
    user = socket.assigns[:current_user]

    DownloadedPdfReportService.create_downloaded_pdf_report(%{
      downloaded_by_id: user.id,
      downloaded_by_name: user_name(user),
      pdf_report: "Choir Rehearsal Report",
      report_path: ~p"/choir_reports",
      date_downloaded: DateTime.utc_now() |> DateTime.truncate(:second)
    })

    {:noreply, socket}
  end

  attr :label, :string, required: true
  attr :value, :string, required: true

  defp report_field(assigns) do
    ~H"""
    <div class="border-b border-[#11152b] bg-white p-4 last:border-b-0 md:border-b-0 md:border-r md:last:border-r-0 print:border-black print:p-2">
      <p class="text-[0.68rem] font-extrabold uppercase tracking-[0.18em] text-[#626987] print:text-black">
        {@label}
      </p>
      <p class="mt-2 min-h-6 text-sm font-extrabold leading-6 text-[#11152b] print:mt-1 print:min-h-4 print:text-[10px] print:leading-4">
        {@value}
      </p>
    </div>
    """
  end

  attr :label, :string, required: true
  attr :value, :string, required: true

  defp report_block(assigns) do
    ~H"""
    <div class="border border-[#11152b] bg-white print:border-black">
      <p class="border-b border-[#11152b] px-4 py-3 text-[0.68rem] font-extrabold uppercase tracking-[0.18em] text-[#626987] print:border-black print:px-2 print:py-1.5 print:text-black">
        {@label}
      </p>
      <div class="min-h-24 bg-white px-4 py-4 text-left align-top text-sm font-semibold leading-7 text-[#11152b] print:min-h-12 print:px-2 print:py-1.5 print:text-[10px] print:leading-4">
        <p :for={line <- report_lines(@value)}>{line}</p>
      </div>
    </div>
    """
  end

  defp report_lines(value) do
    value
    |> to_string()
    |> String.split("\n")
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
    |> case do
      [] -> ["-"]
      lines -> lines
    end
  end

  defp assign_report(socket, selected_program_event_id, selected_practice_date, leader_filters) do
    report = build_report(selected_program_event_id, selected_practice_date, leader_filters)

    socket
    |> assign(:selected_program_event_id, selected_program_event_id)
    |> assign(:selected_practice_date, selected_practice_date)
    |> assign(
      :filter_form,
      to_form(
        %{
          "program_event_id" => selected_program_event_id,
          "practice_date" => date_input_value(selected_practice_date),
          "conducted_by_ids" => Enum.map(leader_filters.conducted_by_ids, &Integer.to_string/1),
          "conducted_by_other" => leader_filters.conducted_by_other,
          "assisted_by_ids" => Enum.map(leader_filters.assisted_by_ids, &Integer.to_string/1),
          "assisted_by_other" => leader_filters.assisted_by_other,
          "music_leader_present_ids" =>
            Enum.map(leader_filters.music_leader_present_ids, &Integer.to_string/1),
          "music_leader_present_other" => leader_filters.music_leader_present_other,
          "rehearsal_time_duration" => leader_filters.rehearsal_time_duration,
          "venue" => leader_filters.venue,
          "apology_view" => leader_filters.apology_view,
          "comments" => leader_filters.comments,
          "announcements" => leader_filters.announcements
        },
        as: :report_filter
      )
    )
    |> assign(:report, report)
  end

  defp build_report(nil, _practice_date, _leader_filters), do: empty_report()
  defp build_report(_program_event_id, nil, _leader_filters), do: empty_report()

  defp build_report(program_event_id, practice_date, leader_filters) do
    program_event = ProgramEventService.get_program_event!(program_event_id)
    attendance = attendance_for_program_event(program_event_id, practice_date)
    rehearsal_plans = rehearsal_plans_for_program_event(program_event_id, practice_date)

    present = Enum.filter(attendance, &(&1.attendance_status == "present"))
    missed = Enum.filter(attendance, &(&1.attendance_status == "missed"))

    %{
      program_name: "#{program_event.program_name} (#{program_event.program_code})",
      date: format_date(practice_date),
      duration: report_text(leader_filters.rehearsal_time_duration),
      venue: report_venue(leader_filters.venue),
      hymns_done: rehearsal_plan_text(rehearsal_plans),
      conducted_by:
        selected_leader_names(leader_filters.conducted_by_ids, leader_filters.conducted_by_other),
      assisted_by:
        selected_leader_names(leader_filters.assisted_by_ids, leader_filters.assisted_by_other),
      attendance_by_part: attendance_by_part(present),
      choir_group_stats: choir_group_stats(present),
      present_total: length(present),
      missed_total: length(missed),
      total_captured: length(present),
      apologies: apologies(missed, leader_filters.apology_view),
      music_leaders_present:
        selected_music_leaders_present(
          leader_filters.music_leader_present_ids,
          leader_filters.music_leader_present_other
        ),
      comments: report_comments(attendance, leader_filters.comments),
      announcements: report_announcements(leader_filters.announcements)
    }
  end

  defp empty_report do
    %{
      program_name: "No program event selected",
      date: "-",
      duration: "-",
      venue: "-",
      hymns_done: "-",
      conducted_by: "-",
      assisted_by: "-",
      attendance_by_part: %{},
      choir_group_stats: [],
      present_total: 0,
      missed_total: 0,
      total_captured: 0,
      apologies: "-",
      music_leaders_present: "-",
      comments: "-",
      announcements: "-"
    }
  end

  defp program_event_options do
    ProgramEventService.list_program_events()
    |> Enum.reject(&deleted_status?/1)
    |> Enum.map(&{"#{&1.program_name} (#{&1.program_code})", &1.id})
  end

  defp music_leader_options do
    ChoirLeader
    |> where([leader], leader.status not in ["DEL", "deleted", "Deleted"])
    |> order_by([leader], asc: leader.first_name, asc: leader.last_name)
    |> Repo.all()
    |> Enum.map(fn leader -> {"#{full_name(leader)} (#{blank(leader.position)})", leader.id} end)
  end

  defp congregation_options do
    CongregationService.list_active_congregations()
    |> Enum.map(fn congregation -> {congregation.congrgation_name, congregation.id} end)
  end

  defp attendance_for_program_event(program_event_id, practice_date) do
    AttendanceRegister
    |> join(:inner, [attendance], member in CongrgationRegister,
      on: member.id == attendance.congrgation_register_id
    )
    |> where(
      [attendance, member],
      attendance.program_event_id == ^program_event_id and
        attendance.practice_date == ^practice_date and
        attendance.status not in ["DEL", "deleted", "Deleted"] and
        member.status not in ["DEL", "deleted", "Deleted"]
    )
    |> order_by([attendance, member], asc: member.choir_category, asc: member.first_name)
    |> select([attendance, member], %{
      attendance_status: attendance.attendance_status,
      practice_date: attendance.practice_date,
      missed_reason: attendance.missed_reason,
      notes: attendance.notes,
      member_name: fragment("CONCAT(?, ' ', ?)", member.first_name, member.last_name),
      choir_category: member.choir_category,
      choir_group: member.choir_group
    })
    |> Repo.all()
  end

  defp rehearsal_plans_for_program_event(program_event_id, practice_date) do
    RehearsalPlan
    |> where([plan], plan.program_event_id == ^program_event_id and plan.date == ^practice_date)
    |> order_by([plan], asc: plan.date)
    |> Repo.all()
  end

  defp rehearsal_plan_text([]), do: "Not captured"

  defp rehearsal_plan_text(rehearsal_plans) do
    rehearsal_plans
    |> Enum.map(fn plan -> blank(plan.rehearsal_plan) end)
    |> Enum.reject(&(&1 == "-"))
    |> Enum.join("\n")
    |> case do
      "" -> "Not captured"
      hymns_done -> hymns_done
    end
  end

  defp attendance_by_part(attendance) do
    Enum.reduce(@voice_parts, %{}, fn {_label, key}, counts ->
      count =
        Enum.count(attendance, fn entry ->
          voice_part_key(entry) == key
        end)

      Map.put(counts, key, count)
    end)
  end

  defp voice_part_key(entry) do
    [Map.get(entry, :choir_group), Map.get(entry, :choir_category)]
    |> Enum.map(&voice_part_from_value/1)
    |> Enum.find(& &1)
  end

  defp voice_part_from_value(value) do
    value = normalize_text(value)

    cond do
      value in ["s", "sop"] or String.contains?(value, "soprano") -> "soprano"
      value in ["a", "alt"] or String.contains?(value, "alto") -> "alto"
      value in ["t", "ten"] or String.contains?(value, "tenor") -> "tenor"
      value in ["b"] or String.contains?(value, "bass") -> "bass"
      true -> nil
    end
  end

  defp voice_part_count(attendance_by_part, key), do: Map.get(attendance_by_part, key, 0)

  defp choir_group_stats(present) do
    present
    |> Enum.group_by(&choir_group_name/1)
    |> Enum.map(fn {group_name, records} ->
      %{name: group_name, slug: slug(group_name), count: length(records)}
    end)
    |> Enum.sort_by(&{-&1.count, normalize_text(&1.name)})
  end

  defp apologies([], _apology_view), do: "None captured"

  defp apologies(missed, "total"), do: "Total apologies: #{length(missed)}"

  defp apologies(missed, _apology_view) do
    missed
    |> Enum.map(fn attendance ->
      reason = blank(attendance.missed_reason)

      if reason == "-", do: attendance.member_name, else: "#{attendance.member_name}: #{reason}"
    end)
    |> Enum.join("\n")
  end

  defp report_comments(_attendance, comments) do
    case blank_text(comments) do
      "" -> "Not captured"
      value -> value
    end
  end

  defp report_announcements(announcements) do
    case blank_text(announcements) do
      "" -> "Not captured"
      value -> value
    end
  end

  defp report_text(value) do
    case blank_text(value) do
      "" -> "Not captured"
      text -> text
    end
  end

  defp report_venue(value) do
    case parse_id(value) do
      nil ->
        "Not captured"

      congregation_id ->
        congregation_id
        |> CongregationService.congregation_name_map()
        |> Map.get(congregation_id, "Congregation #{congregation_id}")
    end
  end

  defp selected_leader_names(leader_ids, other_names) do
    selected_names =
      leader_ids
      |> selected_leader_records()
      |> Enum.map(&full_name/1)
      |> Enum.reject(&(&1 == ""))

    (selected_names ++ manual_names(other_names))
    |> Enum.uniq()
    |> case do
      [] -> "Not captured"
      names -> Enum.join(names, ", ")
    end
  end

  defp selected_music_leaders_present(leader_ids, other_names) do
    selected_names =
      leader_ids
      |> selected_leader_records()
      |> Enum.map(fn leader -> "#{full_name(leader)} (#{blank(leader.position)})" end)

    (selected_names ++ manual_names(other_names))
    |> Enum.uniq()
    |> case do
      [] -> "None captured"
      names -> Enum.join(names, "\n")
    end
  end

  defp selected_leader_records([]), do: []

  defp selected_leader_records(leader_ids) do
    ChoirLeader
    |> where(
      [leader],
      leader.id in ^leader_ids and leader.status not in ["DEL", "deleted", "Deleted"]
    )
    |> order_by([leader], asc: leader.first_name, asc: leader.last_name)
    |> Repo.all()
  end

  defp leader_filters(params) do
    %{
      conducted_by_ids: params |> Map.get("conducted_by_ids") |> parse_ids(),
      conducted_by_other: params |> Map.get("conducted_by_other") |> blank_text(),
      assisted_by_ids: params |> Map.get("assisted_by_ids") |> parse_ids(),
      assisted_by_other: params |> Map.get("assisted_by_other") |> blank_text(),
      music_leader_present_ids: params |> Map.get("music_leader_present_ids") |> parse_ids(),
      music_leader_present_other: params |> Map.get("music_leader_present_other") |> blank_text(),
      rehearsal_time_duration: params |> Map.get("rehearsal_time_duration") |> blank_text(),
      venue: params |> Map.get("venue") |> blank_text(),
      apology_view: params |> Map.get("apology_view") |> apology_view(),
      comments: params |> Map.get("comments") |> blank_text(),
      announcements: params |> Map.get("announcements") |> blank_text()
    }
  end

  defp apology_view("total"), do: "total"
  defp apology_view(_value), do: "details"

  defp parse_ids(nil), do: []
  defp parse_ids(""), do: []

  defp parse_ids(values) when is_list(values),
    do: values |> Enum.map(&parse_id/1) |> Enum.reject(&is_nil/1)

  defp parse_ids(value), do: value |> parse_id() |> List.wrap() |> Enum.reject(&is_nil/1)

  defp leader_selected?(selected_ids, leader_id) do
    leader_id = to_string(leader_id)

    selected_ids
    |> List.wrap()
    |> Enum.map(&to_string/1)
    |> Enum.member?(leader_id)
  end

  defp selected_leader_count(selected_ids) do
    selected_ids
    |> List.wrap()
    |> Enum.reject(&(&1 in [nil, ""]))
    |> length()
  end

  defp manual_names(value) do
    value
    |> to_string()
    |> String.split([",", "\n"], trim: true)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
  end

  defp blank_text(nil), do: ""
  defp blank_text(value), do: value |> to_string() |> String.trim()

  defp parse_id(nil), do: nil
  defp parse_id(""), do: nil
  defp parse_id(value) when is_integer(value), do: value

  defp parse_id(value) do
    case Integer.parse(to_string(value)) do
      {id, ""} -> id
      _ -> nil
    end
  end

  defp parse_date(nil), do: nil
  defp parse_date(""), do: nil
  defp parse_date(%Date{} = date), do: date

  defp parse_date(value) do
    case Date.from_iso8601(to_string(value)) do
      {:ok, date} -> date
      {:error, _reason} -> nil
    end
  end

  defp date_input_value(nil), do: ""
  defp date_input_value(%Date{} = date), do: Date.to_iso8601(date)

  defp full_name(record) do
    [Map.get(record, :first_name), Map.get(record, :last_name)]
    |> Enum.map(&to_string/1)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.join(" ")
  end

  defp user_name(user) do
    [Map.get(user, :first_name), Map.get(user, :second_name)]
    |> Enum.map(&to_string/1)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.join(" ")
    |> case do
      "" -> Map.get(user, :email) || "User #{user.id}"
      name -> name
    end
  end

  defp choir_group_name(attendance) do
    [Map.get(attendance, :choir_category), Map.get(attendance, :choir_group)]
    |> Enum.map(&blank/1)
    |> Enum.reject(&(&1 == "-"))
    |> List.first()
    |> case do
      nil -> "Unassigned"
      group_name -> group_name
    end
  end

  defp slug(value) do
    value
    |> normalize_text()
    |> String.replace(~r/[^a-z0-9]+/, "-")
    |> String.trim("-")
    |> case do
      "" -> "unassigned"
      slug -> slug
    end
  end

  defp format_date(%Date{} = date), do: Calendar.strftime(date, "%d %b %Y")
  defp format_date(_date), do: "-"

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value |> to_string() |> String.trim() |> empty_to_dash()

  defp empty_to_dash(""), do: "-"
  defp empty_to_dash(value), do: value

  defp normalize_text(value) do
    value
    |> to_string()
    |> String.downcase()
    |> String.replace(~r/\s+/, " ")
    |> String.trim()
  end

  defp deleted_status?(record), do: record.status in ["DEL", "deleted", "Deleted"]
end
