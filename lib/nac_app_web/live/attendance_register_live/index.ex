defmodule NacAppWeb.AttendanceRegisterLive.Index do
  use NacAppWeb, :live_view
  require Record

  Record.defrecord(:xmlElement, Record.extract(:xmlElement, from_lib: "xmerl/include/xmerl.hrl"))
  Record.defrecord(:xmlText, Record.extract(:xmlText, from_lib: "xmerl/include/xmerl.hrl"))

  Record.defrecord(
    :xmlAttribute,
    Record.extract(:xmlAttribute, from_lib: "xmerl/include/xmerl.hrl")
  )

  alias NacApp.AttendanceRegisterService
  alias NacApp.AttendanceRegisterService.AttendanceRegister
  alias NacApp.ChoirLevelRegisterService
  alias NacApp.CongrgationRegisterService
  alias NacApp.OrchestraMemberService
  alias NacApp.ProgramEventService
  alias NacApp.SiteSettings
  alias NacApp.User
  alias NacAppWeb.UserAuth

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 200, 500, 1000, 2000, 5000, 10000]
  @default_choir_groups ["Soprano", "Alto", "Tenor", "Bass", "Instrumentalist", "Leader"]

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.record_modal
        :if={action_kind(@live_action) in [:new, :edit, :view]}
        title={@page_title}
        subtitle={modal_subtitle(action_kind(@live_action))}
        icon={modal_icon(action_kind(@live_action))}
        return_to={@attendance_path}
        wide={action_kind(@live_action) != :view}
      >
        <%= if action_kind(@live_action) == :view do %>
          <.attendance_view
            attendance={@attendance_register}
            history={@member_attendance_history}
            filter_form={@attendance_view_filter_form}
            choir_level_filter_options={@choir_level_filter_options}
            program_event_filter_options={@program_event_filter_options}
            program_event_names={@program_event_names}
            member_names={@member_names}
            audit_user_names={@audit_user_names}
          />
        <% else %>
          <.attendance_form
            form={@form}
            return_to={@attendance_path}
            member_options={@member_options}
            attendance_scope_options={@attendance_scope_options}
            program_event_options={@program_event_options}
          />
        <% end %>
      </.record_modal>

      <main
        id="attendance-register-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <h2 class="text-3xl font-extrabold tracking-normal text-[#11152b]">
              {@attendance_heading}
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
              <li class="text-[#5f6682]">Register</li>
              <li class="text-[#c5cada]">/</li>
              <li class="text-[#5f6682]">{@attendance_label}</li>
            </ol>
          </div>

          <.link
            patch={@attendance_path <> "/new"}
            class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/20"
          >
            <.icon name="hero-plus" class="size-5" /> Capture Attendance
          </.link>
        </div>

        <section
          :if={admin?(@current_user)}
          id="landing-attendance-control"
          class="mt-7 rounded-2xl border border-[#e8ebf6] bg-white p-5 shadow-[0_20px_60px_rgba(20,27,72,0.08)]"
        >
          <div class="flex flex-col gap-4 lg:flex-row lg:items-center lg:justify-between">
            <div class="max-w-2xl">
              <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                Landing page
              </p>
              <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">
                {@attendance_label} Register Attendance Button
              </h3>
              <p class="mt-2 text-sm leading-6 text-[#626987]">
                Turn this on to open public attendance from the landing page.
              </p>
            </div>

            <div class="flex flex-col gap-3 sm:flex-row sm:items-end">
              <.form
                for={@landing_attendance_scope_form}
                id="landing-attendance-scope-form"
                phx-change="change_landing_attendance_scope"
              >
                <.input
                  field={@landing_attendance_scope_form[:scope]}
                  type="select"
                  label="Attendance register"
                  options={@attendance_table_scope_options}
                  class="w-full rounded-full border border-[#e2e6f3] bg-[#f9faff] px-4 py-3 text-sm font-extrabold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10 sm:w-72"
                />
              </.form>

              <.form
                for={@landing_attendance_qr_config_form}
                id="landing-attendance-qr-config-form"
                phx-change="change_landing_attendance_qr_config"
                class="grid gap-3 sm:grid-cols-2"
              >
                <.input
                  field={@landing_attendance_qr_config_form[:program_event_id]}
                  type="select"
                  label="QR program"
                  prompt="Select program"
                  options={@program_event_options}
                  class="w-full rounded-full border border-[#e2e6f3] bg-[#f9faff] px-4 py-3 text-sm font-extrabold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10 sm:w-64"
                />
                <.input
                  field={@landing_attendance_qr_config_form[:practice_date]}
                  type="date"
                  label="QR date"
                  class="w-full rounded-full border border-[#e2e6f3] bg-[#f9faff] px-4 py-3 text-sm font-extrabold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10 sm:w-44"
                />
              </.form>

              <button
                id="landing-attendance-toggle"
                type="button"
                phx-click="toggle_landing_attendance_button"
                phx-value-scope={@landing_attendance_scope}
                phx-value-enabled={if(@landing_attendance_button_enabled, do: "false", else: "true")}
                class={[
                  "inline-flex items-center justify-center gap-3 rounded-full px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 focus:outline-none focus:ring-4",
                  @landing_attendance_button_enabled &&
                    "bg-[#159a50] hover:bg-[#118243] focus:ring-[#159a50]/20",
                  !@landing_attendance_button_enabled &&
                    "bg-[#5261d6] hover:bg-[#3d49b2] focus:ring-[#5261d6]/20"
                ]}
              >
                <.icon
                  name={
                    if(@landing_attendance_button_enabled, do: "hero-eye", else: "hero-eye-slash")
                  }
                  class="size-5"
                />
                {if(@landing_attendance_button_enabled, do: "On: Visible", else: "Off: Hidden")}
              </button>

              <button
                id="landing-attendance-qr-code-toggle"
                type="button"
                phx-click="toggle_landing_attendance_qr_code"
                phx-value-enabled={if(@landing_attendance_qr_code_enabled, do: "false", else: "true")}
                class={[
                  "inline-flex items-center justify-center gap-3 rounded-full px-5 py-3 text-sm font-extrabold shadow-[0_14px_28px_rgba(20,27,72,0.12)] transition hover:-translate-y-0.5 focus:outline-none focus:ring-4",
                  @landing_attendance_qr_code_enabled &&
                    "bg-[#ff9818] text-white hover:bg-[#ea8508] focus:ring-[#ff9818]/20",
                  !@landing_attendance_qr_code_enabled &&
                    "border border-[#dce3ef] bg-white text-[#5261d6] hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] focus:ring-[#5261d6]/10"
                ]}
              >
                <.icon name="hero-qr-code" class="size-5" />
                {if(@landing_attendance_qr_code_enabled,
                  do: "QR Code: Visible",
                  else: "QR Code: Hidden"
                )}
              </button>
            </div>
          </div>

          <div
            :if={@landing_attendance_qr_code_enabled and @landing_attendance_qr_configured}
            class="mt-5 flex justify-end"
          >
            <button
              id="admin-landing-attendance-qr-code-button"
              type="button"
              phx-click="open_landing_attendance_qr_modal"
              class="inline-flex items-center justify-center gap-2 rounded-full bg-[#11152b] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(17,21,43,0.18)] transition hover:-translate-y-0.5 hover:bg-[#252b52] focus:outline-none focus:ring-4 focus:ring-[#11152b]/15"
            >
              <.icon name="hero-printer" class="size-5" /> Print QR Code
            </button>
          </div>
        </section>

        <div
          :if={@landing_attendance_qr_modal_open}
          id="admin-landing-attendance-qr-modal"
          class="fixed inset-0 z-50 grid place-items-center bg-[#11152b]/55 px-4 py-6 backdrop-blur-sm"
          role="dialog"
          aria-modal="true"
          aria-label="Attendance QR code"
        >
          <button
            id="admin-landing-attendance-qr-modal-backdrop"
            type="button"
            phx-click="close_landing_attendance_qr_modal"
            class="absolute inset-0 cursor-default"
            aria-label="Close QR code popup"
          >
          </button>

          <section class="relative z-10 rounded-xl border border-[#dfe5f3] bg-white p-5 shadow-[0_30px_90px_rgba(17,21,43,0.24)]">
            <button
              id="admin-landing-attendance-qr-modal-close"
              type="button"
              phx-click="close_landing_attendance_qr_modal"
              class="absolute right-3 top-3 grid size-9 place-items-center rounded-full border border-[#e2e6f3] bg-white text-[#626987] transition hover:-translate-y-0.5 hover:border-[#5261d6]/30 hover:text-[#11152b] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/10"
              aria-label="Close QR code popup"
            >
              <.icon name="hero-x-mark" class="size-5" />
            </button>

            <div
              id="admin-landing-attendance-qr-code"
              class="landing-attendance-qr-print grid place-items-center rounded-lg border border-[#dfe5f3] bg-white p-4"
            >
              <p class="sr-only">Scan this QR code to open attendance registration.</p>
              <p id="admin-landing-attendance-qr-code-url" class="sr-only">
                {@landing_attendance_qr_url}
              </p>
              <img
                id="admin-landing-attendance-qr-code-image"
                src={@landing_attendance_qr_code_uri}
                alt="Attendance register QR code"
                class="ticket-barcode-image size-56 bg-white object-contain sm:size-64"
              />
            </div>

            <div class="mt-4 flex justify-center">
              <button
                id="admin-landing-attendance-qr-code-print"
                type="button"
                data-print-target="admin-landing-attendance-qr-code"
                class="inline-flex items-center justify-center gap-2 rounded-full bg-[#11152b] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(17,21,43,0.18)] transition hover:-translate-y-0.5 hover:bg-[#252b52] focus:outline-none focus:ring-4 focus:ring-[#11152b]/15"
              >
                <.icon name="hero-printer" class="size-5" /> Print QR Code
              </button>
            </div>
          </section>
        </div>

        <section class="mt-7 rounded-2xl border border-[#e8ebf6] bg-white p-5 shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
          <div class="flex flex-col gap-5 xl:flex-row xl:items-center xl:justify-between">
            <div>
              <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                Bulk upload
              </p>
              <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">
                Upload Attendance File
              </h3>
              <p class="mt-2 text-sm font-semibold text-[#727997]">
                Select the program event that every attendance row in the uploaded file belongs to.
              </p>
            </div>

            <.form
              for={@attendance_upload_form}
              id="attendance-upload-form"
              phx-change="validate_upload"
              phx-submit="upload_attendance"
              class="flex flex-col gap-3 sm:flex-row sm:items-center"
            >
              <.input
                field={@attendance_upload_form[:program_event_id]}
                type="select"
                label="Program event"
                prompt="Select program event"
                options={@program_event_options}
                required
                class="w-full rounded-lg border border-[#dce3ef] bg-[#f9faff] px-3.5 py-3 text-sm font-semibold text-[#11152b] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15 sm:w-72"
              />
              <.live_file_input
                upload={@uploads.attendance_file}
                class="block w-full rounded-lg border border-[#dce3ef] bg-[#f9faff] px-3.5 py-3 text-sm font-semibold text-[#11152b] file:mr-4 file:rounded-full file:border-0 file:bg-[#5261d6] file:px-4 file:py-2 file:text-sm file:font-extrabold file:text-white hover:file:bg-[#3d49b2] sm:w-96"
              />
              <button
                type="submit"
                class="inline-flex items-center justify-center gap-2 rounded-lg bg-[#ff9818] px-5 py-3 text-sm font-extrabold text-white shadow-[0_12px_26px_rgba(255,152,24,0.24)] transition hover:-translate-y-0.5 hover:bg-[#ea8508]"
              >
                <.icon name="hero-arrow-up-tray" class="size-5" /> Upload
              </button>
            </.form>
          </div>

          <div
            :if={@uploads.attendance_file.entries != []}
            id="attendance-upload-entries"
            class="mt-4 grid gap-2"
          >
            <div
              :for={entry <- @uploads.attendance_file.entries}
              class="flex items-center justify-between gap-3 rounded-xl border border-[#edf0f7] bg-[#fcfdff] px-4 py-3 text-sm font-bold text-[#626987]"
            >
              <span>{entry.client_name}</span>
              <button
                type="button"
                phx-click="cancel-upload"
                phx-value-ref={entry.ref}
                class="text-red-600 transition hover:text-red-700"
              >
                <.icon name="hero-x-mark" class="size-5" />
              </button>
            </div>
          </div>
        </section>

        <section class="mt-7 overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
          <div class="flex flex-col gap-4 border-b border-[#eef0f7] px-5 py-5 xl:flex-row xl:items-center xl:justify-between">
            <div>
              <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                Trace log
              </p>
              <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">
                {@table_heading}
              </h3>
            </div>

            <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
              <.form
                for={@filter_form}
                id="attendance-search-form"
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
                  placeholder="Search members, dates, or reasons..."
                  class="w-full rounded-full border border-[#e2e6f3] bg-[#f9faff] py-3 pl-12 pr-4 text-sm font-semibold text-[#151936] outline-none transition placeholder:text-[#9aa0b8] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10 sm:w-96"
                />
              </.form>

              <div class="flex items-center gap-2 rounded-full bg-[#f5f6fb] px-4 py-3 text-sm font-bold text-[#727997]">
                <.icon name="hero-clipboard-document-check" class="size-5 text-[#5261d6]" />
                {@total_count} members
              </div>
            </div>
          </div>

          <.form
            for={@attendance_filter_form}
            id="attendance-table-filters-form"
            phx-change="filter_attendance_table"
            class="grid gap-3 border-t border-[#eef0f7] px-5 py-5 sm:grid-cols-2 lg:grid-cols-4 xl:grid-cols-8"
          >
            <.input
              field={@attendance_filter_form[:status]}
              type="select"
              label="Attendance"
              options={[{"All", "all"}, {"Attended", "present"}, {"Missed", "missed"}]}
              class="w-full rounded-lg border border-[#e2e6f3] bg-[#f9faff] px-3.5 py-3 text-sm font-semibold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
            />
            <.input
              field={@attendance_filter_form[:program_event_id]}
              type="select"
              label="Program event"
              options={[{"All programs", "all"} | @program_event_filter_options]}
              class="w-full rounded-lg border border-[#e2e6f3] bg-[#f9faff] px-3.5 py-3 text-sm font-semibold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
            />
            <.input
              field={@attendance_filter_form[:from_date]}
              type="date"
              label="From date"
              class="w-full rounded-lg border border-[#e2e6f3] bg-[#f9faff] px-3.5 py-3 text-sm font-semibold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
            />
            <.input
              field={@attendance_filter_form[:to_date]}
              type="date"
              label="To date"
              class="w-full rounded-lg border border-[#e2e6f3] bg-[#f9faff] px-3.5 py-3 text-sm font-semibold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
            />
            <.input
              field={@attendance_filter_form[:min_rate]}
              type="select"
              label="Minimum rate"
              options={[
                {"Any", "any"},
                {"20% and above", "20"},
                {"30% and above", "30"},
                {"50% and above", "50"},
                {"75% and above", "75"},
                {"100%", "100"}
              ]}
              class="w-full rounded-lg border border-[#e2e6f3] bg-[#f9faff] px-3.5 py-3 text-sm font-semibold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
            />
            <.input
              field={@attendance_filter_form[:member_number]}
              type="text"
              label="Member number"
              autocomplete="off"
              placeholder="e.g. 123142"
              class="w-full rounded-lg border border-[#e2e6f3] bg-[#f9faff] px-3.5 py-3 text-sm font-semibold text-[#151936] outline-none transition placeholder:text-[#9aa0b8] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
            />
            <.input
              field={@attendance_filter_form[:scope]}
              type="select"
              label="Register scope"
              options={@attendance_table_scope_options}
              class="w-full rounded-lg border border-[#e2e6f3] bg-[#f9faff] px-3.5 py-3 text-sm font-semibold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
            />
            <.input
              field={@attendance_filter_form[:choir_group]}
              type="select"
              label="Choir group"
              options={@choir_group_filter_options}
              class="w-full rounded-lg border border-[#e2e6f3] bg-[#f9faff] px-3.5 py-3 text-sm font-semibold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
            />
            <button
              id="attendance-clear-filters"
              type="button"
              phx-click="clear_attendance_filters"
              class="mt-6 inline-flex items-center justify-center gap-2 rounded-lg border border-[#dde2ef] bg-white px-4 py-3 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff]"
            >
              <.icon name="hero-x-mark" class="size-5" /> Clear Filters
            </button>
          </.form>

          <div class="max-w-full overflow-x-auto">
            <table class="w-full min-w-[90rem] text-left text-sm">
              <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                <tr>
                  <th class="px-5 py-4">Member No.</th>
                  <th class="px-5 py-4">Member</th>
                  <th class="px-5 py-4">Choir Group</th>
                  <th class="px-5 py-4">Register Scope</th>
                  <th class="px-5 py-4">Program Event</th>
                  <th class="px-5 py-4">Practices</th>
                  <th class="px-5 py-4">Attended</th>
                  <th class="px-5 py-4">Missed</th>
                  <th class="px-5 py-4">Last Practice</th>
                  <th class="px-5 py-4">Last Attendance</th>
                  <th class="px-5 py-4">Last Captured By</th>
                  <th class="px-5 py-4">Action</th>
                </tr>
              </thead>
              <tbody id="attendance-registers" phx-update="stream" class="divide-y divide-[#eef0f7]">
                <tr id="attendance-registers-empty" class="hidden only:table-row">
                  <td colspan="12" class="px-5 py-12 text-center text-sm font-bold text-[#8b92ad]">
                    No attendance records found.
                  </td>
                </tr>
                <tr
                  :for={{id, attendance} <- @streams.attendance_registers}
                  id={id}
                  data-member-id={attendance.congrgation_register_id}
                  data-program-event-id={attendance.program_event_id}
                >
                  <td class="px-5 py-4 font-semibold text-[#626987]">
                    {member_number(@member_numbers, attendance.congrgation_register_id)}
                  </td>
                  <td class="px-5 py-4 font-extrabold text-[#151936]">
                    {member_name(@member_names, attendance.congrgation_register_id)}
                  </td>
                  <td class="px-5 py-4 font-semibold text-[#626987]">
                    {member_registered_choir_group(
                      @member_registered_choir_groups,
                      attendance.congrgation_register_id
                    )}
                  </td>
                  <td class="px-5 py-4 font-semibold text-[#626987]">
                    {attendance_scope_label(
                      @choir_level_names,
                      @member_choir_group_names,
                      attendance
                    )}
                  </td>
                  <td class="px-5 py-4 font-semibold text-[#626987]">
                    {program_event_name(@program_event_names, attendance.program_event_id)}
                  </td>
                  <td
                    id={"attendance-total-#{attendance.congrgation_register_id}-#{attendance.program_event_id}"}
                    class="px-5 py-4 font-semibold text-[#626987]"
                  >
                    {member_summary_value(
                      @member_attendance_summaries,
                      attendance.congrgation_register_id,
                      attendance.program_event_id,
                      :total
                    )}
                  </td>
                  <td
                    id={"attendance-present-#{attendance.congrgation_register_id}-#{attendance.program_event_id}"}
                    class="px-5 py-4 font-semibold text-[#159a50]"
                  >
                    {member_summary_value(
                      @member_attendance_summaries,
                      attendance.congrgation_register_id,
                      attendance.program_event_id,
                      :present
                    )}
                  </td>
                  <td
                    id={"attendance-missed-#{attendance.congrgation_register_id}-#{attendance.program_event_id}"}
                    class="px-5 py-4 font-semibold text-[#d88400]"
                  >
                    {member_summary_value(
                      @member_attendance_summaries,
                      attendance.congrgation_register_id,
                      attendance.program_event_id,
                      :missed
                    )}
                  </td>
                  <td class="px-5 py-4 font-semibold text-[#626987]">
                    {format_date(attendance.practice_date)}
                  </td>
                  <td class="px-5 py-4">
                    <span class={[
                      "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                      present?(attendance) && "bg-[#eafaf0] text-[#159a50]",
                      missed?(attendance) && "bg-[#fff7e8] text-[#d88400]",
                      no_attendance?(attendance) && "bg-[#eef1f7] text-[#727997]"
                    ]}>
                      {attendance_label(attendance.attendance_status)}
                    </span>
                  </td>
                  <td class="px-5 py-4 font-semibold text-[#626987]">
                    {audit_name(@audit_user_names, attendance.created_by)}
                  </td>
                  <td class="px-5 py-4">
                    <%= if persisted_attendance?(attendance) do %>
                      <details class="relative">
                        <summary class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white shadow-[0_10px_20px_rgba(82,97,214,0.2)] transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden">
                          Options <.icon name="hero-chevron-down" class="size-4" />
                        </summary>
                        <div class="absolute right-0 z-20 mt-2 w-40 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                          <.link
                            patch={"#{@attendance_path}/#{attendance.id}/view"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-eye" class="size-4" /> View
                          </.link>
                          <.link
                            patch={"#{@attendance_path}/#{attendance.id}/edit"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-pencil-square" class="size-4" /> Edit Last
                          </.link>
                        </div>
                      </details>
                    <% else %>
                      <span class="inline-flex rounded-full bg-[#eef1f7] px-4 py-2 text-xs font-extrabold text-[#727997]">
                        No record
                      </span>
                    <% end %>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>

          <div class="flex flex-col gap-4 border-t border-[#eef0f7] px-5 py-4 sm:flex-row sm:items-center sm:justify-between">
            <p class="text-sm font-bold text-[#727997]">Showing page {@page} of {@total_pages}</p>
            <.form
              for={@per_page_form}
              id="attendance-register-per-page-form"
              phx-change="per_page"
              class="flex items-center gap-2"
            >
              <label for="attendance-register-per-page" class="text-sm font-bold text-[#727997]">
                Rows
              </label>
              <select
                id="attendance-register-per-page"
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
                id="attendance-prev-page"
                type="button"
                phx-click="page"
                phx-value-page={@page - 1}
                disabled={@page <= 1}
                class="inline-flex items-center gap-2 rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
              >
                <.icon name="hero-chevron-left" class="size-4" /> Previous
              </button>
              <button
                id="attendance-next-page"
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
        </section>
      </main>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Practice Attendance Register")
     |> assign_attendance_scope(:all)
     |> assign(:attendance_register, nil)
     |> assign(:member_attendance_history, [])
     |> assign(:member_attendance_summaries, %{})
     |> assign_attendance_view_filter_form(default_attendance_view_filters())
     |> assign(:form, nil)
     |> assign(:member_options, member_options())
     |> assign(:program_event_options, program_event_options())
     |> assign(:program_event_filter_options, program_event_filter_options())
     |> assign(:program_event_names, %{})
     |> assign_attendance_upload_form(%{"program_event_id" => default_program_event_id()})
     |> assign(:attendance_table_scope_options, attendance_table_scope_options())
     |> assign(:choir_group_filter_options, choir_group_filter_options())
     |> assign(:choir_level_filter_options, choir_level_filter_options())
     |> assign(:member_names, %{})
     |> assign(:member_numbers, %{})
     |> assign(:audit_user_names, %{})
     |> assign(:search, "")
     |> assign(:attendance_filters, default_attendance_filters())
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> allow_upload(:attendance_file,
       accept: ~w(.xlsx),
       max_entries: 1,
       max_file_size: 5_000_000
     )
     |> load_attendance()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    scope = attendance_scope(socket.assigns.live_action)

    {:noreply,
     socket
     |> assign_attendance_scope(scope)
     |> apply_action(action_kind(socket.assigns.live_action), params)
     |> load_attendance()}
  end

  defp apply_action(socket, :new, _params) do
    user_id = UserAuth.current_user_id(socket)

    attendance = %AttendanceRegister{
      program_event_id: default_program_event_id(),
      practice_date: Date.utc_today(),
      attendance_status: "present",
      register_scope: default_form_scope(socket.assigns.attendance_scope),
      status: "A",
      created_by: user_id,
      updated_by: user_id
    }

    socket
    |> assign(:page_title, "Capture #{socket.assigns.attendance_label} Attendance")
    |> assign(:attendance_register, attendance)
    |> assign(:form, to_form(AttendanceRegisterService.change_attendance_register(attendance)))
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    attendance = AttendanceRegisterService.get_attendance_register!(id)

    socket
    |> assign(:page_title, "Edit #{socket.assigns.attendance_label} Attendance")
    |> assign(:attendance_register, attendance)
    |> merge_member_names([attendance])
    |> merge_audit_user_names([attendance])
    |> assign(:form, to_form(AttendanceRegisterService.change_attendance_register(attendance)))
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    attendance = AttendanceRegisterService.get_attendance_register!(id)
    filters = default_attendance_view_filters(attendance.program_event_id)
    history = member_attendance_history(attendance.congrgation_register_id, filters)

    socket
    |> assign(:page_title, "View #{socket.assigns.attendance_label} Attendance")
    |> assign(:attendance_register, attendance)
    |> assign(:member_attendance_history, history)
    |> assign_attendance_view_filter_form(filters)
    |> merge_member_names(history)
    |> merge_audit_user_names(history)
    |> assign(:program_event_names, program_event_name_map([attendance | history]))
    |> assign(:form, nil)
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, socket.assigns.attendance_heading)
    |> assign(:attendance_register, nil)
    |> assign(:member_attendance_history, [])
    |> assign_attendance_view_filter_form(default_attendance_view_filters())
    |> assign(:form, nil)
  end

  @impl true
  def handle_event("validate", %{"attendance_register" => params}, socket) do
    changeset =
      AttendanceRegisterService.change_attendance_register(
        socket.assigns.attendance_register,
        params
      )

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"attendance_register" => params}, socket) do
    save_attendance(socket, action_kind(socket.assigns.live_action), params)
  end

  @impl true
  def handle_event("validate_upload", %{"attendance_upload" => params}, socket) do
    {:noreply, assign_attendance_upload_form(socket, params)}
  end

  def handle_event("validate_upload", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("cancel-upload", %{"ref" => ref}, socket) do
    {:noreply, cancel_upload(socket, :attendance_file, ref)}
  end

  @impl true
  def handle_event("upload_attendance", %{"attendance_upload" => params}, socket) do
    user_id = UserAuth.current_user_id(socket)
    program_event_id = params |> Map.get("program_event_id") |> normalize_integer()

    case ProgramEventService.get_active_program_event(program_event_id) do
      nil ->
        {:noreply,
         socket
         |> assign_attendance_upload_form(params)
         |> put_flash(:error, "Select an active program event before uploading attendance.")}

      program_event ->
        results =
          consume_uploaded_entries(socket, :attendance_file, fn %{path: path}, _entry ->
            {:ok, import_attendance_xlsx(path, program_event, user_id)}
          end)

        summary = summarize_upload_results(List.flatten(results))

        socket =
          cond do
            summary.imported > 0 and summary.failed == 0 ->
              put_flash(
                socket,
                :info,
                "#{program_event.program_name} attendance uploaded: #{summary.imported} records saved."
              )

            summary.imported > 0 ->
              put_flash(
                socket,
                :info,
                "#{program_event.program_name} attendance uploaded: #{summary.imported} saved, #{summary.failed} skipped."
              )

            true ->
              put_flash(
                socket,
                :error,
                "Attendance file upload failed. Check the Excel rows and try again."
              )
          end

        {:noreply, load_attendance(socket)}
    end
  end

  def handle_event("upload_attendance", _params, socket) do
    {:noreply,
     put_flash(socket, :error, "Select an active program event before uploading attendance.")}
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    {:ok, _} =
      AttendanceRegisterService.soft_delete_attendance_register(
        id,
        UserAuth.current_user_id(socket)
      )

    {:noreply,
     socket
     |> put_flash(:info, "Attendance trace deleted successfully")
     |> load_attendance()}
  end

  @impl true
  def handle_event("toggle_landing_attendance_button", params, socket) do
    if admin?(socket.assigns.current_user) do
      enabled = Map.get(params, "enabled")
      scope = normalize_landing_attendance_scope(Map.get(params, "scope"))

      {:ok, _setting} =
        SiteSettings.set_landing_attendance_button_enabled(
          enabled,
          UserAuth.current_user_id(socket),
          scope
        )

      enabled? = SiteSettings.landing_attendance_button_enabled?(scope)

      {:noreply,
       socket
       |> assign_landing_attendance_scope(scope)
       |> assign(:landing_attendance_button_enabled, enabled?)
       |> put_flash(
         :info,
         "#{landing_attendance_label(scope)} landing attendance #{if(enabled?, do: "enabled", else: "disabled")}."
       )}
    else
      {:noreply, put_flash(socket, :error, "Only administrators can update this setting.")}
    end
  end

  @impl true
  def handle_event("toggle_landing_attendance_qr_code", %{"enabled" => enabled}, socket) do
    if admin?(socket.assigns.current_user) do
      scope = normalize_landing_attendance_scope(socket.assigns.landing_attendance_scope)

      if enabled in ["true", true, "on", "1", 1] and not landing_attendance_qr_configured?() do
        {:noreply,
         put_flash(socket, :error, "Select a QR program and QR date before showing the QR code.")}
      else
        {:ok, _setting} =
          SiteSettings.set_landing_attendance_qr_code_enabled(
            enabled,
            UserAuth.current_user_id(socket)
          )

        enabled? = SiteSettings.landing_attendance_qr_code_enabled?()
        attendance_enabled? = SiteSettings.landing_attendance_button_enabled?(scope)

        {:noreply,
         socket
         |> assign_landing_attendance_scope(scope)
         |> assign(:landing_attendance_button_enabled, attendance_enabled?)
         |> assign_landing_attendance_qr_config_form()
         |> assign(:landing_attendance_qr_code_enabled, enabled?)
         |> assign(:landing_attendance_qr_modal_open, false)
         |> put_flash(
           :info,
           "Landing attendance QR code #{if(enabled?, do: "enabled", else: "disabled")}."
         )}
      end
    else
      {:noreply, put_flash(socket, :error, "Only administrators can update this setting.")}
    end
  end

  @impl true
  def handle_event("open_landing_attendance_qr_modal", _params, socket) do
    if admin?(socket.assigns.current_user) and socket.assigns.landing_attendance_qr_code_enabled and
         socket.assigns.landing_attendance_qr_configured do
      {:noreply, assign(socket, :landing_attendance_qr_modal_open, true)}
    else
      {:noreply, put_flash(socket, :error, "Enable and configure the QR code before printing.")}
    end
  end

  @impl true
  def handle_event("close_landing_attendance_qr_modal", _params, socket) do
    {:noreply, assign(socket, :landing_attendance_qr_modal_open, false)}
  end

  @impl true
  def handle_event(
        "change_landing_attendance_qr_config",
        %{"landing_attendance_qr" => params},
        socket
      ) do
    if admin?(socket.assigns.current_user) do
      if blank?(Map.get(params, "program_event_id")) or blank?(Map.get(params, "practice_date")) do
        {:noreply,
         assign(
           socket,
           :landing_attendance_qr_config_form,
           to_form(params, as: :landing_attendance_qr)
         )}
      else
        case SiteSettings.set_landing_attendance_qr_config(
               params,
               UserAuth.current_user_id(socket)
             ) do
          {:ok, _settings} ->
            {:noreply, assign_landing_attendance_qr_config_form(socket)}

          {:error, _reason} ->
            {:noreply,
             socket
             |> assign(
               :landing_attendance_qr_config_form,
               to_form(params, as: :landing_attendance_qr)
             )
             |> put_flash(:error, "Select a valid QR program and QR date.")}
        end
      end
    else
      {:noreply, put_flash(socket, :error, "Only administrators can update this setting.")}
    end
  end

  @impl true
  def handle_event(
        "change_landing_attendance_scope",
        %{"landing_attendance" => %{"scope" => scope}},
        socket
      ) do
    scope = normalize_landing_attendance_scope(scope)

    {:noreply, assign_landing_attendance_scope(socket, scope)}
  end

  @impl true
  def handle_event("search", %{"filter" => %{"q" => search}}, socket) do
    {:noreply,
     socket
     |> assign(:search, search)
     |> assign(:page, 1)
     |> load_attendance()}
  end

  @impl true
  def handle_event("filter_attendance_table", %{"attendance_filters" => filters}, socket) do
    {:noreply,
     socket
     |> assign(:attendance_filters, scoped_attendance_filters(socket, filters))
     |> assign(:page, 1)
     |> load_attendance()}
  end

  @impl true
  def handle_event(
        "filter_attendance_view",
        %{"attendance_view_filters" => filters},
        %{assigns: %{attendance_register: %AttendanceRegister{} = attendance}} = socket
      ) do
    filters = normalize_attendance_view_filters(filters)
    history = member_attendance_history(attendance.congrgation_register_id, filters)

    {:noreply,
     socket
     |> assign(:member_attendance_history, history)
     |> assign_attendance_view_filter_form(filters)
     |> merge_member_names(history)
     |> merge_audit_user_names(history)}
  end

  @impl true
  def handle_event("filter_attendance_view", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("clear_attendance_filters", _params, socket) do
    {:noreply,
     socket
     |> assign(:attendance_filters, scoped_attendance_filters(socket, %{}))
     |> assign(:page, 1)
     |> load_attendance()}
  end

  @impl true
  def handle_event("page", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(:page, parse_page(page))
     |> load_attendance()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_attendance()}
  end

  def handle_event("per_page", %{"per_page" => per_page}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_attendance()}
  end

  defp save_attendance(socket, :new, params) do
    user_id = UserAuth.current_user_id(socket)

    params =
      params
      |> UserAuth.put_current_user_audit_attrs(socket, :create)
      |> Map.put("updated_by", user_id)
      |> Map.put_new("status", "A")

    case attendance_attrs_for_scope(params) do
      {:ok, :batch, attrs_list} ->
        save_batch_attendance(socket, attrs_list)

      {:error, message} ->
        changeset =
          socket.assigns.attendance_register
          |> AttendanceRegisterService.change_attendance_register(params)
          |> Map.put(:action, :validate)

        {:noreply,
         socket
         |> put_flash(:error, message)
         |> assign(form: to_form(changeset))}
    end
  end

  defp save_attendance(socket, :edit, params) do
    params =
      params
      |> UserAuth.put_current_user_audit_attrs(socket, :update)
      |> put_choir_mode_from_scope()

    case AttendanceRegisterService.update_attendance_register(
           socket.assigns.attendance_register,
           params
         ) do
      {:ok, _attendance} ->
        {:noreply,
         socket
         |> put_flash(:info, "Attendance updated successfully")
         |> load_attendance()
         |> push_patch(to: socket.assigns.attendance_path)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_batch_attendance(socket, attrs_list) do
    case AttendanceRegisterService.upsert_attendance_registers(attrs_list) do
      {:ok, attendance_records} ->
        {:noreply,
         socket
         |> put_flash(
           :info,
           "#{length(attendance_records)} attendance records captured successfully"
         )
         |> load_attendance()
         |> push_patch(to: socket.assigns.attendance_path)}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp attendance_attrs_for_scope(params) do
    scope = Map.get(params, "register_scope")

    member_number =
      params |> Map.get("member_number", "") |> normalize_member_number_filter_value()

    if member_number == "" do
      attendance_attrs_for_scope_without_member_number(params, scope)
    else
      attendance_attrs_for_member_number(params, member_number, scope)
    end
  end

  defp attendance_attrs_for_scope_without_member_number(params, scope) do
    case scope do
      scope when scope in [nil, "", "member"] ->
        {:error, "Select the choir group before capturing attendance."}

      "missing:" <> _group ->
        {:error, "Configure the choir group before capturing attendance."}

      "all" ->
        params
        |> put_scope_attrs("all", nil)
        |> scoped_attendance_attrs(list_visible_practice_members())

      "choir_level:" <> choir_level_id ->
        params
        |> put_scope_attrs("choir_level:#{choir_level_id}", choir_level_id)
        |> scoped_attendance_attrs(
          CongrgationRegisterService.list_visible_congrgationregisters_by_choir_level(
            choir_level_id
          )
        )

      _scope ->
        {:error, "Select a valid register scope."}
    end
  end

  defp attendance_attrs_for_member_number(params, member_number, scope) do
    case visible_practice_member_by_number(member_number) do
      nil ->
        {:error, "No choir or orchestra member found with member number #{member_number}."}

      member ->
        params =
          params
          |> Map.drop(["member_number"])
          |> put_member_attendance_scope_attrs(scope, member)
          |> Map.put("congrgation_register_id", attendance_member_id(member))
          |> put_member_congregation_attrs(member)

        {:ok, :batch, [params]}
    end
  end

  defp put_member_attendance_scope_attrs(params, "choir_level:" <> choir_level_id, member) do
    choir_level_id = normalize_integer(choir_level_id)

    if choir_member?(member) and choir_level_id in choir_level_ids(member) do
      put_scope_attrs(params, "choir_level:#{choir_level_id}", choir_level_id)
    else
      put_scope_attrs(params, "member", nil)
    end
  end

  defp put_member_attendance_scope_attrs(params, _scope, _member) do
    put_scope_attrs(params, "member", nil)
  end

  defp scoped_attendance_attrs(_params, []),
    do: {:error, "No choir members found for this scope."}

  defp scoped_attendance_attrs(params, members) do
    attrs_list =
      Enum.map(members, fn member ->
        params
        |> Map.drop(["congrgation_register_id"])
        |> Map.put("congrgation_register_id", attendance_member_id(member))
        |> put_member_congregation_attrs(member)
      end)

    {:ok, :batch, attrs_list}
  end

  defp put_scope_attrs(params, scope, choir_level_id) do
    params
    |> Map.put("register_scope", scope)
    |> Map.put("choir_mode", choir_mode_from_scope(scope))
    |> Map.put("choir_level_id", choir_level_id)
    |> Map.put("region_id", nil)
    |> Map.put("area_id", nil)
    |> Map.put("district_id", nil)
    |> put_scope_group_id(choir_level_id)
  end

  defp put_choir_mode_from_scope(params) do
    scope = Map.get(params, "register_scope") || Map.get(params, :register_scope)
    choir_mode = choir_mode_from_scope(scope)

    if Enum.all?(Map.keys(params), &is_binary/1) do
      Map.put(params, "choir_mode", choir_mode)
    else
      Map.put(params, :choir_mode, choir_mode)
    end
  end

  defp choir_mode_from_scope("all"), do: "all"
  defp choir_mode_from_scope("member"), do: "member"
  defp choir_mode_from_scope(nil), do: "member"
  defp choir_mode_from_scope(""), do: "member"

  defp choir_mode_from_scope("choir_level:" <> choir_level_id) do
    choir_mode_from_choir_level_id(choir_level_id)
  end

  defp choir_mode_from_scope(_scope), do: "member"

  defp choir_mode_from_choir_level_id(choir_level_id) do
    choir_level_id = normalize_integer(choir_level_id)

    [choir_level_id]
    |> ChoirLevelRegisterService.choir_level_name_map()
    |> Map.get(choir_level_id, "")
    |> normalize_group_name()
    |> cond_choir_mode()
  end

  defp cond_choir_mode(level_name) do
    cond do
      String.contains?(level_name, "region") -> "region"
      String.contains?(level_name, "congregation") -> "congregation"
      String.contains?(level_name, "district") -> "district"
      String.contains?(level_name, "area") -> "area"
      true -> "member"
    end
  end

  defp put_scope_group_id(params, nil), do: params

  defp put_scope_group_id(params, choir_level_id) do
    case choir_level_scope_field(choir_level_id) do
      "region_id" -> Map.put(params, "region_id", choir_level_id)
      "area_id" -> Map.put(params, "area_id", choir_level_id)
      "district_id" -> Map.put(params, "district_id", choir_level_id)
      _field -> params
    end
  end

  defp put_member_congregation_attrs(params, member) do
    Map.put(params, "congregation_id", member.congregation_id)
  end

  defp list_visible_practice_members do
    CongrgationRegisterService.list_visible_congrgationregisters() ++
      visible_orchestra_attendance_members()
  end

  defp visible_practice_member_by_number(member_number) do
    CongrgationRegisterService.get_visible_congrgation_register_by_member_number(member_number) ||
      OrchestraMemberService.get_visible_orchestra_member_by_man_number(member_number)
  end

  defp visible_orchestra_attendance_members do
    OrchestraMemberService.list_visible_orchestra_members()
    |> Enum.map(&orchestra_attendance_member/1)
  end

  defp orchestra_attendance_member(member) do
    %{
      id: orchestra_attendance_member_id(member.id),
      member_number: member.man_number,
      member_name: member.member_name,
      choir_group: "Orchestra",
      congregation_id: member.congregation_id,
      source: :orchestra
    }
  end

  defp attendance_member_id(%{source: :orchestra, id: id}), do: id

  defp attendance_member_id(%OrchestraMemberService.OrchestraMember{id: id}),
    do: orchestra_attendance_member_id(id)

  defp attendance_member_id(member), do: member.id

  defp orchestra_attendance_member_id(nil), do: nil
  defp orchestra_attendance_member_id(id), do: -abs(normalize_integer(id))

  defp orchestra_attendance_id?(id) when is_integer(id), do: id < 0
  defp orchestra_attendance_id?(_id), do: false

  defp orchestra_source_id(id) when is_integer(id), do: abs(id)

  defp choir_member?(%{source: :orchestra}), do: false
  defp choir_member?(%OrchestraMemberService.OrchestraMember{}), do: false
  defp choir_member?(_member), do: true

  defp primary_choir_level_id(member) do
    choir_level_ids = choir_level_ids(member)
    choir_level_names = ChoirLevelRegisterService.choir_level_name_map(choir_level_ids)

    choir_level_ids
    |> Enum.map(fn choir_level_id ->
      {choir_level_id, choir_level_names |> Map.get(choir_level_id, "") |> choir_group_rank()}
    end)
    |> Enum.reject(fn {_choir_level_id, rank} -> is_nil(rank) end)
    |> Enum.sort_by(fn {_choir_level_id, rank} -> rank end)
    |> case do
      [{choir_level_id, _rank} | _levels] -> choir_level_id
      [] -> nil
    end
  end

  defp choir_level_ids(member) do
    ids =
      case Map.get(member, :choir_level_ids) do
        nil -> Map.get(member, :choir_level_id)
        "" -> Map.get(member, :choir_level_id)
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
    |> Enum.map(&normalize_integer/1)
    |> Enum.reject(&is_nil/1)
    |> Enum.uniq()
  end

  defp choir_level_scope_field(choir_level_id) do
    choir_level_id = normalize_integer(choir_level_id)

    [choir_level_id]
    |> ChoirLevelRegisterService.choir_level_name_map()
    |> Map.get(choir_level_id, "")
    |> normalize_group_name()
    |> cond_scope_field()
  end

  defp cond_scope_field(level_name) do
    cond do
      String.contains?(level_name, "region") -> "region_id"
      String.contains?(level_name, "district") -> "district_id"
      String.contains?(level_name, "area") -> "area_id"
      true -> nil
    end
  end

  defp normalize_integer(value) when is_integer(value), do: value

  defp normalize_integer(value) do
    case Integer.parse(to_string(value)) do
      {integer, ""} -> integer
      _ -> nil
    end
  end

  defp program_event_options do
    ProgramEventService.list_active_program_events()
    |> Enum.map(&{"#{&1.program_code} - #{&1.program_name}", &1.id})
  end

  defp program_event_filter_options do
    ProgramEventService.list_program_events()
    |> Enum.reject(&(&1.status == "DEL"))
    |> Enum.map(&{"#{&1.program_code} - #{&1.program_name}", &1.id})
  end

  defp assign_attendance_upload_form(socket, params) do
    assign(socket, :attendance_upload_form, to_form(params, as: :attendance_upload))
  end

  defp default_program_event_id do
    case ProgramEventService.list_active_program_events() do
      [program_event | _events] -> program_event.id
      [] -> nil
    end
  end

  defp program_event_name_map(attendance) do
    attendance
    |> Enum.map(& &1.program_event_id)
    |> ProgramEventService.program_event_name_map()
  end

  defp program_event_name(_program_event_names, nil), do: "-"

  defp program_event_name(program_event_names, program_event_id) do
    Map.get(program_event_names, program_event_id, "Program Event #{program_event_id}")
  end

  defp normalize_program_event_filter(value) do
    case normalize_integer(value) do
      nil -> "all"
      program_event_id -> Integer.to_string(program_event_id)
    end
  end

  defp normalize_group_name(value) do
    value
    |> to_string()
    |> String.downcase()
    |> String.replace(~r/\s+/, " ")
    |> String.trim()
  end

  attr :form, :any, required: true
  attr :return_to, :string, required: true
  attr :member_options, :list, required: true
  attr :attendance_scope_options, :list, required: true
  attr :program_event_options, :list, required: true

  defp attendance_form(assigns) do
    ~H"""
    <.form
      for={@form}
      id="attendance-register-form"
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
        <.input
          field={@form[:program_event_id]}
          type="select"
          label="Program event"
          prompt="Select program event"
          options={@program_event_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:register_scope]}
          type="select"
          label="Choir group"
          options={@attendance_scope_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:member_number]}
          type="text"
          label="Member number"
          placeholder="e.g. 123142"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:practice_date]}
          type="date"
          label="Practice date"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#159a50] focus:ring-4 focus:ring-[#159a50]/15"
        />
        <.input
          field={@form[:attendance_status]}
          type="select"
          label="Attendance"
          options={[{"Attended", "present"}, {"Missed", "missed"}]}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#ff9818] focus:ring-4 focus:ring-[#ff9818]/15"
        />
        <.input
          field={@form[:missed_reason]}
          type="text"
          label="Reason if missed"
          placeholder="e.g. Sick, work, school, family commitment"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#ff9818] focus:ring-4 focus:ring-[#ff9818]/15"
        />
        <div class="sm:col-span-2">
          <.input
            field={@form[:notes]}
            type="textarea"
            label="Notes"
            placeholder="Optional trace notes..."
            class="min-h-28 w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
          />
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
          <.icon name="hero-check" class="size-5" /> Save Attendance
        </.button>
      </footer>
    </.form>
    """
  end

  attr :attendance, :any, required: true
  attr :history, :list, required: true
  attr :filter_form, :any, required: true
  attr :choir_level_filter_options, :list, required: true
  attr :program_event_filter_options, :list, required: true
  attr :program_event_names, :map, required: true
  attr :member_names, :map, required: true
  attr :audit_user_names, :map, required: true

  defp attendance_view(assigns) do
    ~H"""
    <div class="space-y-5">
      <div class="grid gap-4 sm:grid-cols-4">
        <.detail
          label="Program Event"
          value={program_event_name(@program_event_names, @attendance.program_event_id)}
        />
        <.detail
          label="Choir Member"
          value={member_name(@member_names, @attendance.congrgation_register_id)}
        />
        <.detail label="Total Practices" value={length(@history)} />
        <.detail label="Days Attended" value={attendance_count(@history, "present")} />
        <.detail label="Days Missed" value={attendance_count(@history, "missed")} />
      </div>

      <div class="overflow-hidden rounded-xl border border-[#edf0f7]">
        <div class="flex flex-col gap-3 border-b border-[#edf0f7] bg-[#fcfdff] px-4 py-3 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#8b92ad]">
              Individual Attendance Trace
            </p>
          </div>

          <.form
            for={@filter_form}
            id="attendance-view-filter-form"
            phx-change="filter_attendance_view"
            class="grid w-full gap-3 sm:w-auto sm:grid-cols-2"
          >
            <.input
              field={@filter_form[:program_event_id]}
              type="select"
              label="Program event"
              options={[{"All programs", "all"} | @program_event_filter_options]}
              class="w-full rounded-lg border border-[#e2e6f3] bg-white px-3.5 py-3 text-sm font-semibold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
            />
            <.input
              field={@filter_form[:scope]}
              type="select"
              label="Choir level"
              options={@choir_level_filter_options}
              class="w-full rounded-lg border border-[#e2e6f3] bg-white px-3.5 py-3 text-sm font-semibold text-[#151936] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
            />
          </.form>
        </div>

        <div class="max-h-[24rem] overflow-auto">
          <table class="w-full min-w-[42rem] text-left text-sm">
            <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
              <tr>
                <th class="px-4 py-3">Program Event</th>
                <th class="px-4 py-3">Practice Date</th>
                <th class="px-4 py-3">Attendance</th>
                <th class="px-4 py-3">Missed Reason</th>
                <th class="px-4 py-3">Notes</th>
                <th class="px-4 py-3">Captured By</th>
              </tr>
            </thead>
            <tbody class="divide-y divide-[#eef0f7]">
              <tr :if={@history == []}>
                <td colspan="6" class="px-4 py-8 text-center text-sm font-bold text-[#8b92ad]">
                  No attendance records found for this member.
                </td>
              </tr>
              <tr :for={entry <- @history}>
                <td class="px-4 py-3 font-semibold text-[#626987]">
                  {program_event_name(@program_event_names, entry.program_event_id)}
                </td>
                <td class="px-4 py-3 font-semibold text-[#626987]">
                  {format_date(entry.practice_date)}
                </td>
                <td class="px-4 py-3">
                  <span class={[
                    "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                    present?(entry) && "bg-[#eafaf0] text-[#159a50]",
                    !present?(entry) && "bg-[#fff7e8] text-[#d88400]"
                  ]}>
                    {attendance_label(entry.attendance_status)}
                  </span>
                </td>
                <td class="px-4 py-3 font-semibold text-[#626987]">
                  {blank(entry.missed_reason)}
                </td>
                <td class="px-4 py-3 font-semibold text-[#626987]">
                  {blank(entry.notes)}
                </td>
                <td class="px-4 py-3 font-semibold text-[#626987]">
                  {audit_name(@audit_user_names, entry.created_by)}
                </td>
              </tr>
            </tbody>
          </table>
        </div>
      </div>
    </div>
    """
  end

  attr :label, :string, required: true
  attr :value, :any, required: true

  defp detail(assigns) do
    ~H"""
    <div class="rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4">
      <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#8b92ad]">{@label}</p>
      <p class="mt-2 whitespace-pre-line text-sm font-extrabold text-[#11152b]">{blank(@value)}</p>
    </div>
    """
  end

  defp blank?(value), do: value |> to_string() |> String.trim() == ""

  defp assign_attendance_scope(socket, scope) do
    landing_scope =
      SiteSettings.active_landing_attendance_scope() ||
        landing_attendance_scope_value(scope)

    socket
    |> assign(:attendance_scope, scope)
    |> assign(:attendance_path, attendance_path(scope))
    |> assign(:attendance_label, attendance_register_label(scope))
    |> assign(:attendance_heading, attendance_heading(scope))
    |> assign(:table_heading, attendance_table_heading(scope))
    |> assign(:attendance_scope_options, attendance_scope_options(scope))
    |> assign_landing_attendance_scope(landing_scope)
  end

  defp assign_landing_attendance_scope(socket, scope) do
    scope = normalize_landing_attendance_scope(scope)

    socket
    |> assign(:landing_attendance_scope, scope)
    |> assign(
      :landing_attendance_scope_form,
      to_form(%{"scope" => scope}, as: :landing_attendance)
    )
    |> assign(
      :landing_attendance_button_enabled,
      SiteSettings.landing_attendance_button_enabled?(scope)
    )
    |> assign(
      :landing_attendance_qr_code_enabled,
      SiteSettings.landing_attendance_qr_code_enabled?()
    )
    |> assign(:landing_attendance_qr_code_uri, ~p"/qr_attendance/code.svg")
    |> assign(:landing_attendance_qr_url, url(~p"/qr_attendance"))
    |> assign(:landing_attendance_qr_configured, landing_attendance_qr_configured?())
    |> assign(:landing_attendance_qr_modal_open, false)
    |> assign_landing_attendance_qr_config_form()
  end

  defp assign_landing_attendance_qr_config_form(socket) do
    params = %{
      "program_event_id" =>
        SiteSettings.landing_attendance_qr_program_event_id()
        |> then(fn id -> if(is_nil(id), do: "", else: Integer.to_string(id)) end),
      "practice_date" =>
        SiteSettings.landing_attendance_qr_practice_date()
        |> then(fn date -> if(is_nil(date), do: "", else: Date.to_iso8601(date)) end)
    }

    assign(
      socket,
      :landing_attendance_qr_config_form,
      to_form(params, as: :landing_attendance_qr)
    )
    |> assign(:landing_attendance_qr_configured, landing_attendance_qr_configured?())
  end

  defp landing_attendance_qr_configured? do
    not is_nil(SiteSettings.landing_attendance_qr_program_event_id()) and
      not is_nil(SiteSettings.landing_attendance_qr_practice_date())
  end

  defp attendance_scope(action) when action in [:region, :region_new, :region_edit, :region_view],
    do: :region

  defp attendance_scope(action) when action in [:area, :area_new, :area_edit, :area_view],
    do: :area

  defp attendance_scope(action)
       when action in [:district, :district_new, :district_edit, :district_view],
       do: :district

  defp attendance_scope(action)
       when action in [:congregation, :congregation_new, :congregation_edit, :congregation_view],
       do: :congregation

  defp attendance_scope(_action), do: :all

  defp action_kind(action)
       when action in [:new, :region_new, :area_new, :district_new, :congregation_new],
       do: :new

  defp action_kind(action)
       when action in [:edit, :region_edit, :area_edit, :district_edit, :congregation_edit],
       do: :edit

  defp action_kind(action)
       when action in [:view, :region_view, :area_view, :district_view, :congregation_view],
       do: :view

  defp action_kind(_action), do: :index

  defp attendance_path(:region), do: ~p"/attendance_register"
  defp attendance_path(:area), do: ~p"/attendance_register"
  defp attendance_path(:district), do: ~p"/attendance_register"
  defp attendance_path(:congregation), do: ~p"/attendance_register"
  defp attendance_path(:all), do: ~p"/attendance_register"

  defp attendance_register_label(:region), do: "Region"
  defp attendance_register_label(:area), do: "Apostle Area"
  defp attendance_register_label(:district), do: "District"
  defp attendance_register_label(:congregation), do: "Congregation"
  defp attendance_register_label(:all), do: "Attendance"

  defp attendance_heading(:all), do: "Practice Attendance Register"
  defp attendance_heading(scope), do: "#{attendance_register_label(scope)} Choir Attendance"

  defp attendance_table_heading(:all), do: "Member Attendance Register"

  defp attendance_table_heading(scope),
    do: "#{attendance_register_label(scope)} Attendance Register"

  defp scoped_attendance_filters(socket, filters) do
    filters = normalize_attendance_filters(filters)

    case socket.assigns[:attendance_scope] || :all do
      :all ->
        filters

      scope ->
        Map.put(filters, "scope", attendance_scope_filter(scope))
        |> Map.put("mode", to_string(scope))
    end
  end

  defp attendance_scope_filter(scope) do
    scope
    |> attendance_group_label()
    |> choir_group_scope_value()
  end

  defp landing_attendance_scope_value(:all), do: "all"
  defp landing_attendance_scope_value(scope), do: attendance_scope_filter(scope)

  defp normalize_landing_attendance_scope(nil), do: "all"

  defp normalize_landing_attendance_scope("choir_level:" <> choir_level_id) do
    case Integer.parse(choir_level_id) do
      {_id, ""} -> "choir_level:#{choir_level_id}"
      _invalid -> "all"
    end
  end

  defp normalize_landing_attendance_scope("all"), do: "all"
  defp normalize_landing_attendance_scope(_scope), do: "all"

  defp landing_attendance_label("all"), do: "All choir groups"

  defp landing_attendance_label("choir_level:" <> choir_level_id) do
    choir_level_id
    |> normalize_integer()
    |> then(fn id ->
      ChoirLevelRegisterService.choir_level_name_map([id])
      |> Map.get(id, "Selected register")
      |> choir_group_label()
    end)
  end

  defp landing_attendance_label(_scope), do: "Attendance"

  defp attendance_group_label(:region), do: "region"
  defp attendance_group_label(:area), do: "area"
  defp attendance_group_label(:district), do: "district"
  defp attendance_group_label(:congregation), do: "congregation"

  defp choir_group_scope_value(group_name) do
    group_name = normalize_group_name(group_name)

    ChoirLevelRegisterService.list_active_choirlevels()
    |> Enum.find(fn level ->
      level.level_name
      |> normalize_group_name()
      |> String.contains?(group_name)
    end)
    |> case do
      nil -> "missing:#{group_name}"
      level -> "choir_level:#{level.id}"
    end
  end

  defp load_attendance(socket) do
    all_attendance = AttendanceRegisterService.list_visible_attendance_registers()
    attendance_filters = scoped_attendance_filters(socket, socket.assigns.attendance_filters)
    scope_members = attendance_scope_members(attendance_filters)
    member_names = scoped_member_name_map(all_attendance, scope_members)
    member_numbers = scoped_member_number_map(all_attendance, scope_members)

    member_registered_choir_groups =
      scoped_member_registered_choir_group_map(all_attendance, scope_members)

    filtered_records =
      all_attendance
      |> apply_attendance_filters(attendance_filters)
      |> filter_by_attendance_scope_members(scope_members)
      |> deduplicate_attendance_records()

    member_summaries = member_attendance_summaries(filtered_records)

    register_rows =
      filtered_records
      |> attendance_table_rows(attendance_filters, scope_members)
      |> deduplicate_attendance_rows(member_numbers)
      |> filter_by_member_number(member_numbers, attendance_filters)
      |> filter_by_choir_group(member_registered_choir_groups, attendance_filters)
      |> filter_attendance(socket.assigns.search, member_names, member_numbers)
      |> filter_by_min_attendance_rate(member_summaries, attendance_filters)

    total_count = length(register_rows)
    total_pages = total_pages(total_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    page_attendance =
      register_rows
      |> Enum.drop((page - 1) * socket.assigns.per_page)
      |> Enum.take(socket.assigns.per_page)

    choir_level_names = choir_level_name_map(page_attendance)
    member_choir_group_names = member_choir_group_name_map(page_attendance)

    socket
    |> assign(:filter_form, to_form(%{"q" => socket.assigns.search}, as: :filter))
    |> assign(
      :attendance_filter_form,
      to_form(attendance_filters, as: :attendance_filters)
    )
    |> assign(:total_count, total_count)
    |> assign(:total_pages, total_pages)
    |> assign(:page, page)
    |> assign(
      :per_page_form,
      to_form(%{"value" => Integer.to_string(socket.assigns.per_page)}, as: :per_page)
    )
    |> assign(:attendance_filters, attendance_filters)
    |> assign(:member_names, member_names)
    |> assign(:member_numbers, member_numbers)
    |> assign(:choir_level_names, choir_level_names)
    |> assign(:member_choir_group_names, member_choir_group_names)
    |> assign(:member_registered_choir_groups, member_registered_choir_groups)
    |> assign(:member_attendance_summaries, member_summaries)
    |> assign(:program_event_names, program_event_name_map(all_attendance))
    |> assign(:audit_user_names, audit_user_names(page_attendance))
    |> stream(:attendance_registers, page_attendance, reset: true)
  end

  defp apply_attendance_filters(attendance, filters) do
    filters = normalize_attendance_filters(filters)
    from_date = parse_filter_date(filters["from_date"])
    to_date = parse_filter_date(filters["to_date"])

    attendance
    |> filter_by_program_event(filters["program_event_id"])
    |> filter_by_choir_mode(filters)
    |> filter_by_attendance_status(filters["status"])
    |> filter_from_date(from_date)
    |> filter_to_date(to_date)
  end

  defp filter_by_choir_mode(attendance, filters) do
    case attendance_filter_choir_mode(filters) do
      "all" ->
        attendance

      "member" ->
        attendance

      choir_mode ->
        Enum.filter(attendance, &(&1.choir_mode == choir_mode))
    end
  end

  defp filter_by_program_event(attendance, "all"), do: attendance
  defp filter_by_program_event(attendance, nil), do: attendance
  defp filter_by_program_event(attendance, ""), do: attendance

  defp filter_by_program_event(attendance, program_event_id) do
    program_event_id = normalize_integer(program_event_id)
    Enum.filter(attendance, &(&1.program_event_id == program_event_id))
  end

  defp attendance_filter_choir_mode(%{"mode" => mode})
       when mode in ["region", "area", "district", "congregation"] do
    mode
  end

  defp attendance_filter_choir_mode(filters), do: choir_mode_from_scope(filters["scope"])

  defp filter_by_attendance_status(attendance, status) when status in ["present", "missed"] do
    Enum.filter(attendance, &(&1.attendance_status == status))
  end

  defp filter_by_attendance_status(attendance, _status), do: attendance

  defp filter_from_date(attendance, nil), do: attendance

  defp filter_from_date(attendance, %Date{} = from_date) do
    Enum.filter(attendance, fn entry ->
      is_nil(entry.practice_date) or Date.compare(entry.practice_date, from_date) != :lt
    end)
  end

  defp filter_to_date(attendance, nil), do: attendance

  defp filter_to_date(attendance, %Date{} = to_date) do
    Enum.filter(attendance, fn entry ->
      is_nil(entry.practice_date) or Date.compare(entry.practice_date, to_date) != :gt
    end)
  end

  defp filter_by_min_attendance_rate(rows, summaries, filters) do
    case parse_min_attendance_rate(filters["min_rate"]) do
      nil ->
        rows

      min_rate ->
        Enum.filter(rows, fn row ->
          summary = Map.get(summaries, attendance_summary_key(row), %{})
          total = Map.get(summary, :total, 0)
          present = Map.get(summary, :present, 0)

          total > 0 and present / total * 100 >= min_rate
        end)
    end
  end

  defp filter_by_member_number(rows, member_numbers, filters) do
    member_number = normalize_member_number_filter_value(filters["member_number"])

    if member_number == "" do
      rows
    else
      Enum.filter(rows, fn row ->
        row_member_number =
          member_numbers
          |> member_number(row.congrgation_register_id)
          |> to_string()
          |> String.trim()

        String.contains?(row_member_number, member_number)
      end)
    end
  end

  defp filter_by_choir_group(rows, member_choir_groups, filters) do
    choir_group = normalize_choir_group_filter_value(filters["choir_group"])

    if choir_group == "all" do
      rows
    else
      normalized_choir_group = normalize_group_name(choir_group)

      Enum.filter(rows, fn row ->
        member_choir_groups
        |> Map.get(row.congrgation_register_id, "")
        |> normalize_group_name()
        |> Kernel.==(normalized_choir_group)
      end)
    end
  end

  defp default_attendance_view_filters(program_event_id \\ nil) do
    %{
      "scope" => "all",
      "program_event_id" =>
        if(program_event_id, do: Integer.to_string(program_event_id), else: "all")
    }
  end

  defp normalize_attendance_view_filters(filters) do
    filters = filters || %{}

    default_attendance_view_filters()
    |> Map.merge(%{
      "scope" => normalize_scope_filter_value(Map.get(filters, "scope")),
      "program_event_id" => normalize_program_event_filter(Map.get(filters, "program_event_id"))
    })
  end

  defp assign_attendance_view_filter_form(socket, filters) do
    assign(
      socket,
      :attendance_view_filter_form,
      to_form(normalize_attendance_view_filters(filters), as: :attendance_view_filters)
    )
  end

  defp default_attendance_filters do
    %{
      "status" => "all",
      "program_event_id" => "all",
      "from_date" => "",
      "to_date" => "",
      "min_rate" => "any",
      "member_number" => "",
      "choir_group" => "all",
      "scope" => "all",
      "mode" => "all"
    }
  end

  defp normalize_attendance_filters(filters) do
    filters = filters || %{}

    default_attendance_filters()
    |> Map.merge(%{
      "status" =>
        normalize_filter_value(Map.get(filters, "status"), ["all", "present", "missed"], "all"),
      "program_event_id" => normalize_program_event_filter(Map.get(filters, "program_event_id")),
      "from_date" => normalize_date_filter_value(Map.get(filters, "from_date")),
      "to_date" => normalize_date_filter_value(Map.get(filters, "to_date")),
      "min_rate" =>
        normalize_filter_value(
          Map.get(filters, "min_rate"),
          ["any", "20", "30", "50", "75", "100"],
          "any"
        ),
      "member_number" => normalize_member_number_filter_value(Map.get(filters, "member_number")),
      "choir_group" => normalize_choir_group_filter_value(Map.get(filters, "choir_group")),
      "scope" => normalize_scope_filter_value(Map.get(filters, "scope")),
      "mode" => normalize_choir_mode_filter_value(Map.get(filters, "mode"))
    })
  end

  defp normalize_member_number_filter_value(value) do
    value
    |> to_string()
    |> String.trim()
  end

  defp normalize_choir_mode_filter_value(value) do
    normalize_filter_value(
      value,
      ["all", "member", "region", "area", "district", "congregation"],
      "all"
    )
  end

  defp normalize_choir_group_filter_value(value) do
    value
    |> to_string()
    |> String.trim()
    |> case do
      "" -> "all"
      value -> value
    end
  end

  defp attendance_scope_members(filters) do
    case normalize_scope_filter_value(filters["scope"]) do
      "choir_level:" <> choir_level_id ->
        CongrgationRegisterService.list_visible_congrgationregisters_by_choir_level(
          choir_level_id
        )

      "missing:" <> _group_name ->
        []

      _scope ->
        nil
    end
  end

  defp filter_by_attendance_scope_members(attendance, nil), do: attendance

  defp filter_by_attendance_scope_members(attendance, members) do
    member_ids =
      members
      |> Enum.map(& &1.id)
      |> MapSet.new()

    Enum.filter(attendance, &MapSet.member?(member_ids, &1.congrgation_register_id))
  end

  defp deduplicate_attendance_records(attendance) do
    attendance
    |> Enum.group_by(&attendance_record_key/1)
    |> Enum.map(fn {_key, records} ->
      Enum.max_by(records, &attendance_sort_key/1)
    end)
  end

  defp attendance_record_key(attendance) do
    {
      attendance.congrgation_register_id,
      attendance.practice_date,
      attendance.choir_mode,
      attendance.choir_level_id,
      attendance.program_event_id
    }
  end

  defp normalize_scope_filter_value("choir_level:" <> choir_level_id) do
    case Integer.parse(choir_level_id) do
      {_id, ""} -> "choir_level:#{choir_level_id}"
      _invalid -> "all"
    end
  end

  defp normalize_scope_filter_value("missing:" <> group_name), do: "missing:#{group_name}"

  defp normalize_scope_filter_value(value) do
    value = to_string(value || "all")

    if value == "all", do: "all", else: "all"
  end

  defp normalize_filter_value(value, allowed_values, default) do
    value = to_string(value || default)

    if value in allowed_values, do: value, else: default
  end

  defp normalize_date_filter_value(value) do
    value
    |> to_string()
    |> String.trim()
  end

  defp parse_filter_date(""), do: nil
  defp parse_filter_date(nil), do: nil

  defp parse_filter_date(value) do
    case Date.from_iso8601(to_string(value)) do
      {:ok, date} -> date
      {:error, _reason} -> nil
    end
  end

  defp parse_min_attendance_rate("any"), do: nil
  defp parse_min_attendance_rate(nil), do: nil

  defp parse_min_attendance_rate(value) do
    case Integer.parse(to_string(value)) do
      {rate, ""} -> rate
      _ -> nil
    end
  end

  defp latest_attendance_by_member_and_program(attendance) do
    attendance
    |> Enum.group_by(&attendance_summary_key/1)
    |> Enum.map(fn {_member_program, records} ->
      Enum.max_by(records, &attendance_sort_key/1)
    end)
    |> Enum.sort_by(&(&1.practice_date || ~D[1970-01-01]), {:desc, Date})
  end

  defp attendance_table_rows(attendance, _filters, nil),
    do: latest_attendance_by_member_and_program(attendance)

  defp attendance_table_rows(attendance, filters, members) do
    latest_by_member =
      attendance
      |> latest_attendance_by_member_and_program()
      |> Enum.group_by(& &1.congrgation_register_id)

    members
    |> Enum.sort_by(&choir_member_name/1)
    |> Enum.flat_map(fn member ->
      case Map.get(latest_by_member, member.id, []) do
        [] -> [attendance_placeholder(member, filters)]
        rows -> rows
      end
    end)
  end

  defp deduplicate_attendance_rows(rows, member_numbers) do
    rows
    |> Enum.group_by(&attendance_row_key(&1, member_numbers))
    |> Enum.map(fn {_key, rows} ->
      Enum.max_by(rows, &attendance_sort_key/1)
    end)
    |> Enum.sort_by(&(&1.practice_date || ~D[1970-01-01]), {:desc, Date})
  end

  defp attendance_row_key(attendance, member_numbers) do
    member_key =
      case member_number(member_numbers, attendance.congrgation_register_id) do
        "-" -> {:member_id, attendance.congrgation_register_id}
        "" -> {:member_id, attendance.congrgation_register_id}
        member_number -> {:member_number, member_number}
      end

    {member_key, attendance.program_event_id}
  end

  defp attendance_summary_key(attendance) do
    {attendance.congrgation_register_id, attendance.program_event_id}
  end

  defp attendance_summary_key(member_id, program_event_id) do
    {member_id, program_event_id}
  end

  defp member_attendance_summaries(attendance) do
    attendance
    |> Enum.group_by(&attendance_summary_key/1)
    |> Map.new(fn {member_program, records} ->
      summary = %{
        total: length(records),
        present: attendance_count(records, "present"),
        missed: attendance_count(records, "missed")
      }

      {member_program, summary}
    end)
  end

  defp attendance_placeholder(member, filters) do
    scope = normalize_scope_filter_value(filters["scope"])
    choir_level_id = scope_choir_level_id(scope)

    attendance = %AttendanceRegister{
      id: "member-#{member.id}",
      congrgation_register_id: member.id,
      practice_date: nil,
      attendance_status: nil,
      missed_reason: nil,
      notes: nil,
      register_scope: scope,
      choir_mode: choir_mode_from_scope(scope),
      choir_level_id: choir_level_id,
      congregation_id: member.congregation_id,
      created_by: nil,
      updated_by: nil,
      status: "A"
    }

    case choir_level_scope_field(choir_level_id) do
      "region_id" -> %{attendance | region_id: choir_level_id}
      "area_id" -> %{attendance | area_id: choir_level_id}
      "district_id" -> %{attendance | district_id: choir_level_id}
      _field -> attendance
    end
  end

  defp scope_choir_level_id("choir_level:" <> choir_level_id),
    do: normalize_integer(choir_level_id)

  defp scope_choir_level_id(_scope), do: nil

  defp attendance_sort_key(attendance) do
    {
      date_sort_value(attendance.practice_date),
      datetime_sort_value(attendance.inserted_at)
    }
  end

  defp date_sort_value(%Date{} = date), do: Date.to_gregorian_days(date)
  defp date_sort_value(_date), do: 0

  defp datetime_sort_value(%DateTime{} = datetime), do: DateTime.to_unix(datetime)
  defp datetime_sort_value(_datetime), do: 0

  defp filter_attendance(attendance, search, member_names, member_numbers) do
    search = search |> to_string() |> String.trim() |> String.downcase()

    if search == "" do
      attendance
    else
      Enum.filter(attendance, fn entry ->
        [
          member_name(member_names, entry.congrgation_register_id),
          member_number(member_numbers, entry.congrgation_register_id),
          entry.practice_date,
          entry.attendance_status,
          entry.missed_reason,
          entry.notes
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

  defp member_attendance_history(member_id, filters) do
    filters = normalize_attendance_view_filters(filters)

    AttendanceRegisterService.list_visible_attendance_registers()
    |> Enum.filter(&(&1.congrgation_register_id == member_id))
    |> apply_attendance_view_filters(filters)
    |> Enum.sort_by(&(&1.practice_date || ~D[1970-01-01]), {:desc, Date})
  end

  defp apply_attendance_view_filters(history, filters) do
    history
    |> filter_by_program_event(filters["program_event_id"])
    |> filter_attendance_view_scope(filters["scope"])
  end

  defp filter_attendance_view_scope(history, "all"), do: history

  defp filter_attendance_view_scope(history, "choir_level:" <> choir_level_id) do
    choir_level_id = normalize_integer(choir_level_id)
    Enum.filter(history, &(&1.choir_level_id == choir_level_id))
  end

  defp filter_attendance_view_scope(_history, "missing:" <> _group_name), do: []
  defp filter_attendance_view_scope(history, _scope), do: history

  defp import_attendance_xlsx(path, program_event, user_id) do
    members_by_number =
      CongrgationRegisterService.list_congrgationregisters()
      |> Map.new(fn member -> {normalize_key(member.member_number), member} end)

    with {:ok, rows} <- xlsx_rows(path) do
      case Enum.reject(rows, &(&1 == [])) do
        [] ->
          [{:error, "empty file"}]

        [header | rows] ->
          headers = Enum.map(header, &normalize_header/1)

          rows
          |> Enum.with_index(2)
          |> Enum.map(fn {row, line_number} ->
            row
            |> row_to_map(headers)
            |> import_attendance_row(line_number, members_by_number, program_event, user_id)
          end)
      end
    else
      {:error, reason} -> [{:error, reason}]
    end
  end

  defp import_attendance_row(row, line_number, members_by_number, program_event, user_id) do
    with {:ok, member} <- member_from_row(row, members_by_number),
         {:ok, practice_date} <- date_from_row(row),
         {:ok, attendance_status} <- attendance_status_from_row(row),
         {:ok, missed_reason} <- missed_reason_from_row(row, attendance_status) do
      attrs = %{
        "congrgation_register_id" => member.id,
        "program_event_id" => program_event.id,
        "practice_date" => practice_date,
        "attendance_status" => attendance_status,
        "missed_reason" => missed_reason,
        "notes" => Map.get(row, "notes"),
        "created_by" => user_id,
        "updated_by" => user_id,
        "status" => "A"
      }

      case AttendanceRegisterService.upsert_attendance_register(attrs) do
        {:ok, _attendance} -> :ok
        {:error, _changeset} -> {:error, "line #{line_number}: could not save attendance"}
      end
    else
      {:error, reason} -> {:error, "line #{line_number}: #{reason}"}
    end
  end

  defp xlsx_rows(path) do
    with {:ok, files} <- :zip.extract(String.to_charlist(path), [:memory]),
         {:ok, sheet_xml} <- xlsx_file(files, "xl/worksheets/sheet1.xml"),
         {:ok, sheet_doc} <- parse_xlsx_xml(sheet_xml) do
      shared_strings = xlsx_shared_strings(files)

      rows =
        ~c"//row"
        |> :xmerl_xpath.string(sheet_doc)
        |> Enum.map(&xlsx_row_values(&1, shared_strings))

      {:ok, rows}
    else
      _error ->
        {:error, "invalid Excel file"}
    end
  end

  defp row_to_map(values, headers) do
    headers
    |> Enum.zip(values)
    |> Map.new(fn {header, value} -> {header, String.trim(value || "")} end)
  end

  defp xlsx_file(files, path) do
    Enum.find_value(files, {:error, :not_found}, fn {file_path, content} ->
      if to_string(file_path) == path, do: {:ok, content}
    end)
  end

  defp parse_xlsx_xml(xml) do
    xml =
      xml
      |> sanitize_xlsx_xml()
      |> String.replace(~r/\sxmlns(:[A-Za-z0-9_]+)?="[^"]*"/, "")

    try do
      {doc, _rest} = :xmerl_scan.string(String.to_charlist(xml), quiet: true)

      {:ok, doc}
    catch
      :exit, _reason -> {:error, :invalid_xml}
    end
  rescue
    _error ->
      {:error, :invalid_xml}
  end

  defp sanitize_xlsx_xml(xml) when is_binary(xml) do
    xml
    |> decode_xml_binary()
    |> String.replace(<<0xFEFF::utf8>>, "")
    |> String.replace(<<0x00A0::utf8>>, " ")
    |> String.replace(~r/[\x{0}-\x{8}\x{B}\x{C}\x{E}-\x{1F}]/u, "")
  end

  defp sanitize_xlsx_xml(xml), do: sanitize_xlsx_xml(to_string(xml))

  defp decode_xml_binary(xml) do
    case :unicode.characters_to_binary(xml, :utf8, :utf8) do
      converted when is_binary(converted) ->
        converted

      _error ->
        :unicode.characters_to_binary(xml, :latin1, :utf8)
    end
  end

  defp xlsx_shared_strings(files) do
    with {:ok, xml} <- xlsx_file(files, "xl/sharedStrings.xml"),
         {:ok, doc} <- parse_xlsx_xml(xml) do
      ~c"//si"
      |> :xmerl_xpath.string(doc)
      |> Enum.map(&xml_text/1)
    else
      _error -> []
    end
  end

  defp xlsx_row_values(row, shared_strings) do
    cells =
      row
      |> xmlElement(:content)
      |> Enum.filter(&match?(xmlElement(name: :c), &1))

    cells
    |> Enum.reduce([], fn cell, values ->
      index = cell_column_index(cell) || length(values) + 1
      List.replace_at(pad_values(values, index), index - 1, xlsx_cell_value(cell, shared_strings))
    end)
    |> Enum.map(&String.trim/1)
  end

  defp xlsx_cell_value(cell, shared_strings) do
    value = xpath_string(cell, ~c"string(v)")

    case xml_attr(cell, :t) do
      ~c"s" ->
        shared_strings
        |> Enum.at(String.to_integer(value || "0"), "")
        |> to_string()

      ~c"inlineStr" ->
        xpath_string(cell, ~c"string(is/t)")

      _type ->
        value
    end
  rescue
    error ->
      IO.inspect(error, label: "Cell parse error")
      ""
  end

  defp cell_column_index(cell) do
    cell
    |> xml_attr(:r)
    |> to_string()
    |> String.replace(~r/[^A-Z]/, "")
    |> column_letters_to_index()
  end

  defp column_letters_to_index(""), do: nil

  defp column_letters_to_index(letters) do
    letters
    |> String.to_charlist()
    |> Enum.reduce(0, fn letter, total -> total * 26 + letter - ?A + 1 end)
  end

  defp pad_values(values, index) do
    values ++ List.duplicate("", max(index - length(values), 0))
  end

  # defp xpath_string(node, xpath) do
  #   xpath
  #   |> :xmerl_xpath.string(node)
  #   |> to_string()
  # end
  defp xpath_string(node, xpath) do
    case :xmerl_xpath.string(xpath, node) do
      {:xmlObj, :string, value} -> to_string(value)
      value when is_list(value) -> to_string(value)
      _ -> ""
    end
  end

  defp xml_attr(xmlElement(attributes: attributes), name) do
    Enum.find_value(attributes, ~c"", fn
      xmlAttribute(name: ^name, value: value) -> value
      _attribute -> nil
    end)
  end

  defp xml_text(xmlText(value: value)), do: to_string(value)

  defp xml_text(xmlElement(content: content)) do
    content
    |> Enum.map(&xml_text/1)
    |> Enum.join("")
  end

  defp xml_text(_node), do: ""

  defp member_from_row(row, members_by_number) do
    member_number = row |> value_in(["member_number", "member_no", "member"]) |> normalize_key()

    case Map.get(members_by_number, member_number) do
      nil -> {:error, "unknown member number"}
      member -> {:ok, member}
    end
  end

  defp date_from_row(row) do
    row
    |> value_in(["practice_date", "date"])
    |> parse_upload_date()
    |> case do
      {:ok, date} -> {:ok, date}
      _error -> {:error, "invalid practice date"}
    end
  end

  defp attendance_status_from_row(row) do
    case row |> value_in(["attendance_status", "attendance", "status"]) |> normalize_key() do
      value when value in ["present", "attended", "attend", "p", "a"] -> {:ok, "present"}
      value when value in ["missed", "absent", "miss", "m"] -> {:ok, "missed"}
      _ -> {:error, "invalid attendance value"}
    end
  end

  defp missed_reason_from_row(row, "missed") do
    reason = value_in(row, ["missed_reason", "reason"])

    if String.trim(reason || "") == "" do
      {:error, "missed reason is required"}
    else
      {:ok, reason}
    end
  end

  defp missed_reason_from_row(_row, "present"), do: {:ok, nil}

  # defp parse_upload_date(value) do
  #   value = String.trim(value || "")

  #   cond do
  #     match?({:ok, _date}, Date.from_iso8601(value)) ->
  #       Date.from_iso8601(value)

  #     Regex.match?(~r/^\d{2}\/\d{2}\/\d{4}$/, value) ->
  #       [day, month, year] = String.split(value, "/")

  #       case Date.new(String.to_integer(year), String.to_integer(month), String.to_integer(day)) do
  #         {:ok, date} -> {:ok, date}
  #         {:error, _reason} -> :error
  #       end

  #     true ->
  #       :error
  #   end
  # rescue
  #   ArgumentError -> :error
  # end

  defp parse_upload_date(value) do
    value = String.trim(value || "")

    cond do
      match?({:ok, _date}, Date.from_iso8601(value)) ->
        Date.from_iso8601(value)

      Regex.match?(~r/^\d{2}\/\d{2}\/\d{4}$/, value) ->
        [day, month, year] = String.split(value, "/")

        case Date.new(String.to_integer(year), String.to_integer(month), String.to_integer(day)) do
          {:ok, date} -> {:ok, date}
          {:error, _reason} -> :error
        end

      Regex.match?(~r/^\d+$/, value) ->
        excel_serial_to_date(String.to_integer(value))

      true ->
        :error
    end
  rescue
    ArgumentError -> :error
  end

  defp excel_serial_to_date(serial) do
    # Excel date system starts from 1899-12-30
    Date.add(~D[1899-12-30], serial)
    |> then(&{:ok, &1})
  rescue
    _ -> :error
  end

  defp summarize_upload_results(results) do
    %{
      imported: Enum.count(results, &(&1 == :ok)),
      failed: Enum.count(results, &match?({:error, _reason}, &1))
    }
  end

  defp value_in(row, keys) do
    Enum.find_value(keys, "", &Map.get(row, &1))
  end

  defp normalize_header(value) do
    value
    |> normalize_key()
    |> String.replace(" ", "_")
  end

  defp normalize_key(value) do
    value
    |> to_string()
    |> String.trim()
    |> String.downcase()
  end

  defp merge_member_names(socket, records) do
    assign(
      socket,
      :member_names,
      Map.merge(socket.assigns[:member_names] || %{}, member_name_map(records))
    )
  end

  defp member_name_map(records) do
    ids = Enum.map(records, & &1.congrgation_register_id)
    choir_ids = Enum.reject(ids, &orchestra_attendance_id?/1)

    orchestra_ids =
      ids |> Enum.filter(&orchestra_attendance_id?/1) |> Enum.map(&orchestra_source_id/1)

    choir_names =
      CongrgationRegisterService.list_congrgationregisters()
      |> Enum.filter(&(&1.id in choir_ids))
      |> Map.new(fn member -> {member.id, choir_member_name(member)} end)

    orchestra_names =
      OrchestraMemberService.list_orchestra_members()
      |> Enum.filter(&(&1.id in orchestra_ids))
      |> Map.new(fn member ->
        {orchestra_attendance_member_id(member.id), orchestra_member_name(member)}
      end)

    Map.merge(choir_names, orchestra_names)
  end

  defp scoped_member_name_map(records, nil), do: member_name_map(records)

  defp scoped_member_name_map(records, members) do
    Map.merge(
      member_name_map(records),
      Map.new(members, fn member ->
        {attendance_member_id(member), attendance_member_name(member)}
      end)
    )
  end

  defp member_number_map(records) do
    ids = Enum.map(records, & &1.congrgation_register_id)
    choir_ids = Enum.reject(ids, &orchestra_attendance_id?/1)

    orchestra_ids =
      ids |> Enum.filter(&orchestra_attendance_id?/1) |> Enum.map(&orchestra_source_id/1)

    choir_numbers =
      CongrgationRegisterService.list_congrgationregisters()
      |> Enum.filter(&(&1.id in choir_ids))
      |> Map.new(fn member -> {member.id, member.member_number} end)

    orchestra_numbers =
      OrchestraMemberService.list_orchestra_members()
      |> Enum.filter(&(&1.id in orchestra_ids))
      |> Map.new(fn member -> {orchestra_attendance_member_id(member.id), member.man_number} end)

    Map.merge(choir_numbers, orchestra_numbers)
  end

  defp scoped_member_number_map(records, nil), do: member_number_map(records)

  defp scoped_member_number_map(records, members) do
    Map.merge(
      member_number_map(records),
      Map.new(members, fn member ->
        {attendance_member_id(member), attendance_member_number(member)}
      end)
    )
  end

  defp member_registered_choir_group_map(records) do
    ids = Enum.map(records, & &1.congrgation_register_id)
    choir_ids = Enum.reject(ids, &orchestra_attendance_id?/1)

    orchestra_ids =
      ids |> Enum.filter(&orchestra_attendance_id?/1) |> Enum.map(&orchestra_source_id/1)

    choir_groups =
      CongrgationRegisterService.list_congrgationregisters()
      |> Enum.filter(&(&1.id in choir_ids))
      |> Map.new(fn member -> {member.id, member.choir_group} end)

    orchestra_groups =
      OrchestraMemberService.list_orchestra_members()
      |> Enum.filter(&(&1.id in orchestra_ids))
      |> Map.new(fn member -> {orchestra_attendance_member_id(member.id), "Orchestra"} end)

    Map.merge(choir_groups, orchestra_groups)
  end

  defp scoped_member_registered_choir_group_map(records, nil),
    do: member_registered_choir_group_map(records)

  defp scoped_member_registered_choir_group_map(records, members) do
    Map.merge(
      member_registered_choir_group_map(records),
      Map.new(members, fn member ->
        {attendance_member_id(member), attendance_member_group(member)}
      end)
    )
  end

  defp member_choir_group_name_map(records) do
    member_ids =
      records
      |> Enum.map(& &1.congrgation_register_id)
      |> Enum.reject(&is_nil/1)
      |> Enum.reject(&orchestra_attendance_id?/1)

    members =
      CongrgationRegisterService.list_congrgationregisters()
      |> Enum.filter(&(&1.id in member_ids))

    primary_level_by_member =
      Map.new(members, fn member -> {member.id, primary_choir_level_id(member)} end)

    choir_level_names =
      primary_level_by_member
      |> Map.values()
      |> ChoirLevelRegisterService.choir_level_name_map()

    Map.new(primary_level_by_member, fn {member_id, choir_level_id} ->
      {member_id, choir_group_label(Map.get(choir_level_names, choir_level_id, ""))}
    end)
  end

  defp choir_level_name_map(records) do
    records
    |> Enum.map(& &1.choir_level_id)
    |> ChoirLevelRegisterService.choir_level_name_map()
  end

  defp member_options do
    CongrgationRegisterService.list_congrgationregisters()
    |> Enum.reject(&(&1.status == "DEL"))
    |> Enum.sort_by(&choir_member_name/1)
    |> Enum.map(fn member -> {choir_member_name(member), member.id} end)
  end

  defp attendance_scope_options(:all) do
    case allowed_choir_group_options(&"#{&1} members") do
      [] ->
        [
          {"One member by member number", "member"},
          {"All choir groups", "all"},
          {"No choir groups configured", "missing:choir_group"}
        ]

      choir_level_options ->
        [
          {"One member by member number", "member"},
          {"All choir groups", "all"} | choir_level_options
        ]
    end
  end

  defp attendance_scope_options(scope) do
    [{attendance_register_label(scope), attendance_scope_filter(scope)}]
  end

  defp default_form_scope(:all) do
    :all
    |> attendance_scope_options()
    |> List.first()
    |> elem(1)
  end

  defp default_form_scope(scope), do: attendance_scope_filter(scope)

  defp attendance_table_scope_options do
    choir_level_options = allowed_choir_group_options(& &1)

    [{"All choir groups", "all"} | choir_level_options]
  end

  defp choir_group_filter_options do
    choir_groups =
      CongrgationRegisterService.list_visible_congrgationregisters()
      |> Enum.map(& &1.choir_group)

    options =
      (@default_choir_groups ++ choir_groups)
      |> Enum.map(&to_string/1)
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))
      |> Enum.uniq_by(&normalize_group_name/1)
      |> Enum.sort_by(&normalize_group_name/1)
      |> Enum.map(fn choir_group -> {choir_group, normalize_group_name(choir_group)} end)

    [{"All choir groups", "all"} | options]
  end

  defp choir_level_filter_options do
    options =
      ChoirLevelRegisterService.list_active_choirlevels()
      |> Enum.sort_by(&normalize_group_name(&1.level_name))
      |> Enum.map(fn level -> {level.level_name, "choir_level:#{level.id}"} end)

    [{"All choir levels", "all"} | options]
  end

  defp allowed_choir_group_options(label_fun) do
    ChoirLevelRegisterService.list_active_choirlevels()
    |> Enum.map(fn level -> {level, choir_group_rank(level.level_name)} end)
    |> Enum.reject(fn {_level, rank} -> is_nil(rank) end)
    |> Enum.sort_by(fn {level, rank} -> {rank, normalize_group_name(level.level_name)} end)
    |> Enum.map(fn {level, _rank} ->
      {label_fun.(choir_group_label(level.level_name)), "choir_level:#{level.id}"}
    end)
  end

  defp choir_group_rank(level_name) do
    level_name = normalize_group_name(level_name)

    cond do
      String.contains?(level_name, "region") -> 1
      String.contains?(level_name, "congregation") -> 2
      String.contains?(level_name, "district") -> 3
      String.contains?(level_name, "area") -> 4
      true -> nil
    end
  end

  defp choir_group_label(level_name) do
    level_name = normalize_group_name(level_name)

    cond do
      String.contains?(level_name, "region") -> "Region"
      String.contains?(level_name, "congregation") -> "Congregation"
      String.contains?(level_name, "district") -> "District"
      String.contains?(level_name, "area") -> "Area"
      true -> "-"
    end
  end

  defp member_name(_names, nil), do: "-"
  defp member_name(names, id), do: Map.get(names, id, "Member #{id}")

  defp member_number(_numbers, nil), do: "-"
  defp member_number(numbers, id), do: Map.get(numbers, id, "-")

  defp member_registered_choir_group(_groups, nil), do: "-"

  defp member_registered_choir_group(groups, id) do
    groups
    |> Map.get(id, "-")
    |> blank()
  end

  defp attendance_scope_label(
         choir_level_names,
         member_choir_group_names,
         %{
           choir_level_id: choir_level_id
         } = attendance
       )
       when is_integer(choir_level_id) do
    label =
      choir_level_names
      |> Map.get(choir_level_id, "")
      |> choir_group_label()

    if label == "-" do
      Map.get(member_choir_group_names, attendance.congrgation_register_id, "-")
    else
      label
    end
  end

  defp attendance_scope_label(_choir_level_names, member_choir_group_names, attendance) do
    Map.get(member_choir_group_names, attendance.congrgation_register_id, "-")
  end

  defp choir_member_name(member) do
    [member.first_name, member.last_name]
    |> Enum.map(&to_string/1)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.join(" ")
    |> case do
      "" -> "Member #{member.id}"
      name -> name
    end
  end

  defp attendance_member_name(%{source: :orchestra} = member), do: member.member_name

  defp attendance_member_name(%OrchestraMemberService.OrchestraMember{} = member),
    do: orchestra_member_name(member)

  defp attendance_member_name(member), do: choir_member_name(member)

  defp attendance_member_number(%{source: :orchestra} = member), do: member.member_number

  defp attendance_member_number(%OrchestraMemberService.OrchestraMember{} = member),
    do: member.man_number

  defp attendance_member_number(member), do: member.member_number

  defp attendance_member_group(%{source: :orchestra}), do: "Orchestra"
  defp attendance_member_group(%OrchestraMemberService.OrchestraMember{}), do: "Orchestra"
  defp attendance_member_group(member), do: member.choir_group

  defp orchestra_member_name(member) do
    member.member_name
    |> to_string()
    |> String.trim()
    |> case do
      "" -> "Orchestra Member #{member.id}"
      name -> name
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

  defp persisted_attendance?(attendance), do: is_integer(attendance.id)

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

  defp present?(attendance), do: attendance.attendance_status == "present"
  defp missed?(attendance), do: attendance.attendance_status == "missed"
  defp no_attendance?(attendance), do: is_nil(attendance.attendance_status)
  defp attendance_label("present"), do: "Attended"
  defp attendance_label("missed"), do: "Missed"
  defp attendance_label(status), do: blank(status)

  defp attendance_count(history, status) do
    Enum.count(history, &(&1.attendance_status == status))
  end

  defp member_summary_value(summaries, member_id, program_event_id, key) do
    summaries
    |> Map.get(attendance_summary_key(member_id, program_event_id), %{})
    |> Map.get(key, 0)
  end

  defp format_date(nil), do: "-"
  defp format_date(%Date{} = date), do: Calendar.strftime(date, "%d/%m/%Y")

  defp modal_subtitle(:new), do: "Capture whether a choir member attended or missed practice."
  defp modal_subtitle(:edit), do: "Update the practice attendance trace."
  defp modal_subtitle(:view), do: "View the captured practice attendance trace."
  defp modal_subtitle(_action), do: nil

  defp modal_icon(:new), do: "hero-clipboard-document-check"
  defp modal_icon(:edit), do: "hero-pencil-square"
  defp modal_icon(:view), do: "hero-eye"
  defp modal_icon(_action), do: "hero-window"

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value
end
