defmodule NacAppWeb.AudioClassGroupLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.AudioClassGroupService
  alias NacApp.AudioClassGroupService.AudioClassGroup
  alias NacApp.User
  alias NacAppWeb.UserAuth

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 200, 500, 1000, 2000, 5000, 10000]
  @sortable_fields ~w(category_type created_by updated_by status inserted_at updated_at)

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.record_modal
        :if={@live_action in [:new, :edit, :view]}
        title={@page_title}
        subtitle={modal_subtitle(@live_action)}
        icon={modal_icon(@live_action)}
        return_to={~p"/audio_class_group"}
        wide={@live_action != :view}
      >
        <%= if @live_action == :view do %>
          <.audio_class_group_view
            audio_class_group={@audio_class_group}
            audit_user_names={@audit_user_names}
          />
        <% else %>
          <.audio_class_group_form form={@form} return_to={~p"/audio_class_group"} />
        <% end %>
      </.record_modal>

      <main
        id="audio-class-groups-index-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="w-full">
          <div class="page-header flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h2 class="main-content-title text-3xl font-extrabold tracking-normal text-[#11152b]">
                Audio Class Groups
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
                <li class="text-[#5f6682]">Audio Management</li>
                <li class="text-[#c5cada]">/</li>
                <li class="text-[#5f6682]">Audio Class Groups</li>
              </ol>
            </div>

            <.link
              patch={~p"/audio_class_group/new"}
              class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/20"
            >
              <.icon name="hero-plus" class="size-5" /> New Audio Class Group
            </.link>
          </div>

          <div class="mt-7 overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
            <div class="flex flex-col gap-4 border-b border-[#eef0f7] px-5 py-5 xl:flex-row xl:items-center xl:justify-between">
              <div>
                <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                  Audio management
                </p>
                <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">
                  Audio class group maintenance
                </h3>
              </div>

              <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
                <.form
                  for={@filter_form}
                  id="audio-class-groups-search-form"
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
                    placeholder="Search audio class groups..."
                    class="w-full rounded-full border border-[#e2e6f3] bg-[#f9faff] py-3 pl-12 pr-4 text-sm font-semibold text-[#151936] outline-none transition placeholder:text-[#9aa0b8] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10 sm:w-80"
                  />
                </.form>

                <div class="flex items-center gap-2 rounded-full bg-[#f5f6fb] px-4 py-3 text-sm font-bold text-[#727997]">
                  <.icon name="hero-table-cells" class="size-5 text-[#5261d6]" />
                  {@total_count} records
                </div>
              </div>
            </div>

            <.form
              for={@audio_class_group_filter_form}
              id="audio-class-groups-filter-form"
              phx-change="filter_audio_class_groups_table"
              class="grid gap-3 border-b border-[#eef0f7] bg-[#fbfcff] px-5 py-4 md:grid-cols-[1fr_1fr_1fr_auto]"
            >
              <.input
                field={@audio_class_group_filter_form[:status]}
                type="select"
                label="Status"
                options={[
                  {"All statuses", "all"},
                  {"Active", "active"},
                  {"Inactive", "inactive"}
                ]}
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
              <.input
                field={@audio_class_group_filter_form[:from_date]}
                type="date"
                label="Created from"
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
              <.input
                field={@audio_class_group_filter_form[:to_date]}
                type="date"
                label="Created to"
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
              <div class="flex items-end">
                <button
                  id="audio-class-groups-clear-filters"
                  type="button"
                  phx-click="clear_audio_class_group_filters"
                  class="inline-flex w-full items-center justify-center gap-2 rounded-lg border border-[#dde2ef] bg-white px-4 py-3 text-sm font-extrabold text-[#5261d6] transition hover:bg-[#f7f8ff]"
                >
                  <.icon name="hero-x-mark" class="size-5" /> Clear
                </button>
              </div>
            </.form>

            <div class="max-w-full overflow-x-auto">
              <table id="audio-class-groups-table" class="w-full min-w-[58rem] text-left text-sm">
                <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                  <tr>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="category_type"
                        label="Category"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="created_by"
                        label="Maker"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="updated_by"
                        label="Checker"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="inserted_at"
                        label="Date Created"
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
                <tbody id="audio-class-groups" phx-update="stream" class="divide-y divide-[#eef0f7]">
                  <tr id="audio-class-groups-empty" class="hidden only:table-row">
                    <td colspan="7" class="px-5 py-12 text-center text-sm font-bold text-[#8b92ad]">
                      No audio class groups found.
                    </td>
                  </tr>
                  <tr
                    :for={{id, audio_class_group} <- @streams.audio_class_groups}
                    id={id}
                    class="transition hover:bg-[#fafbff]"
                  >
                    <td class="px-5 py-4">
                      <div class="flex items-center gap-3">
                        <span class="grid size-10 shrink-0 place-items-center rounded-full bg-[#eef1ff] text-sm font-extrabold text-[#5261d6]">
                          {initials(audio_class_group.category_type)}
                        </span>
                        <div>
                          <p class="font-extrabold text-[#151936]">
                            {audio_class_group.category_type}
                          </p>
                          <p class="mt-0.5 text-xs font-semibold text-[#8b92ad]">
                            ID #{audio_class_group.id}
                          </p>
                        </div>
                      </div>
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {audit_name(@audit_user_names, audio_class_group.created_by)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {audit_name(@audit_user_names, audio_class_group.updated_by)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {format_datetime(audio_class_group.inserted_at)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {format_datetime(audio_class_group.updated_at)}
                    </td>
                    <td class="px-5 py-4">
                      <span class={[
                        "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                        active_status?(audio_class_group.status) && "bg-[#eafaf0] text-[#159a50]",
                        !active_status?(audio_class_group.status) && "bg-[#eef4ff] text-[#4171d6]"
                      ]}>
                        {status_label(audio_class_group.status)}
                      </span>
                    </td>
                    <td class="px-5 py-4">
                      <details class="relative">
                        <summary class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white shadow-[0_10px_20px_rgba(82,97,214,0.2)] transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden">
                          Options <.icon name="hero-chevron-down" class="size-4" />
                        </summary>
                        <div class="absolute right-0 z-20 mt-2 w-40 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                          <.link
                            patch={~p"/audio_class_group/#{audio_class_group}/view"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-eye" class="size-4" /> View
                          </.link>
                          <.link
                            patch={~p"/audio_class_group/#{audio_class_group}/edit"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-pencil-square" class="size-4" /> Edit
                          </.link>
                          <.link
                            :if={active_status?(audio_class_group.status)}
                            phx-click="deactivate"
                            phx-value-id={audio_class_group.id}
                            data-confirm="Deactivate this audio class group?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#d88400] transition hover:bg-[#fff7e8]"
                          >
                            <.icon name="hero-no-symbol" class="size-4" /> Deactivate
                          </.link>
                          <.link
                            :if={!active_status?(audio_class_group.status)}
                            phx-click="active"
                            phx-value-id={audio_class_group.id}
                            data-confirm="Activate this audio class group?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#159a50] transition hover:bg-[#eafaf0]"
                          >
                            <.icon name="hero-check-circle" class="size-4" /> Activate
                          </.link>
                          <.link
                            phx-click="delete"
                            phx-value-id={audio_class_group.id}
                            data-confirm="Delete this audio class group?"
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
                id="audio-class-group-per-page-form"
                phx-change="per_page"
                class="flex items-center gap-2"
              >
                <label for="audio-class-group-per-page" class="text-sm font-bold text-[#727997]">
                  Rows
                </label>
                <select
                  id="audio-class-group-per-page"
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
                  id="audio-class-groups-prev-page"
                  type="button"
                  phx-click="page"
                  phx-value-page={@page - 1}
                  disabled={@page <= 1}
                  class="inline-flex items-center gap-2 rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
                >
                  <.icon name="hero-chevron-left" class="size-4" /> Previous
                </button>
                <button
                  id="audio-class-groups-next-page"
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
     |> assign(:page_title, "Audio Class Groups")
     |> assign(:audio_class_group, nil)
     |> assign(:form, nil)
     |> assign(:audit_user_names, %{})
     |> assign(:search, "")
     |> assign(:audio_class_group_filters, default_audio_class_group_filters())
     |> assign(:sort_by, "inserted_at")
     |> assign(:sort_dir, "desc")
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> load_audio_class_groups()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :new, _params) do
    audio_class_group = %AudioClassGroup{status: "D"}

    socket
    |> assign(:page_title, "Create Class Group")
    |> assign(:audio_class_group, audio_class_group)
    |> assign(:form, to_form(AudioClassGroupService.change_audio_class_group(audio_class_group)))
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    audio_class_group = AudioClassGroupService.get_audio_class_group!(id)

    socket
    |> assign(:page_title, "Edit Audio Class Group")
    |> assign(:audio_class_group, audio_class_group)
    |> merge_audit_user_names([audio_class_group])
    |> assign(:form, to_form(AudioClassGroupService.change_audio_class_group(audio_class_group)))
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    audio_class_group = AudioClassGroupService.get_audio_class_group!(id)

    socket
    |> assign(:page_title, "View Audio Class Group")
    |> assign(:audio_class_group, audio_class_group)
    |> merge_audit_user_names([audio_class_group])
    |> assign(:form, nil)
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Audio Class Groups")
    |> assign(:audio_class_group, nil)
    |> assign(:form, nil)
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    {:ok, _} =
      AudioClassGroupService.soft_delete_audio_class_group(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Audio class group deleted successfully")
     |> load_audio_class_groups()}
  end

  @impl true
  def handle_event("active", %{"id" => id}, socket) do
    {:ok, _} =
      AudioClassGroupService.activate_audio_class_group(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Audio class group activated successfully")
     |> load_audio_class_groups()}
  end

  @impl true
  def handle_event("deactivate", %{"id" => id}, socket) do
    {:ok, _} =
      AudioClassGroupService.deactivate_audio_class_group(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Audio class group deactivated successfully")
     |> load_audio_class_groups()}
  end

  @impl true
  def handle_event("validate", %{"audio_class_group" => params}, socket) do
    changeset =
      AudioClassGroupService.change_audio_class_group(socket.assigns.audio_class_group, params)

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"audio_class_group" => params}, socket) do
    save_audio_class_group(socket, socket.assigns.live_action, params)
  end

  @impl true
  def handle_event("search", %{"filter" => %{"q" => search}}, socket) do
    {:noreply,
     socket
     |> assign(:search, search)
     |> assign(:page, 1)
     |> load_audio_class_groups()}
  end

  @impl true
  def handle_event(
        "filter_audio_class_groups_table",
        %{"audio_class_group_filters" => filters},
        socket
      ) do
    {:noreply,
     socket
     |> assign(:audio_class_group_filters, normalize_audio_class_group_filters(filters))
     |> assign(:page, 1)
     |> load_audio_class_groups()}
  end

  @impl true
  def handle_event("clear_audio_class_group_filters", _params, socket) do
    {:noreply,
     socket
     |> assign(:audio_class_group_filters, default_audio_class_group_filters())
     |> assign(:page, 1)
     |> load_audio_class_groups()}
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
     |> load_audio_class_groups()}
  end

  def handle_event("sort", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("page", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(:page, parse_page(page))
     |> load_audio_class_groups()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_audio_class_groups()}
  end

  def handle_event("per_page", %{"per_page" => per_page}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_audio_class_groups()}
  end

  defp save_audio_class_group(socket, :edit, params) do
    params = UserAuth.put_current_user_audit_attrs(params, socket, :update)

    case AudioClassGroupService.update_audio_class_group(socket.assigns.audio_class_group, params) do
      {:ok, _audio_class_group} ->
        {:noreply,
         socket
         |> put_flash(:info, "Audio class group updated successfully")
         |> load_audio_class_groups()
         |> push_patch(to: ~p"/audio_class_group")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_audio_class_group(socket, :new, params) do
    current_user_id = UserAuth.current_user_id(socket)

    params =
      params
      |> UserAuth.put_current_user_audit_attrs(socket, :create)
      |> Map.put("updated_by", current_user_id)

    case AudioClassGroupService.create_audio_class_group(params) do
      {:ok, _audio_class_group} ->
        {:noreply,
         socket
         |> put_flash(:info, "Audio class group created successfully")
         |> load_audio_class_groups()
         |> push_patch(to: ~p"/audio_class_group")}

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

  defp audio_class_group_form(assigns) do
    ~H"""
    <.form
      for={@form}
      id="audio-class-group-form"
      phx-change="validate"
      phx-submit="save"
      class="space-y-6"
    >
      <div class="hidden">
        <.input field={@form[:created_by]} type="number" />
        <.input field={@form[:updated_by]} type="number" />
        <.input field={@form[:status]} type="text" />
      </div>

      <div class="rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 sm:p-5">
        <.input
          field={@form[:category_type]}
          type="text"
          label="Category type"
          placeholder="e.g. The New Commandment"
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
          <.icon name="hero-check" class="size-5" /> Save Audio Class Group
        </.button>
      </footer>
    </.form>
    """
  end

  attr :audio_class_group, :any, required: true
  attr :audit_user_names, :map, required: true

  defp audio_class_group_view(assigns) do
    ~H"""
    <div class="grid gap-4 sm:grid-cols-2">
      <.detail label="Category Type" value={@audio_class_group.category_type} />
      <.detail label="Status" value={status_label(@audio_class_group.status)} />
      <.detail label="Maker" value={audit_name(@audit_user_names, @audio_class_group.created_by)} />
      <.detail label="Checker" value={audit_name(@audit_user_names, @audio_class_group.updated_by)} />
      <.detail label="Date Created" value={format_datetime(@audio_class_group.inserted_at)} />
      <.detail label="Last Modified" value={format_datetime(@audio_class_group.updated_at)} />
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

  defp load_audio_class_groups(socket) do
    audio_class_groups =
      AudioClassGroupService.list_audio_class_groups()
      |> Enum.reject(&deleted_status?(&1.status))
      |> filter_audio_class_groups(socket.assigns.search)
      |> apply_audio_class_group_filters(socket.assigns.audio_class_group_filters)
      |> sort_audio_class_groups(socket.assigns.sort_by, socket.assigns.sort_dir)

    total_count = length(audio_class_groups)
    total_pages = total_pages(total_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    page_audio_class_groups =
      audio_class_groups
      |> Enum.drop((page - 1) * socket.assigns.per_page)
      |> Enum.take(socket.assigns.per_page)

    socket
    |> assign(:filter_form, to_form(%{"q" => socket.assigns.search}, as: :filter))
    |> assign(
      :audio_class_group_filter_form,
      to_form(socket.assigns.audio_class_group_filters, as: :audio_class_group_filters)
    )
    |> assign(:total_count, total_count)
    |> assign(:total_pages, total_pages)
    |> assign(:page, page)
    |> assign(
      :per_page_form,
      to_form(%{"value" => Integer.to_string(socket.assigns.per_page)}, as: :per_page)
    )
    |> assign(:audit_user_names, audit_user_names(page_audio_class_groups))
    |> stream(:audio_class_groups, page_audio_class_groups, reset: true)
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

  defp filter_audio_class_groups(audio_class_groups, search) do
    search = search |> to_string() |> String.trim() |> String.downcase()

    if search == "" do
      audio_class_groups
    else
      Enum.filter(audio_class_groups, fn audio_class_group ->
        [
          audio_class_group.category_type,
          audio_class_group.created_by,
          audio_class_group.updated_by,
          audio_class_group.status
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

  defp apply_audio_class_group_filters(audio_class_groups, filters) do
    filters = normalize_audio_class_group_filters(filters)

    audio_class_groups
    |> filter_by_audio_class_group_status(filters["status"])
    |> filter_by_created_from(filters["from_date"])
    |> filter_by_created_to(filters["to_date"])
  end

  defp filter_by_audio_class_group_status(audio_class_groups, "active") do
    Enum.filter(audio_class_groups, &active_status?(&1.status))
  end

  defp filter_by_audio_class_group_status(audio_class_groups, "inactive") do
    Enum.reject(audio_class_groups, &active_status?(&1.status))
  end

  defp filter_by_audio_class_group_status(audio_class_groups, _status), do: audio_class_groups

  defp filter_by_created_from(audio_class_groups, ""), do: audio_class_groups
  defp filter_by_created_from(audio_class_groups, nil), do: audio_class_groups

  defp filter_by_created_from(audio_class_groups, date_string) do
    case Date.from_iso8601(date_string) do
      {:ok, date} ->
        Enum.filter(audio_class_groups, fn record ->
          record.inserted_at
          |> date_from_datetime()
          |> case do
            nil -> false
            inserted_date -> Date.compare(inserted_date, date) != :lt
          end
        end)

      {:error, _reason} ->
        audio_class_groups
    end
  end

  defp filter_by_created_to(audio_class_groups, ""), do: audio_class_groups
  defp filter_by_created_to(audio_class_groups, nil), do: audio_class_groups

  defp filter_by_created_to(audio_class_groups, date_string) do
    case Date.from_iso8601(date_string) do
      {:ok, date} ->
        Enum.filter(audio_class_groups, fn record ->
          record.inserted_at
          |> date_from_datetime()
          |> case do
            nil -> false
            inserted_date -> Date.compare(inserted_date, date) != :gt
          end
        end)

      {:error, _reason} ->
        audio_class_groups
    end
  end

  defp default_audio_class_group_filters do
    %{
      "status" => "all",
      "from_date" => "",
      "to_date" => ""
    }
  end

  defp normalize_audio_class_group_filters(filters) do
    filters = filters || %{}

    default_audio_class_group_filters()
    |> Map.merge(%{
      "status" =>
        normalize_filter_value(Map.get(filters, "status"), ~w(all active inactive), "all"),
      "from_date" => normalize_date_filter(Map.get(filters, "from_date")),
      "to_date" => normalize_date_filter(Map.get(filters, "to_date"))
    })
  end

  defp normalize_filter_value(value, allowed_values, default) do
    value = to_string(value || "")

    if value in allowed_values, do: value, else: default
  end

  defp normalize_date_filter(value) do
    value = value |> to_string() |> String.trim()

    case Date.from_iso8601(value) do
      {:ok, _date} -> value
      {:error, _reason} -> ""
    end
  end

  defp date_from_datetime(nil), do: nil
  defp date_from_datetime(%DateTime{} = datetime), do: DateTime.to_date(datetime)
  defp date_from_datetime(%NaiveDateTime{} = datetime), do: NaiveDateTime.to_date(datetime)

  defp sort_audio_class_groups(audio_class_groups, sort_by, sort_dir) do
    sorted = Enum.sort_by(audio_class_groups, &sort_value(&1, sort_by))
    if sort_dir == "desc", do: Enum.reverse(sorted), else: sorted
  end

  defp sort_value(audio_class_group, "category_type"),
    do: normalize(audio_class_group.category_type)

  defp sort_value(audio_class_group, "created_by"), do: audio_class_group.created_by || 0
  defp sort_value(audio_class_group, "updated_by"), do: audio_class_group.updated_by || 0
  defp sort_value(audio_class_group, "status"), do: normalize(audio_class_group.status)

  defp sort_value(audio_class_group, "inserted_at"),
    do: audio_class_group.inserted_at || ~U[1970-01-01 00:00:00Z]

  defp sort_value(audio_class_group, "updated_at"),
    do: audio_class_group.updated_at || ~U[1970-01-01 00:00:00Z]

  defp sort_value(audio_class_group, _sort_by), do: audio_class_group.id || 0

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
      "" -> "AC"
      value -> value
    end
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

  defp modal_subtitle(:new), do: "Create a audio class group without leaving the list."
  defp modal_subtitle(:edit), do: "Update the audio class group; checker is set from your login."
  defp modal_subtitle(:view), do: "Review the audio class group and audit fields."
  defp modal_subtitle(_action), do: nil

  defp modal_icon(:new), do: "hero-plus"
  defp modal_icon(:edit), do: "hero-pencil-square"
  defp modal_icon(:view), do: "hero-eye"
  defp modal_icon(_action), do: "hero-window"

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value
end
