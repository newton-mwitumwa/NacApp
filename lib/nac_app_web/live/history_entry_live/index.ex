defmodule NacAppWeb.HistoryEntryLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.HistoryService
  alias NacApp.HistoryService.HistoryEntry
  alias NacAppWeb.UserAuth

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 200, 500, 1000, 2000, 5000, 10000]
  @sortable_fields ~w(year_label description status)

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.record_modal
        :if={@live_action in [:new, :edit, :view]}
        title={@page_title}
        subtitle="Configure a milestone displayed in the landing-page history section."
        icon="hero-clock"
        return_to={~p"/history_settings"}
        wide={@live_action != :view}
      >
        <%= if @live_action == :view do %>
          <div id="history-entry-view" class="grid gap-4 sm:grid-cols-2">
            <.detail label="Year / Period" value={@history_entry.year_label} />
            <.detail label="Status" value={status_label(@history_entry.status)} />
            <div class="sm:col-span-2">
              <.detail label="Description" value={@history_entry.description} />
            </div>
          </div>
        <% else %>
          <.form for={@form} id="history-entry-form" phx-change="validate" phx-submit="save">
            <div class="grid gap-5 md:grid-cols-2">
              <.input
                field={@form[:year_label]}
                type="text"
                label="Year or period"
                placeholder="e.g. 2008-2026"
                class={input_class()}
              />
              <.input
                field={@form[:status]}
                type="select"
                label="Status"
                options={[{"Active", "A"}, {"Inactive", "D"}]}
                class={input_class()}
              />
              <div class="md:col-span-2">
                <.input
                  field={@form[:description]}
                  type="textarea"
                  label="History description"
                  rows="6"
                  placeholder="Describe the milestone shown on the landing page."
                  class={input_class()}
                />
              </div>
            </div>
            <div class="mt-6 flex justify-end gap-3 border-t border-[#edf0f7] pt-5">
              <.link
                patch={~p"/history_settings"}
                class="rounded-lg border border-[#dde2ef] bg-white px-5 py-3 text-sm font-extrabold text-[#313957] transition hover:bg-[#f7f9fc]"
              >
                Cancel
              </.link>
              <.button
                phx-disable-with="Saving..."
                class="rounded-lg bg-[#5261d6] px-5 py-3 text-white"
              >
                Save History Entry
              </.button>
            </div>
          </.form>
        <% end %>
      </.record_modal>

      <main
        id="history-settings-page"
        class="min-h-screen bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <h2 class="text-3xl font-extrabold text-[#11152b]">Landing Page History</h2>
            <p class="mt-2 text-sm font-semibold text-[#727997]">
              Active entries appear on the public landing page in their configured sequence.
            </p>
          </div>
          <.link
            id="new-history-entry"
            patch={~p"/history_settings/new"}
            class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white transition hover:bg-[#3d49b2]"
          >
            <.icon name="hero-plus" class="size-5" /> New History Entry
          </.link>
        </div>

        <div class="mt-7 overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
          <div class="flex flex-col gap-4 border-b border-[#eef0f7] px-5 py-5 xl:flex-row xl:items-center xl:justify-between">
            <div>
              <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">Settings</p>
              <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">History milestones</h3>
            </div>
            <.form
              for={@filter_form}
              id="history-entry-filter-form"
              phx-change="filter"
              class="grid gap-3 sm:grid-cols-[minmax(15rem,1fr)_12rem_auto]"
            >
              <.input
                field={@filter_form[:q]}
                type="search"
                autocomplete="off"
                placeholder="Search history..."
                class={input_class()}
              />
              <.input
                field={@filter_form[:status]}
                type="select"
                options={[{"All statuses", ""}, {"Active", "A"}, {"Inactive", "D"}]}
                class={input_class()}
              />
              <button
                id="clear-history-filters"
                type="button"
                phx-click="clear_filters"
                class="inline-flex items-center justify-center gap-2 rounded-lg border border-[#dde2ef] bg-white px-4 py-3 text-sm font-extrabold text-[#5261d6] transition hover:bg-[#f7f9fc]"
              >
                <.icon name="hero-x-mark" class="size-4" /> Clear
              </button>
            </.form>
          </div>
          <div class="overflow-x-auto">
            <table id="history-entries-table" class="w-full min-w-[60rem] text-left text-sm">
              <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                <tr>
                  <th class="px-5 py-4">
                    <.sort_button
                      field="year_label"
                      label="Year / Period"
                      sort_by={@sort_by}
                      sort_dir={@sort_dir}
                    />
                  </th>
                  <th class="px-5 py-4">
                    <.sort_button
                      field="description"
                      label="Description"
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
              <tbody id="history-entries" phx-update="stream" class="divide-y divide-[#eef0f7]">
                <tr id="history-entries-empty" class="hidden only:table-row">
                  <td colspan="4" class="px-5 py-12 text-center font-bold text-[#8b92ad]">
                    No history entries configured.
                  </td>
                </tr>
                <tr
                  :for={{id, entry} <- @streams.history_entries}
                  id={id}
                  class="transition hover:bg-[#fafbff]"
                >
                  <td class="px-5 py-4 font-extrabold text-[#151936]">{entry.year_label}</td>
                  <td class="max-w-2xl px-5 py-4 font-semibold text-[#626987]">
                    <p class="line-clamp-3 whitespace-normal">{entry.description}</p>
                  </td>
                  <td class="px-5 py-4">
                    <span class={[
                      "rounded-md px-3 py-2 text-xs font-extrabold",
                      entry.status == "A" && "bg-[#eafaf0] text-[#159a50]",
                      entry.status != "A" && "bg-[#eef4ff] text-[#4171d6]"
                    ]}>
                      {if entry.status == "A", do: "Active", else: "Inactive"}
                    </span>
                  </td>
                  <td class="px-5 py-4">
                    <details class="relative">
                      <summary
                        id={"history-entry-options-#{entry.id}"}
                        class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden"
                      >
                        Options <.icon name="hero-chevron-down" class="size-4" />
                      </summary>
                      <div class="absolute right-0 z-20 mt-2 w-40 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                        <.link
                          patch={~p"/history_settings/#{entry.id}/view"}
                          class="flex items-center gap-2 px-4 py-2 font-bold text-[#5261d6] hover:bg-[#f5f7ff]"
                        >
                          <.icon name="hero-eye" class="size-4" /> View
                        </.link>
                        <.link
                          patch={~p"/history_settings/#{entry.id}/edit"}
                          class="flex items-center gap-2 px-4 py-2 font-bold text-[#5261d6] hover:bg-[#f5f7ff]"
                        >
                          <.icon name="hero-pencil-square" class="size-4" /> Edit
                        </.link>
                        <button
                          :if={entry.status != "A"}
                          id={"activate-history-entry-#{entry.id}"}
                          phx-click="activate"
                          phx-value-id={entry.id}
                          class="flex w-full items-center gap-2 px-4 py-2 text-left font-bold text-[#159a50] hover:bg-[#eafaf0]"
                        >
                          <.icon name="hero-check-circle" class="size-4" /> Activate
                        </button>
                        <button
                          :if={entry.status == "A"}
                          id={"deactivate-history-entry-#{entry.id}"}
                          phx-click="deactivate"
                          phx-value-id={entry.id}
                          class="flex w-full items-center gap-2 px-4 py-2 text-left font-bold text-[#d88400] hover:bg-[#fff7e8]"
                        >
                          <.icon name="hero-no-symbol" class="size-4" /> Deactivate
                        </button>
                        <button
                          id={"delete-history-entry-#{entry.id}"}
                          phx-click="delete"
                          phx-value-id={entry.id}
                          data-confirm="Delete this history entry?"
                          class="flex w-full items-center gap-2 px-4 py-2 text-left font-bold text-red-600 hover:bg-red-50"
                        >
                          <.icon name="hero-trash" class="size-4" /> Delete
                        </button>
                      </div>
                    </details>
                  </td>
                </tr>
              </tbody>
            </table>
          </div>
          <div class="flex flex-col gap-4 border-t border-[#eef0f7] px-5 py-4 sm:flex-row sm:items-center sm:justify-between">
            <p class="text-sm font-bold text-[#727997]">
              Showing page {@page} of {@total_pages} · {@total_count} records
            </p>
            <.form
              for={@per_page_form}
              id="history-entry-per-page-form"
              phx-change="per_page"
              class="flex items-center gap-2"
            >
              <label for="history-entry-per-page" class="text-sm font-bold text-[#727997]">
                Rows
              </label>
              <select
                id="history-entry-per-page"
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
                id="history-prev-page"
                type="button"
                phx-click="page"
                phx-value-page={@page - 1}
                disabled={@page <= 1}
                class="rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
              >
                Previous
              </button>
              <button
                id="history-next-page"
                type="button"
                phx-click="page"
                phx-value-page={@page + 1}
                disabled={@page >= @total_pages}
                class="rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
              >
                Next
              </button>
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
     |> assign(:page_title, "Landing Page History")
     |> assign(:history_entry, nil)
     |> assign(:form, nil)
     |> assign(:filters, %{"q" => "", "status" => ""})
     |> assign(:sort_by, "year_label")
     |> assign(:sort_dir, "asc")
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> load_entries()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :new, _params) do
    entry = %HistoryEntry{status: "A", display_order: next_display_order()}

    socket
    |> assign(:page_title, "New History Entry")
    |> assign(:history_entry, entry)
    |> assign(:form, to_form(HistoryService.change_history_entry(entry)))
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    entry = HistoryService.get_history_entry!(id)

    socket
    |> assign(:page_title, "Edit History Entry")
    |> assign(:history_entry, entry)
    |> assign(:form, to_form(HistoryService.change_history_entry(entry)))
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    entry = HistoryService.get_history_entry!(id)

    socket
    |> assign(:page_title, "View History Entry")
    |> assign(:history_entry, entry)
    |> assign(:form, nil)
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Landing Page History")
    |> assign(:history_entry, nil)
    |> assign(:form, nil)
  end

  @impl true
  def handle_event("validate", %{"history_entry" => params}, socket) do
    changeset = HistoryService.change_history_entry(socket.assigns.history_entry, params)
    {:noreply, assign(socket, :form, to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"history_entry" => params}, socket) do
    save_entry(socket, socket.assigns.live_action, params)
  end

  def handle_event("filter", %{"filter" => filters}, socket) do
    {:noreply, socket |> assign(:filters, filters) |> assign(:page, 1) |> load_entries()}
  end

  def handle_event("clear_filters", _params, socket) do
    {:noreply,
     socket
     |> assign(:filters, %{"q" => "", "status" => ""})
     |> assign(:page, 1)
     |> load_entries()}
  end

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
     |> load_entries()}
  end

  def handle_event("sort", _params, socket), do: {:noreply, socket}

  def handle_event("page", %{"page" => page}, socket) do
    {:noreply, socket |> assign(:page, parse_page(page)) |> load_entries()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_entries()}
  end

  def handle_event("per_page", %{"per_page" => per_page}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_entries()}
  end

  def handle_event("delete", %{"id" => id}, socket) do
    id |> HistoryService.get_history_entry!() |> HistoryService.delete_history_entry()
    {:noreply, socket |> put_flash(:info, "History entry deleted successfully") |> load_entries()}
  end

  def handle_event("activate", %{"id" => id}, socket) do
    update_status(socket, id, "A", "History entry activated successfully")
  end

  def handle_event("deactivate", %{"id" => id}, socket) do
    update_status(socket, id, "D", "History entry deactivated successfully")
  end

  defp save_entry(socket, :new, params) do
    params = UserAuth.put_current_user_audit_attrs(params, socket, :create)

    case HistoryService.create_history_entry(params) do
      {:ok, _entry} ->
        {:noreply,
         socket
         |> put_flash(:info, "History entry created successfully")
         |> load_entries()
         |> push_patch(to: ~p"/history_settings")}

      {:error, changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  defp save_entry(socket, :edit, params) do
    params = UserAuth.put_current_user_audit_attrs(params, socket, :update)

    case HistoryService.update_history_entry(socket.assigns.history_entry, params) do
      {:ok, _entry} ->
        {:noreply,
         socket
         |> put_flash(:info, "History entry updated successfully")
         |> load_entries()
         |> push_patch(to: ~p"/history_settings")}

      {:error, changeset} ->
        {:noreply, assign(socket, :form, to_form(changeset))}
    end
  end

  defp load_entries(socket) do
    entries =
      HistoryService.list_history_entries()
      |> filter_entries(socket.assigns.filters)
      |> sort_entries(socket.assigns.sort_by, socket.assigns.sort_dir)

    total_count = length(entries)
    total_pages = total_pages(total_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    page_entries =
      entries
      |> Enum.drop((page - 1) * socket.assigns.per_page)
      |> Enum.take(socket.assigns.per_page)

    socket
    |> assign(:filter_form, to_form(socket.assigns.filters, as: :filter))
    |> assign(:total_count, total_count)
    |> assign(:total_pages, total_pages)
    |> assign(:page, page)
    |> assign(
      :per_page_form,
      to_form(%{"value" => Integer.to_string(socket.assigns.per_page)}, as: :per_page)
    )
    |> stream(:history_entries, page_entries, reset: true)
  end

  defp next_display_order do
    HistoryService.list_history_entries()
    |> Enum.map(& &1.display_order)
    |> Enum.max(fn -> 0 end)
    |> Kernel.+(1)
  end

  defp filter_entries(entries, filters) do
    query = filters |> Map.get("q", "") |> to_string() |> String.trim() |> String.downcase()
    status = Map.get(filters, "status", "")

    Enum.filter(entries, fn entry ->
      matches_query? =
        query == "" or
          Enum.any?([entry.year_label, entry.description], fn value ->
            value |> to_string() |> String.downcase() |> String.contains?(query)
          end)

      matches_status? = status == "" or entry.status == status
      matches_query? and matches_status?
    end)
  end

  defp sort_entries(entries, sort_by, sort_dir) do
    sorted =
      Enum.sort_by(entries, fn entry ->
        case sort_by do
          "description" -> normalize(entry.description)
          "status" -> normalize(entry.status)
          _ -> normalize(entry.year_label)
        end
      end)

    if sort_dir == "desc", do: Enum.reverse(sorted), else: sorted
  end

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

  defp update_status(socket, id, status, message) do
    entry = HistoryService.get_history_entry!(id)
    attrs = UserAuth.put_current_user_audit_attrs(%{"status" => status}, socket, :update)

    {:ok, _entry} = HistoryService.update_history_entry(entry, attrs)
    {:noreply, socket |> put_flash(:info, message) |> load_entries()}
  end

  attr :label, :string, required: true
  attr :value, :any, required: true

  defp detail(assigns) do
    ~H"""
    <div class="rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4">
      <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#8b92ad]">{@label}</p>
      <p class="mt-2 whitespace-pre-line text-sm font-extrabold text-[#11152b]">{@value}</p>
    </div>
    """
  end

  defp status_label("A"), do: "Active"
  defp status_label(_status), do: "Inactive"

  attr :field, :string, required: true
  attr :label, :string, required: true
  attr :sort_by, :string, required: true
  attr :sort_dir, :string, required: true

  defp sort_button(assigns) do
    ~H"""
    <button
      id={"sort-history-#{@field}"}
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

  defp sort_icon(field, sort_by, "asc") when field == sort_by, do: "hero-chevron-up"
  defp sort_icon(field, sort_by, "desc") when field == sort_by, do: "hero-chevron-down"
  defp sort_icon(_field, _sort_by, _sort_dir), do: "hero-chevron-up-down"

  defp input_class do
    "w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
  end
end
