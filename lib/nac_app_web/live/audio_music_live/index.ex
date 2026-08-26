defmodule NacAppWeb.AudioMusicLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.AudioClassGroupService
  alias NacApp.AudioMusicService
  alias NacApp.AudioMusicService.AudioMusic
  alias NacApp.User
  alias NacAppWeb.UserAuth

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 200, 500, 1000, 2000, 5000, 10000]
  @sortable_fields ~w(category_type_id pdf_file audio_file video_file created_by updated_by status inserted_at updated_at)

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.record_modal
        :if={@live_action in [:new, :edit, :view]}
        title={@page_title}
        subtitle={modal_subtitle(@live_action)}
        icon={modal_icon(@live_action)}
        return_to={~p"/audio_music_management"}
        wide={@live_action != :view}
      >
        <%= if @live_action == :view do %>
          <.audio_music_view
            audio_music={@audio_music}
            audit_user_names={@audit_user_names}
            category_names={@category_names}
          />
        <% else %>
          <.audio_music_form
            form={@form}
            return_to={~p"/audio_music_management"}
            category_options={@category_options}
            pdf_upload={@uploads.pdf_file}
            audio_upload={@uploads.audio_file}
            video_upload={@uploads.video_file}
          />
        <% end %>
      </.record_modal>

      <main
        id="audio-music-index-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="w-full">
          <div class="page-header flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h2 class="main-content-title text-3xl font-extrabold tracking-normal text-[#11152b]">
                Audio Management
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
                <li class="text-[#5f6682]">Audio Files</li>
              </ol>
            </div>

            <.link
              patch={~p"/audio_music_management/new"}
              class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/20"
            >
              <.icon name="hero-plus" class="size-5" /> New Audio
            </.link>
          </div>

          <div class="mt-7 overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
            <div class="flex flex-col gap-4 border-b border-[#eef0f7] px-5 py-5 xl:flex-row xl:items-center xl:justify-between">
              <div>
                <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                  Audio management
                </p>
                <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">
                  Audio file maintenance
                </h3>
              </div>

              <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
                <.form
                  for={@filter_form}
                  id="audio-music-search-form"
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
                    placeholder="Search audio files..."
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
              for={@audio_music_filter_form}
              id="audio-music-filter-form"
              phx-change="filter_audio_music_table"
              class="grid gap-3 border-b border-[#eef0f7] bg-[#fbfcff] px-5 py-4 lg:grid-cols-[1fr_1fr_1fr_1fr_auto]"
            >
              <.input
                field={@audio_music_filter_form[:category_type_id]}
                type="select"
                label="Category"
                options={[{"All categories", "all"} | @category_options]}
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
              <.input
                field={@audio_music_filter_form[:status]}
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
                field={@audio_music_filter_form[:from_date]}
                type="date"
                label="Created from"
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
              <.input
                field={@audio_music_filter_form[:to_date]}
                type="date"
                label="Created to"
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
              <div class="flex items-end">
                <button
                  id="audio-music-clear-filters"
                  type="button"
                  phx-click="clear_audio_music_filters"
                  class="inline-flex w-full items-center justify-center gap-2 rounded-lg border border-[#dde2ef] bg-white px-4 py-3 text-sm font-extrabold text-[#5261d6] transition hover:bg-[#f7f8ff]"
                >
                  <.icon name="hero-x-mark" class="size-5" /> Clear
                </button>
              </div>
            </.form>

            <div class="max-w-full overflow-x-auto">
              <table id="audio-music-table" class="w-full min-w-[74rem] text-left text-sm">
                <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                  <tr>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="category_type_id"
                        label="Category"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="pdf_file"
                        label="PDF"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="audio_file"
                        label="Audio"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">
                      <.sort_button
                        field="video_file"
                        label="Video"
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
                        field="status"
                        label="Status"
                        sort_by={@sort_by}
                        sort_dir={@sort_dir}
                      />
                    </th>
                    <th class="px-5 py-4">Action</th>
                  </tr>
                </thead>
                <tbody id="audio-music" phx-update="stream" class="divide-y divide-[#eef0f7]">
                  <tr id="audio-music-empty" class="hidden only:table-row">
                    <td colspan="9" class="px-5 py-12 text-center text-sm font-bold text-[#8b92ad]">
                      No audio records found.
                    </td>
                  </tr>
                  <tr
                    :for={{id, audio_music} <- @streams.audio_music}
                    id={id}
                    class="transition hover:bg-[#fafbff]"
                  >
                    <td class="px-5 py-4">
                      <div class="flex items-center gap-3">
                        <span class="grid size-10 shrink-0 place-items-center rounded-full bg-[#eef1ff] text-sm font-extrabold text-[#5261d6]">
                          {initials(category_name(@category_names, audio_music.category_type_id))}
                        </span>
                        <div>
                          <p class="font-extrabold text-[#151936]">
                            {category_name(@category_names, audio_music.category_type_id)}
                          </p>
                          <p class="mt-0.5 text-xs font-semibold text-[#8b92ad]">
                            ID #{audio_music.id}
                          </p>
                        </div>
                      </div>
                    </td>
                    <td class="px-5 py-4"><.file_link path={audio_music.pdf_file} label="PDF" /></td>
                    <td class="px-5 py-4">
                      <.audio_player path={audio_music.audio_file} compact />
                    </td>
                    <td class="px-5 py-4">
                      <.video_player path={audio_music.video_file} compact />
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {audit_name(@audit_user_names, audio_music.created_by)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {audit_name(@audit_user_names, audio_music.updated_by)}
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {format_datetime(audio_music.inserted_at)}
                    </td>
                    <td class="px-5 py-4">
                      <span class={[
                        "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                        active_status?(audio_music.status) && "bg-[#eafaf0] text-[#159a50]",
                        !active_status?(audio_music.status) && "bg-[#eef4ff] text-[#4171d6]"
                      ]}>
                        {status_label(audio_music.status)}
                      </span>
                    </td>
                    <td class="px-5 py-4">
                      <details class="relative">
                        <summary class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white shadow-[0_10px_20px_rgba(82,97,214,0.2)] transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden">
                          Options <.icon name="hero-chevron-down" class="size-4" />
                        </summary>
                        <div class="absolute right-0 z-20 mt-2 w-40 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                          <.link
                            patch={~p"/audio_music_management/#{audio_music}/view"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-eye" class="size-4" /> View
                          </.link>
                          <.link
                            patch={~p"/audio_music_management/#{audio_music}/edit"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-pencil-square" class="size-4" /> Edit
                          </.link>
                          <.link
                            :if={active_status?(audio_music.status)}
                            phx-click="deactivate"
                            phx-value-id={audio_music.id}
                            data-confirm="Hide this audio record from the landing page?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#d88400] transition hover:bg-[#fff7e8]"
                          >
                            <.icon name="hero-eye-slash" class="size-4" /> Hide
                          </.link>
                          <.link
                            :if={!active_status?(audio_music.status)}
                            phx-click="active"
                            phx-value-id={audio_music.id}
                            data-confirm="Show this audio record on the landing page?"
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#159a50] transition hover:bg-[#eafaf0]"
                          >
                            <.icon name="hero-eye" class="size-4" /> Show
                          </.link>
                          <.link
                            phx-click="delete"
                            phx-value-id={audio_music.id}
                            data-confirm="Delete this audio record?"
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
                id="audio-music-per-page-form"
                phx-change="per_page"
                class="flex items-center gap-2"
              >
                <label for="audio-music-per-page" class="text-sm font-bold text-[#727997]">
                  Rows
                </label>
                <select
                  id="audio-music-per-page"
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
                  id="audio-music-prev-page"
                  type="button"
                  phx-click="page"
                  phx-value-page={@page - 1}
                  disabled={@page <= 1}
                  class="inline-flex items-center gap-2 rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
                >
                  <.icon name="hero-chevron-left" class="size-4" /> Previous
                </button>
                <button
                  id="audio-music-next-page"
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
     |> assign(:page_title, "Audio Management")
     |> assign(:audio_music, nil)
     |> assign(:form, nil)
     |> assign(:audit_user_names, %{})
     |> assign(:category_options, category_options())
     |> assign(:category_names, category_names())
     |> assign(:search, "")
     |> assign(:audio_music_filters, default_audio_music_filters())
     |> assign(:sort_by, "inserted_at")
     |> assign(:sort_dir, "desc")
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> allow_upload(:pdf_file, accept: ~w(.pdf), max_entries: 1, max_file_size: 20_000_000)
     |> allow_upload(:audio_file,
       accept: ~w(.mp3 .wav),
       max_entries: 1,
       max_file_size: 50_000_000
     )
     |> allow_upload(:video_file,
       accept: ~w(.mp4 .mov .webm),
       max_entries: 1,
       max_file_size: 250_000_000
     )
     |> load_audio_music()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :new, _params) do
    audio_music = %AudioMusic{status: "D"}

    socket
    |> assign(:page_title, "Create Audio")
    |> assign(:audio_music, audio_music)
    |> assign(:form, to_form(AudioMusicService.change_audio_music(audio_music)))
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    audio_music = AudioMusicService.get_audio_music!(id)

    socket
    |> assign(:page_title, "Edit Audio")
    |> assign(:audio_music, audio_music)
    |> merge_audit_user_names([audio_music])
    |> assign(:form, to_form(AudioMusicService.change_audio_music(audio_music)))
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    audio_music = AudioMusicService.get_audio_music!(id)

    socket
    |> assign(:page_title, "View Audio")
    |> assign(:audio_music, audio_music)
    |> merge_audit_user_names([audio_music])
    |> assign(:form, nil)
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Audio Management")
    |> assign(:audio_music, nil)
    |> assign(:form, nil)
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    {:ok, _} = AudioMusicService.soft_delete_audio_music(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Audio record deleted successfully")
     |> load_audio_music()}
  end

  @impl true
  def handle_event("active", %{"id" => id}, socket) do
    {:ok, _} = AudioMusicService.activate_audio_music(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Audio record will show on the landing page")
     |> load_audio_music()}
  end

  @impl true
  def handle_event("deactivate", %{"id" => id}, socket) do
    {:ok, _} = AudioMusicService.deactivate_audio_music(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "Audio record hidden from the landing page")
     |> load_audio_music()}
  end

  @impl true
  def handle_event("validate", %{"audio_music" => params}, socket) do
    changeset = AudioMusicService.change_audio_music(socket.assigns.audio_music, params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"audio_music" => params}, socket) do
    save_audio_music(socket, socket.assigns.live_action, params)
  end

  @impl true
  def handle_event("search", %{"filter" => %{"q" => search}}, socket) do
    {:noreply,
     socket
     |> assign(:search, search)
     |> assign(:page, 1)
     |> load_audio_music()}
  end

  @impl true
  def handle_event("filter_audio_music_table", %{"audio_music_filters" => filters}, socket) do
    {:noreply,
     socket
     |> assign(:audio_music_filters, normalize_audio_music_filters(filters))
     |> assign(:page, 1)
     |> load_audio_music()}
  end

  @impl true
  def handle_event("clear_audio_music_filters", _params, socket) do
    {:noreply,
     socket
     |> assign(:audio_music_filters, default_audio_music_filters())
     |> assign(:page, 1)
     |> load_audio_music()}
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
     |> load_audio_music()}
  end

  def handle_event("sort", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("page", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(:page, parse_page(page))
     |> load_audio_music()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_audio_music()}
  end

  def handle_event("per_page", %{"per_page" => per_page}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_audio_music()}
  end

  defp save_audio_music(socket, :edit, params) do
    if uploads_in_progress?(socket) do
      {:noreply,
       put_flash(socket, :error, "Please wait for the selected files to finish uploading.")}
    else
      update_audio_music(socket, params)
    end
  end

  defp save_audio_music(socket, :new, params) do
    if uploads_in_progress?(socket) do
      {:noreply,
       put_flash(socket, :error, "Please wait for the selected files to finish uploading.")}
    else
      create_audio_music(socket, params)
    end
  end

  defp update_audio_music(socket, params) do
    params =
      socket
      |> put_uploaded_files(params)
      |> UserAuth.put_current_user_audit_attrs(socket, :update)

    case AudioMusicService.update_audio_music(socket.assigns.audio_music, params) do
      {:ok, _audio_music} ->
        {:noreply,
         socket
         |> put_flash(:info, "Audio record updated successfully")
         |> load_audio_music()
         |> push_patch(to: ~p"/audio_music_management")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp create_audio_music(socket, params) do
    current_user_id = UserAuth.current_user_id(socket)

    params =
      socket
      |> put_uploaded_files(params)
      |> UserAuth.put_current_user_audit_attrs(socket, :create)
      |> Map.put("updated_by", current_user_id)

    case AudioMusicService.create_audio_music(params) do
      {:ok, _audio_music} ->
        {:noreply,
         socket
         |> put_flash(:info, "Audio record created successfully")
         |> load_audio_music()
         |> push_patch(to: ~p"/audio_music_management")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp uploads_in_progress?(socket) do
    Enum.any?([:pdf_file, :audio_file, :video_file], fn upload_name ->
      {_completed_entries, in_progress_entries} = uploaded_entries(socket, upload_name)
      in_progress_entries != []
    end)
  end

  defp put_uploaded_files(socket, params) do
    params
    |> put_uploaded_file(socket, :pdf_file, "pdf")
    |> put_uploaded_file(socket, :audio_file, "audio")
    |> put_uploaded_file(socket, :video_file, "video")
  end

  defp put_uploaded_file(params, socket, upload_name, folder) do
    uploaded_paths =
      consume_uploaded_entries(socket, upload_name, fn %{path: path}, entry ->
        upload_dir =
          Path.join([:code.priv_dir(:nac_app), "static", "uploads", "audio_music", folder])

        File.mkdir_p!(upload_dir)

        filename = "#{Ecto.UUID.generate()}#{Path.extname(entry.client_name)}"
        destination = Path.join(upload_dir, filename)
        File.cp!(path, destination)

        {:ok, "/uploads/audio_music/#{folder}/#{filename}"}
      end)

    case uploaded_paths do
      [uploaded_path | _] -> Map.put(params, Atom.to_string(upload_name), uploaded_path)
      [] -> params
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
  attr :category_options, :list, required: true
  attr :pdf_upload, :any, required: true
  attr :audio_upload, :any, required: true
  attr :video_upload, :any, required: true

  defp audio_music_form(assigns) do
    ~H"""
    <.form
      for={@form}
      id="audio-music-form"
      phx-change="validate"
      phx-submit="save"
      class="space-y-6"
    >
      <div class="hidden">
        <.input field={@form[:created_by]} type="number" />
        <.input field={@form[:updated_by]} type="number" />
        <.input field={@form[:status]} type="text" />
        <.input field={@form[:pdf_file]} type="text" />
        <.input field={@form[:audio_file]} type="text" />
        <.input field={@form[:video_file]} type="text" />
      </div>

      <div class="grid gap-4 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 sm:p-5">
        <.input
          field={@form[:category_type_id]}
          type="select"
          label="Category type"
          prompt="Choose category"
          options={@category_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#159a50] focus:ring-4 focus:ring-[#159a50]/15"
        />

        <div class="grid gap-4 lg:grid-cols-3">
          <.upload_field
            label="PDF file (optional)"
            upload={@pdf_upload}
            current_path={current_path(@form, :pdf_file)}
          />
          <.upload_field
            label="Audio file"
            upload={@audio_upload}
            current_path={current_path(@form, :audio_file)}
          />
          <.upload_field
            label="Video file (optional)"
            upload={@video_upload}
            current_path={current_path(@form, :video_file)}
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
          <.icon name="hero-check" class="size-5" /> Save Audio
        </.button>
      </footer>
    </.form>
    """
  end

  attr :label, :string, required: true
  attr :upload, :any, required: true
  attr :current_path, :any, default: nil

  defp upload_field(assigns) do
    ~H"""
    <div class="rounded-lg border border-[#dce3ef] bg-white p-4">
      <label class="text-sm font-extrabold text-[#11152b]">{@label}</label>
      <.live_file_input
        upload={@upload}
        class="mt-3 block w-full cursor-pointer rounded-lg border border-dashed border-[#c8d0e4] bg-[#f8faff] px-3 py-3 text-sm font-semibold text-[#626987] file:mr-3 file:rounded-md file:border-0 file:bg-[#5261d6] file:px-3 file:py-2 file:text-sm file:font-extrabold file:text-white"
      />
      <p :if={@current_path} class="mt-3 truncate text-xs font-bold text-[#5261d6]">
        Current:
        <a href={@current_path} target="_blank" class="underline">{Path.basename(@current_path)}</a>
      </p>
      <div :for={entry <- @upload.entries} class="mt-3 text-xs font-bold text-[#626987]">
        {entry.client_name}
      </div>
      <p :for={err <- upload_errors(@upload)} class="mt-2 text-xs font-bold text-red-600">
        {upload_error_to_string(err)}
      </p>
    </div>
    """
  end

  attr :audio_music, :any, required: true
  attr :audit_user_names, :map, required: true
  attr :category_names, :map, required: true

  defp audio_music_view(assigns) do
    ~H"""
    <div class="grid gap-4 sm:grid-cols-2">
      <.detail
        label="Category Type"
        value={category_name(@category_names, @audio_music.category_type_id)}
      />
      <.detail label="PDF File" value={@audio_music.pdf_file} link />
      <div class="rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4">
        <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#8b92ad]">
          Audio File
        </p>
        <div class="mt-3">
          <.audio_player path={@audio_music.audio_file} />
        </div>
      </div>
      <div class="rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 sm:col-span-2">
        <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#8b92ad]">
          Video File
        </p>
        <div class="mt-3">
          <.video_player path={@audio_music.video_file} />
        </div>
      </div>
      <.detail label="Status" value={status_label(@audio_music.status)} />
      <.detail label="Maker" value={audit_name(@audit_user_names, @audio_music.created_by)} />
      <.detail label="Checker" value={audit_name(@audit_user_names, @audio_music.updated_by)} />
      <.detail label="Date Created" value={format_datetime(@audio_music.inserted_at)} />
      <.detail label="Last Modified" value={format_datetime(@audio_music.updated_at)} />
    </div>
    """
  end

  attr :label, :string, required: true
  attr :value, :any, required: true
  attr :link, :boolean, default: false

  defp detail(assigns) do
    ~H"""
    <div class="rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4">
      <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#8b92ad]">{@label}</p>
      <p class="mt-2 text-sm font-extrabold text-[#11152b]">
        <%= if @link and !blank?(@value) do %>
          <a href={@value} target="_blank" class="text-[#5261d6] underline">
            {Path.basename(@value)}
          </a>
        <% else %>
          {blank(@value)}
        <% end %>
      </p>
    </div>
    """
  end

  attr :path, :any, required: true
  attr :label, :string, required: true

  defp file_link(assigns) do
    ~H"""
    <%= if blank?(@path) do %>
      <span class="font-semibold text-[#8b92ad]">-</span>
    <% else %>
      <a
        href={@path}
        target="_blank"
        class="inline-flex items-center gap-2 rounded-full bg-[#f5f7ff] px-3 py-2 text-xs font-extrabold text-[#5261d6] transition hover:bg-[#eef1ff]"
      >
        <.icon name="hero-arrow-top-right-on-square" class="size-4" /> {@label}
      </a>
    <% end %>
    """
  end

  attr :path, :any, required: true
  attr :compact, :boolean, default: false

  defp audio_player(assigns) do
    ~H"""
    <%= if blank?(@path) do %>
      <span class="font-semibold text-[#8b92ad]">-</span>
    <% else %>
      <div class={[@compact && "min-w-64", !@compact && "space-y-3"]}>
        <audio controls preload="metadata" class="h-10 w-full max-w-md">
          <source src={@path} />
        </audio>
        <a
          href={@path}
          download
          class="mt-2 inline-flex items-center gap-2 rounded-full bg-[#f5f7ff] px-3 py-2 text-xs font-extrabold text-[#5261d6] transition hover:bg-[#eef1ff]"
        >
          <.icon name="hero-arrow-down-tray" class="size-4" /> Download
        </a>
      </div>
    <% end %>
    """
  end

  attr :path, :any, required: true
  attr :compact, :boolean, default: false

  defp video_player(assigns) do
    ~H"""
    <%= if blank?(@path) do %>
      <span class="font-semibold text-[#8b92ad]">-</span>
    <% else %>
      <div class={[@compact && "min-w-72", !@compact && "space-y-3"]}>
        <video
          controls
          preload="metadata"
          class={[
            @compact && "h-24 w-44",
            !@compact && "max-h-80 w-full max-w-2xl",
            "rounded-lg bg-black"
          ]}
        >
          <source src={@path} />
        </video>
        <a
          href={@path}
          download
          class="mt-2 inline-flex items-center gap-2 rounded-full bg-[#f5f7ff] px-3 py-2 text-xs font-extrabold text-[#5261d6] transition hover:bg-[#eef1ff]"
        >
          <.icon name="hero-arrow-down-tray" class="size-4" /> Download
        </a>
      </div>
    <% end %>
    """
  end

  defp load_audio_music(socket) do
    category_names = category_names()

    audio_music =
      AudioMusicService.list_audio_musics()
      |> Enum.reject(&deleted_status?(&1.status))
      |> filter_audio_music(socket.assigns.search, category_names)
      |> apply_audio_music_filters(socket.assigns.audio_music_filters)
      |> sort_audio_music(socket.assigns.sort_by, socket.assigns.sort_dir, category_names)

    total_count = length(audio_music)
    total_pages = total_pages(total_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    page_audio_music =
      audio_music
      |> Enum.drop((page - 1) * socket.assigns.per_page)
      |> Enum.take(socket.assigns.per_page)

    socket
    |> assign(:filter_form, to_form(%{"q" => socket.assigns.search}, as: :filter))
    |> assign(
      :audio_music_filter_form,
      to_form(socket.assigns.audio_music_filters, as: :audio_music_filters)
    )
    |> assign(:total_count, total_count)
    |> assign(:total_pages, total_pages)
    |> assign(:page, page)
    |> assign(
      :per_page_form,
      to_form(%{"value" => Integer.to_string(socket.assigns.per_page)}, as: :per_page)
    )
    |> assign(:category_options, category_options())
    |> assign(:category_names, category_names)
    |> assign(:audit_user_names, audit_user_names(page_audio_music))
    |> stream(:audio_music, page_audio_music, reset: true)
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

  defp category_options do
    AudioClassGroupService.list_audio_class_groups()
    |> Enum.reject(&deleted_status?(&1.status))
    |> Enum.map(&{&1.category_type, &1.id})
  end

  defp category_names do
    AudioClassGroupService.list_audio_class_groups()
    |> Map.new(&{&1.id, &1.category_type})
  end

  defp category_name(_names, nil), do: "-"
  defp category_name(names, id), do: Map.get(names, id, "Category #{id}")

  defp filter_audio_music(audio_music, search, category_names) do
    search = search |> to_string() |> String.trim() |> String.downcase()

    if search == "" do
      audio_music
    else
      Enum.filter(audio_music, fn record ->
        [
          category_name(category_names, record.category_type_id),
          record.pdf_file,
          record.audio_file,
          record.video_file,
          record.created_by,
          record.updated_by,
          record.status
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

  defp apply_audio_music_filters(audio_music, filters) do
    filters = normalize_audio_music_filters(filters)

    audio_music
    |> filter_by_audio_music_category(filters["category_type_id"])
    |> filter_by_audio_music_status(filters["status"])
    |> filter_by_created_from(filters["from_date"])
    |> filter_by_created_to(filters["to_date"])
  end

  defp filter_by_audio_music_category(audio_music, "all"), do: audio_music
  defp filter_by_audio_music_category(audio_music, ""), do: audio_music
  defp filter_by_audio_music_category(audio_music, nil), do: audio_music

  defp filter_by_audio_music_category(audio_music, category_type_id) do
    case Integer.parse(to_string(category_type_id)) do
      {id, ""} -> Enum.filter(audio_music, &(&1.category_type_id == id))
      _ -> audio_music
    end
  end

  defp filter_by_audio_music_status(audio_music, "active") do
    Enum.filter(audio_music, &active_status?(&1.status))
  end

  defp filter_by_audio_music_status(audio_music, "inactive") do
    Enum.reject(audio_music, &active_status?(&1.status))
  end

  defp filter_by_audio_music_status(audio_music, _status), do: audio_music

  defp filter_by_created_from(audio_music, ""), do: audio_music
  defp filter_by_created_from(audio_music, nil), do: audio_music

  defp filter_by_created_from(audio_music, date_string) do
    case Date.from_iso8601(date_string) do
      {:ok, date} ->
        Enum.filter(audio_music, fn record ->
          record.inserted_at
          |> date_from_datetime()
          |> case do
            nil -> false
            inserted_date -> Date.compare(inserted_date, date) != :lt
          end
        end)

      {:error, _reason} ->
        audio_music
    end
  end

  defp filter_by_created_to(audio_music, ""), do: audio_music
  defp filter_by_created_to(audio_music, nil), do: audio_music

  defp filter_by_created_to(audio_music, date_string) do
    case Date.from_iso8601(date_string) do
      {:ok, date} ->
        Enum.filter(audio_music, fn record ->
          record.inserted_at
          |> date_from_datetime()
          |> case do
            nil -> false
            inserted_date -> Date.compare(inserted_date, date) != :gt
          end
        end)

      {:error, _reason} ->
        audio_music
    end
  end

  defp default_audio_music_filters do
    %{
      "category_type_id" => "all",
      "status" => "all",
      "from_date" => "",
      "to_date" => ""
    }
  end

  defp normalize_audio_music_filters(filters) do
    filters = filters || %{}

    default_audio_music_filters()
    |> Map.merge(%{
      "category_type_id" => normalize_category_filter(Map.get(filters, "category_type_id")),
      "status" =>
        normalize_filter_value(Map.get(filters, "status"), ~w(all active inactive), "all"),
      "from_date" => normalize_date_filter(Map.get(filters, "from_date")),
      "to_date" => normalize_date_filter(Map.get(filters, "to_date"))
    })
  end

  defp normalize_category_filter(value) do
    value = value |> to_string() |> String.trim()

    case Integer.parse(value) do
      {id, ""} when id > 0 -> value
      _ -> "all"
    end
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

  defp sort_audio_music(audio_music, sort_by, sort_dir, category_names) do
    sorted = Enum.sort_by(audio_music, &sort_value(&1, sort_by, category_names))
    if sort_dir == "desc", do: Enum.reverse(sorted), else: sorted
  end

  defp sort_value(audio_music, "category_type_id", category_names),
    do: normalize(category_name(category_names, audio_music.category_type_id))

  defp sort_value(audio_music, "pdf_file", _category_names), do: normalize(audio_music.pdf_file)

  defp sort_value(audio_music, "audio_file", _category_names),
    do: normalize(audio_music.audio_file)

  defp sort_value(audio_music, "video_file", _category_names),
    do: normalize(audio_music.video_file)

  defp sort_value(audio_music, "created_by", _category_names), do: audio_music.created_by || 0
  defp sort_value(audio_music, "updated_by", _category_names), do: audio_music.updated_by || 0
  defp sort_value(audio_music, "status", _category_names), do: normalize(audio_music.status)

  defp sort_value(audio_music, "inserted_at", _category_names),
    do: audio_music.inserted_at || ~U[1970-01-01 00:00:00Z]

  defp sort_value(audio_music, "updated_at", _category_names),
    do: audio_music.updated_at || ~U[1970-01-01 00:00:00Z]

  defp sort_value(audio_music, _sort_by, _category_names), do: audio_music.id || 0

  defp normalize(value), do: value |> to_string() |> String.downcase()

  defp current_path(form, field) do
    form[field].value
    |> case do
      nil -> nil
      "" -> nil
      value -> value
    end
  end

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
      "" -> "AM"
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

  defp upload_error_to_string(:too_large), do: "The selected file is too large."
  defp upload_error_to_string(:too_many_files), do: "Select only one file."
  defp upload_error_to_string(:not_accepted), do: "This file type is not allowed."
  defp upload_error_to_string(error), do: "Upload error: #{inspect(error)}"

  defp modal_subtitle(:new), do: "Create an audio record without leaving the list."
  defp modal_subtitle(:edit), do: "Update the audio record; checker is set from your login."
  defp modal_subtitle(:view), do: "Review the audio record and audit fields."
  defp modal_subtitle(_action), do: nil

  defp modal_icon(:new), do: "hero-plus"
  defp modal_icon(:edit), do: "hero-pencil-square"
  defp modal_icon(:view), do: "hero-eye"
  defp modal_icon(_action), do: "hero-window"

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value

  defp blank?(nil), do: true
  defp blank?(""), do: true
  defp blank?(_value), do: false
end
