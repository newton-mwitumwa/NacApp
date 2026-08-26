defmodule NacAppWeb.LogLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.LogsService
  alias NacApp.User

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 200, 500, 1000, 2000, 5000, 10000]

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <div class="space-y-6">
        <div class="overflow-hidden rounded-2xl border border-slate-200 bg-white shadow-sm">
          <div class="flex flex-col gap-5 border-b border-slate-100 bg-gradient-to-r from-slate-950 via-slate-900 to-slate-800 p-6 text-white md:flex-row md:items-center md:justify-between">
            <div>
              <p class="text-xs font-semibold uppercase tracking-[0.28em] text-orange-300">
                System Audit
              </p>
              <h1 class="mt-2 text-2xl font-bold tracking-tight">Table Logs</h1>
              <p class="mt-1 max-w-2xl text-sm text-slate-300">
                Recent create, update, delete, activate, and deactivate activity across the system.
              </p>
            </div>

            <div class="rounded-xl border border-white/10 bg-white/10 px-4 py-3 text-right">
              <p class="text-xs uppercase tracking-[0.22em] text-slate-300">Records</p>
              <p class="text-2xl font-bold">{@log_count}</p>
            </div>
          </div>

          <div class="border-b border-slate-100 bg-slate-50/80 p-4">
            <.form for={@search_form} id="log-search-form" phx-change="search" class="max-w-lg">
              <div class="relative">
                <.icon
                  name="hero-magnifying-glass"
                  class="pointer-events-none absolute left-3 top-1/2 h-5 w-5 -translate-y-1/2 text-slate-400"
                />
                <input
                  id="log-search-input"
                  type="search"
                  name="search"
                  value={@query}
                  placeholder="Search activity, description, user, IP, or device"
                  class="h-11 w-full rounded-xl border border-slate-200 bg-white pl-10 pr-4 text-sm text-slate-800 outline-none transition focus:border-orange-400 focus:ring-4 focus:ring-orange-100"
                />
              </div>
            </.form>
          </div>

          <div class="overflow-x-auto">
            <table class="min-w-full divide-y divide-slate-100 text-left text-sm">
              <thead class="bg-white text-xs uppercase tracking-[0.18em] text-slate-500">
                <tr>
                  <th class="px-5 py-4 font-semibold">Activity</th>
                  <th class="px-5 py-4 font-semibold">Description</th>
                  <th class="px-5 py-4 font-semibold">User</th>
                  <th class="px-5 py-4 font-semibold">IP Address</th>
                  <th class="px-5 py-4 font-semibold">Device</th>
                  <th class="px-5 py-4 font-semibold">Date</th>
                  <th class="px-5 py-4 text-right font-semibold">Action</th>
                </tr>
              </thead>
              <tbody id="logs" phx-update="stream" class="divide-y divide-slate-100 bg-white">
                <tr class="hidden only:table-row">
                  <td colspan="7" class="px-5 py-12 text-center text-slate-500">
                    No logs found.
                  </td>
                </tr>
                <tr
                  :for={{id, log} <- @streams.logs}
                  id={id}
                  class="transition hover:bg-orange-50/50"
                >
                  <td class="whitespace-nowrap px-5 py-4">
                    <span class="inline-flex rounded-full bg-slate-100 px-3 py-1 text-xs font-semibold uppercase tracking-wide text-slate-700">
                      {format_activity(log.activity)}
                    </span>
                  </td>
                  <td class="max-w-md px-5 py-4 text-slate-700">
                    <p class="line-clamp-2">{log.description}</p>
                  </td>
                  <td class="whitespace-nowrap px-5 py-4 font-medium text-slate-900">
                    {user_name(@log_user_names, log.user_id)}
                  </td>
                  <td class="whitespace-nowrap px-5 py-4 text-slate-600">{log.ip_address}</td>
                  <td class="whitespace-nowrap px-5 py-4 text-slate-600">{log.os_type}</td>
                  <td class="whitespace-nowrap px-5 py-4 text-slate-600">
                    {format_timestamp(log.inserted_at)}
                  </td>
                  <td class="whitespace-nowrap px-5 py-4 text-right">
                    <button
                      id={"view-log-#{log.id}"}
                      type="button"
                      phx-click="view"
                      phx-value-id={log.id}
                      class="inline-flex items-center gap-2 rounded-lg border border-slate-200 bg-white px-3 py-2 text-xs font-semibold text-slate-700 shadow-sm transition hover:border-orange-300 hover:text-orange-700"
                    >
                      <.icon name="hero-eye" class="h-4 w-4" /> View
                    </button>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>

          <div class="flex flex-col gap-4 border-t border-slate-100 bg-slate-50/70 px-5 py-4 sm:flex-row sm:items-center sm:justify-between">
            <p class="text-sm font-semibold text-slate-600">
              Showing page {@page} of {@total_pages}
              <span class="text-slate-400">({@log_count} records)</span>
            </p>
            <.form
              for={@per_page_form}
              id="log-per-page-form"
              phx-change="per_page"
              class="flex items-center gap-2"
            >
              <label for="log-per-page" class="text-sm font-bold text-[#727997]">
                Rows
              </label>
              <select
                id="log-per-page"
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
                id="logs-prev-page"
                type="button"
                phx-click="page"
                phx-value-page={@page - 1}
                disabled={@page <= 1}
                class="inline-flex items-center gap-2 rounded-lg border border-slate-200 bg-white px-4 py-2 text-sm font-bold text-slate-700 shadow-sm transition hover:border-orange-300 hover:text-orange-700 disabled:cursor-not-allowed disabled:opacity-40"
              >
                <.icon name="hero-chevron-left" class="h-4 w-4" /> Previous
              </button>

              <button
                id="logs-next-page"
                type="button"
                phx-click="page"
                phx-value-page={@page + 1}
                disabled={@page >= @total_pages}
                class="inline-flex items-center gap-2 rounded-lg border border-slate-200 bg-white px-4 py-2 text-sm font-bold text-slate-700 shadow-sm transition hover:border-orange-300 hover:text-orange-700 disabled:cursor-not-allowed disabled:opacity-40"
              >
                Next <.icon name="hero-chevron-right" class="h-4 w-4" />
              </button>
            </div>
          </div>
        </div>
      </div>

      <div
        :if={@selected_log}
        id="log-detail-modal"
        class="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/60 p-4 backdrop-blur-sm"
      >
        <button
          id="close-log-detail-backdrop"
          type="button"
          phx-click="close_modal"
          class="absolute inset-0 cursor-default"
          aria-label="Close log details"
        >
        </button>

        <div class="relative w-full max-w-2xl rounded-2xl bg-white p-6 shadow-2xl">
          <button
            id="close-log-detail"
            type="button"
            phx-click="close_modal"
            class="absolute right-4 top-4 inline-flex h-9 w-9 items-center justify-center rounded-full border border-slate-200 text-slate-500 transition hover:border-orange-300 hover:text-orange-600"
            aria-label="Close log details"
          >
            <.icon name="hero-x-mark" class="h-5 w-5" />
          </button>

          <div class="space-y-5">
            <div>
              <p class="text-xs font-semibold uppercase tracking-[0.24em] text-orange-500">
                Audit Detail
              </p>
              <h2 class="mt-2 pr-10 text-xl font-bold text-slate-950">
                {format_activity(@selected_log.activity)}
              </h2>
            </div>

            <div class="rounded-xl border border-slate-200 bg-slate-50 p-4 text-sm leading-6 text-slate-700">
              {@selected_log.description}
            </div>

            <div class="grid gap-3 sm:grid-cols-2">
              <div class="rounded-xl border border-slate-200 p-4">
                <p class="text-xs uppercase tracking-[0.2em] text-slate-500">User</p>
                <p class="mt-1 font-semibold text-slate-950">
                  {user_name(@log_user_names, @selected_log.user_id)}
                </p>
              </div>
              <div class="rounded-xl border border-slate-200 p-4">
                <p class="text-xs uppercase tracking-[0.2em] text-slate-500">IP Address</p>
                <p class="mt-1 font-semibold text-slate-950">{@selected_log.ip_address}</p>
              </div>
              <div class="rounded-xl border border-slate-200 p-4">
                <p class="text-xs uppercase tracking-[0.2em] text-slate-500">Device</p>
                <p class="mt-1 font-semibold text-slate-950">{@selected_log.os_type}</p>
              </div>
              <div class="rounded-xl border border-slate-200 p-4">
                <p class="text-xs uppercase tracking-[0.2em] text-slate-500">Date</p>
                <p class="mt-1 font-semibold text-slate-950">
                  {format_timestamp(@selected_log.inserted_at)}
                </p>
              </div>
            </div>
          </div>
        </div>
      </div>
    </Layouts.app>
    """
  end

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Table Logs")
     |> assign(:query, "")
     |> assign(:search_form, to_form(%{}))
     |> assign(:selected_log, nil)
     |> assign(:log_user_names, %{})
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> load_logs()}
  end

  @impl true
  def handle_event("search", %{"search" => query}, socket) do
    {:noreply,
     socket
     |> assign(:query, query)
     |> assign(:page, 1)
     |> load_logs()}
  end

  def handle_event("page", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(:page, parse_page(page))
     |> load_logs()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_logs()}
  end

  def handle_event("per_page", %{"per_page" => per_page}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_logs()}
  end

  def handle_event("view", %{"id" => id}, socket) do
    log = LogsService.get_log!(id)

    {:noreply,
     socket
     |> merge_log_user_names([log])
     |> assign(:selected_log, log)}
  end

  def handle_event("close_modal", _params, socket) do
    {:noreply, assign(socket, :selected_log, nil)}
  end

  defp list_logs(params) do
    LogsService.list_logs(params)
  end

  defp load_logs(socket) do
    logs = list_logs(%{"search" => socket.assigns.query})
    log_count = length(logs)
    total_pages = total_pages(log_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    page_logs =
      logs
      |> Enum.drop((page - 1) * socket.assigns.per_page)
      |> Enum.take(socket.assigns.per_page)

    socket
    |> assign(:search_form, to_form(%{"search" => socket.assigns.query}))
    |> merge_log_user_names(page_logs)
    |> assign(:log_count, log_count)
    |> assign(:total_pages, total_pages)
    |> assign(:page, page)
    |> assign(
      :per_page_form,
      to_form(%{"value" => Integer.to_string(socket.assigns.per_page)}, as: :per_page)
    )
    |> stream(:logs, page_logs, reset: true)
  end

  defp merge_log_user_names(socket, logs) do
    user_names =
      logs
      |> Enum.map(& &1.user_id)
      |> Enum.map(&parse_user_id/1)
      |> Enum.reject(&is_nil/1)
      |> User.user_name_map()

    assign(
      socket,
      :log_user_names,
      Map.merge(socket.assigns[:log_user_names] || %{}, user_names)
    )
  end

  defp user_name(user_names, user_id) do
    case parse_user_id(user_id) do
      nil -> blank_user(user_id)
      id -> Map.get(user_names, id, blank_user(user_id))
    end
  end

  defp parse_user_id(user_id) when is_integer(user_id), do: user_id

  defp parse_user_id(user_id) do
    case Integer.parse(to_string(user_id)) do
      {id, ""} -> id
      _invalid -> nil
    end
  end

  defp blank_user(nil), do: "-"
  defp blank_user(""), do: "-"
  defp blank_user(user_id), do: user_id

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

  defp format_activity(nil), do: "System"

  defp format_activity(activity) do
    activity
    |> to_string()
    |> String.replace("_", " ")
    |> String.split()
    |> Enum.map_join(" ", &String.capitalize/1)
  end

  defp format_timestamp(nil), do: "-"

  defp format_timestamp(datetime) do
    Calendar.strftime(datetime, "%d %b %Y, %H:%M")
  end
end
