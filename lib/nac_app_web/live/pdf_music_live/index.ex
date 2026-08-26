defmodule NacAppWeb.PdfMusicLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.PdfMusicService
  alias NacApp.PdfMusicService.PdfMusic
  alias NacApp.User
  alias NacAppWeb.UserAuth

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 200, 500, 1000, 2000, 5000, 10000]
  @sortable_fields ~w(province hymn_title pdf_music_copy created_by updated_by status inserted_at updated_at)

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.record_modal
        :if={@live_action in [:new, :edit, :view, :reject]}
        title={@page_title}
        subtitle={modal_subtitle(@live_action)}
        icon={modal_icon(@live_action)}
        return_to={~p"/pdf_music_management"}
        wide={@live_action not in [:view, :reject]}
      >
        <%= case @live_action do %>
          <% :view -> %>
            <.pdf_music_view pdf_music={@pdf_music} audit_user_names={@audit_user_names} />
          <% :reject -> %>
            <.reject_form
              form={@reject_form}
              pdf_music={@pdf_music}
              return_to={~p"/pdf_music_management"}
            />
          <% _ -> %>
            <.pdf_music_form
              form={@form}
              return_to={~p"/pdf_music_management"}
              upload={@uploads.pdf_music_copy}
            />
        <% end %>
      </.record_modal>

      <main
        id="pdf-music-index-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="w-full">
          <div class="page-header flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h2 class="main-content-title text-3xl font-extrabold tracking-normal text-[#11152b]">
                Listing PDF Music
              </h2>
              <ol class="breadcrumb mt-3 flex flex-wrap items-center gap-2 text-sm font-semibold text-[#8b92ad]">
                <li class="breadcrumb-item">
                  <.link
                    navigate={~p"/dashboard"}
                    class="text-[#5261d6] transition hover:text-[#10143b]"
                  >
                    Home
                  </.link>
                </li>
                <li class="text-[#c5cada]">/</li>
                <li class="breadcrumb-item active text-[#5f6682]" aria-current="page">
                  Music
                </li>
                <li class="text-[#c5cada]">/</li>
                <li class="breadcrumb-item active text-[#5f6682]" aria-current="page">
                  PDF Music List
                </li>
              </ol>
            </div>

            <div class="form-group">
              <.link
                patch={~p"/pdf_music_management/new"}
                class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/20"
              >
                <.icon name="hero-plus" class="size-5" /> New PDF Music
              </.link>
            </div>
          </div>

          <div class="row row-sm mt-7">
            <div class="col-lg-12">
              <div class="card custom-card overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
                <div class="card-body p-0">
                  <div class="flex flex-col gap-4 border-b border-[#eef0f7] px-5 py-5 xl:flex-row xl:items-center xl:justify-between">
                    <div>
                      <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                        PDF music management
                      </p>
                      <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">
                        PDF Music
                      </h3>
                    </div>

                    <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
                      <.form
                        for={@filter_form}
                        id="pdf-music-search-form"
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
                          placeholder="Search PDF music..."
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
                    for={@pdf_music_filter_form}
                    id="pdf-music-filter-form"
                    phx-change="filter_pdf_music_table"
                    class="grid gap-3 border-b border-[#eef0f7] bg-[#fbfcff] px-5 py-4 md:grid-cols-[1fr_1fr_1fr_auto]"
                  >
                    <.input
                      field={@pdf_music_filter_form[:status]}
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
                      field={@pdf_music_filter_form[:from_date]}
                      type="date"
                      label="Created from"
                      class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
                    />
                    <.input
                      field={@pdf_music_filter_form[:to_date]}
                      type="date"
                      label="Created to"
                      class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
                    />
                    <div class="flex items-end">
                      <button
                        id="pdf-music-clear-filters"
                        type="button"
                        phx-click="clear_pdf_music_filters"
                        class="inline-flex w-full items-center justify-center gap-2 rounded-lg border border-[#dde2ef] bg-white px-4 py-3 text-sm font-extrabold text-[#5261d6] transition hover:bg-[#f7f8ff]"
                      >
                        <.icon name="hero-x-mark" class="size-5" /> Clear
                      </button>
                    </div>
                  </.form>

                  <div class="table-responsive max-w-full overflow-x-auto">
                    <table
                      id="pdf-music-table"
                      class="table w-full min-w-[68rem] text-left text-sm text-nowrap text-md-nowrap table-striped mg-b-0"
                    >
                      <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                        <tr>
                          <th class="px-5 py-4">
                            <.sort_button
                              field="province"
                              label="Province"
                              sort_by={@sort_by}
                              sort_dir={@sort_dir}
                            />
                          </th>
                          <th class="px-5 py-4">
                            <.sort_button
                              field="hymn_title"
                              label="Hymn Title"
                              sort_by={@sort_by}
                              sort_dir={@sort_dir}
                            />
                          </th>
                          <th class="px-5 py-4">
                            <.sort_button
                              field="pdf_music_copy"
                              label="PDF Copy"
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
                      <tbody id="pdf-music" phx-update="stream" class="divide-y divide-[#eef0f7]">
                        <tr id="pdf-music-empty" class="hidden only:table-row">
                          <td
                            colspan="9"
                            class="px-5 py-12 text-center text-sm font-bold text-[#8b92ad]"
                          >
                            No PDF music found.
                          </td>
                        </tr>
                        <tr
                          :for={{id, pdf_music} <- @streams.pdf_music}
                          id={id}
                          class="transition hover:bg-[#fafbff]"
                        >
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {pdf_music.province}
                          </td>
                          <td class="px-5 py-4">
                            <div class="flex items-center gap-3">
                              <span class="grid size-10 shrink-0 place-items-center rounded-full bg-[#eef1ff] text-sm font-extrabold text-[#5261d6]">
                                {initials(pdf_music.hymn_title)}
                              </span>
                              <div>
                                <p class="font-extrabold text-[#151936]">{pdf_music.hymn_title}</p>
                                <p class="mt-0.5 text-xs font-semibold text-[#8b92ad]">
                                  ID #{pdf_music.id}
                                </p>
                              </div>
                            </div>
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            <.pdf_link path={pdf_music.pdf_music_copy} />
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {audit_name(@audit_user_names, pdf_music.created_by)}
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {audit_name(@audit_user_names, pdf_music.updated_by)}
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {format_datetime(pdf_music.inserted_at)}
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {format_datetime(pdf_music.updated_at)}
                          </td>
                          <td class="px-5 py-4">
                            <span class={[
                              "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                              approved_status?(pdf_music.status) && "bg-[#eafaf0] text-[#159a50]",
                              referred_status?(pdf_music.status) && "bg-[#fff7e8] text-[#d88400]",
                              pending_status?(pdf_music.status) && "bg-[#eef4ff] text-[#4171d6]"
                            ]}>
                              {status_label(pdf_music.status)}
                            </span>
                          </td>
                          <td class="px-5 py-4">
                            <details class="relative">
                              <summary class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white shadow-[0_10px_20px_rgba(82,97,214,0.2)] transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden">
                                Options <.icon name="hero-chevron-down" class="size-4" />
                              </summary>
                              <div class="absolute right-0 z-20 mt-2 w-40 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                                <.link
                                  patch={~p"/pdf_music_management/#{pdf_music}/view"}
                                  class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                                >
                                  <.icon name="hero-eye" class="size-4" /> View
                                </.link>
                                <.link
                                  patch={~p"/pdf_music_management/#{pdf_music}/edit"}
                                  class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                                >
                                  <.icon name="hero-pencil-square" class="size-4" /> Edit
                                </.link>
                                <.link
                                  :if={!approved_status?(pdf_music.status)}
                                  phx-click="approve"
                                  phx-value-id={pdf_music.id}
                                  data-confirm="Approve this PDF music?"
                                  class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#159a50] transition hover:bg-[#eafaf0]"
                                >
                                  <.icon name="hero-check-circle" class="size-4" /> Approve
                                </.link>
                                <.link
                                  :if={!referred_status?(pdf_music.status)}
                                  patch={~p"/pdf_music_management/#{pdf_music}/reject"}
                                  class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#d88400] transition hover:bg-[#fff7e8]"
                                >
                                  <.icon name="hero-arrow-uturn-left" class="size-4" /> Refer
                                </.link>
                              </div>
                            </details>
                          </td>
                        </tr>
                      </tbody>
                    </table>
                  </div>

                  <div class="flex flex-col gap-4 border-t border-[#eef0f7] px-5 py-4 sm:flex-row sm:items-center sm:justify-between">
                    <p class="text-sm font-bold text-[#727997]">
                      Showing page {@page} of {@total_pages}
                    </p>
                    <.form
                      for={@per_page_form}
                      id="pdf-music-per-page-form"
                      phx-change="per_page"
                      class="flex items-center gap-2"
                    >
                      <label for="pdf-music-per-page" class="text-sm font-bold text-[#727997]">
                        Rows
                      </label>
                      <select
                        id="pdf-music-per-page"
                        name="per_page[value]"
                        class="rounded-full border border-[#e2e6f3] bg-white px-3 py-2 text-sm font-extrabold text-[#5261d6] outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10"
                      >
                        <option
                          :for={size <- @per_page_options}
                          value={size}
                          selected={@per_page == size}
                        >
                          {size}
                        </option>
                      </select>
                    </.form>
                    <div class="flex items-center gap-2">
                      <button
                        id="pdf-music-prev-page"
                        type="button"
                        phx-click="page"
                        phx-value-page={@page - 1}
                        disabled={@page <= 1}
                        class="inline-flex items-center gap-2 rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
                      >
                        <.icon name="hero-chevron-left" class="size-4" /> Previous
                      </button>
                      <button
                        id="pdf-music-next-page"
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
     |> assign(:page_title, "Listing PDF Music")
     |> assign(:pdf_music, nil)
     |> assign(:form, nil)
     |> assign(:reject_form, nil)
     |> assign(:audit_user_names, %{})
     |> assign(:search, "")
     |> assign(:pdf_music_filters, default_pdf_music_filters())
     |> assign(:sort_by, "inserted_at")
     |> assign(:sort_dir, "desc")
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> allow_upload(:pdf_music_copy,
       accept: ~w(.pdf),
       max_entries: 1,
       max_file_size: 20_000_000
     )
     |> load_pdf_music()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :new, _params) do
    current_user_id = UserAuth.current_user_id(socket)

    pdf_music = %PdfMusic{
      status: "pending",
      created_by: current_user_id
    }

    socket
    |> assign(:page_title, "Create PDF Music")
    |> assign(:pdf_music, pdf_music)
    |> assign(:form, to_form(PdfMusicService.change_pdf_music(pdf_music)))
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    pdf_music = PdfMusicService.get_pdf_music!(id)

    socket
    |> assign(:page_title, "Edit PDF Music")
    |> assign(:pdf_music, pdf_music)
    |> merge_audit_user_names([pdf_music])
    |> assign(:form, to_form(PdfMusicService.change_pdf_music(pdf_music)))
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    pdf_music = PdfMusicService.get_pdf_music!(id)

    socket
    |> assign(:page_title, "View PDF Music")
    |> assign(:pdf_music, pdf_music)
    |> merge_audit_user_names([pdf_music])
    |> assign(:form, nil)
  end

  defp apply_action(socket, :reject, %{"id" => id}) do
    pdf_music = PdfMusicService.get_pdf_music!(id)

    socket
    |> assign(:page_title, "Refer PDF Music")
    |> assign(:pdf_music, pdf_music)
    |> merge_audit_user_names([pdf_music])
    |> assign(:form, nil)
    |> assign(:reject_form, to_form(rejection_changeset(%{}), as: :reject))
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Listing PDF Music")
    |> assign(:pdf_music, nil)
    |> assign(:form, nil)
    |> assign(:reject_form, nil)
  end

  @impl true
  def handle_event("approve", %{"id" => id}, socket) do
    {:ok, _} = PdfMusicService.approve_pdf_music(id, UserAuth.current_user_id(socket))

    {:noreply,
     socket
     |> put_flash(:info, "PDF music approved successfully")
     |> load_pdf_music()}
  end

  @impl true
  def handle_event("validate", %{"pdf_music" => params}, socket) do
    changeset = PdfMusicService.change_pdf_music(socket.assigns.pdf_music, params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"pdf_music" => params}, socket) do
    save_pdf_music(socket, socket.assigns.live_action, params)
  end

  @impl true
  def handle_event("validate_rejection", %{"reject" => params}, socket) do
    changeset = rejection_changeset(params)
    {:noreply, assign(socket, reject_form: to_form(changeset, as: :reject, action: :validate))}
  end

  @impl true
  def handle_event("save_rejection", %{"reject" => params}, socket) do
    changeset = rejection_changeset(params)

    if changeset.valid? do
      reason = Ecto.Changeset.get_field(changeset, :rejection_reason)

      {:ok, _} =
        PdfMusicService.reject_pdf_music(
          socket.assigns.pdf_music.id,
          UserAuth.current_user_id(socket),
          reason
        )

      {:noreply,
       socket
       |> put_flash(:info, "PDF music referred successfully")
       |> load_pdf_music()
       |> push_patch(to: ~p"/pdf_music_management")}
    else
      {:noreply, assign(socket, reject_form: to_form(changeset, as: :reject, action: :validate))}
    end
  end

  @impl true
  def handle_event("validate_upload", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("cancel-upload", %{"ref" => ref}, socket) do
    {:noreply, cancel_upload(socket, :pdf_music_copy, ref)}
  end

  @impl true
  def handle_event("search", %{"filter" => %{"q" => search}}, socket) do
    {:noreply,
     socket
     |> assign(:search, search)
     |> assign(:page, 1)
     |> load_pdf_music()}
  end

  @impl true
  def handle_event("filter_pdf_music_table", %{"pdf_music_filters" => filters}, socket) do
    {:noreply,
     socket
     |> assign(:pdf_music_filters, normalize_pdf_music_filters(filters))
     |> assign(:page, 1)
     |> load_pdf_music()}
  end

  @impl true
  def handle_event("clear_pdf_music_filters", _params, socket) do
    {:noreply,
     socket
     |> assign(:pdf_music_filters, default_pdf_music_filters())
     |> assign(:page, 1)
     |> load_pdf_music()}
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
     |> load_pdf_music()}
  end

  def handle_event("sort", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("page", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(:page, parse_page(page))
     |> load_pdf_music()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_pdf_music()}
  end

  def handle_event("per_page", %{"per_page" => per_page}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_pdf_music()}
  end

  defp save_pdf_music(socket, :edit, params) do
    params =
      socket
      |> put_uploaded_pdf_music_copy(params)
      |> Map.delete("rejection_reason")
      |> UserAuth.put_current_user_audit_attrs(socket, :update)

    case PdfMusicService.update_pdf_music(socket.assigns.pdf_music, params) do
      {:ok, _pdf_music} ->
        {:noreply,
         socket
         |> put_flash(:info, "PDF music updated successfully")
         |> load_pdf_music()
         |> push_patch(to: ~p"/pdf_music_management")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_pdf_music(socket, :new, params) do
    params =
      socket
      |> put_uploaded_pdf_music_copy(params)
      |> Map.delete("rejection_reason")
      |> UserAuth.put_current_user_audit_attrs(socket, :create)
      |> Map.put_new("status", "pending")

    case PdfMusicService.create_pdf_music(params) do
      {:ok, _pdf_music} ->
        {:noreply,
         socket
         |> put_flash(:info, "PDF music created successfully")
         |> load_pdf_music()
         |> push_patch(to: ~p"/pdf_music_management")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp put_uploaded_pdf_music_copy(socket, params) do
    uploaded_paths =
      consume_uploaded_entries(socket, :pdf_music_copy, fn %{path: path}, entry ->
        upload_dir = Path.join([:code.priv_dir(:nac_app), "static", "uploads", "pdf_music"])
        File.mkdir_p!(upload_dir)

        filename = "#{Ecto.UUID.generate()}#{Path.extname(entry.client_name)}"
        destination = Path.join(upload_dir, filename)
        File.cp!(path, destination)

        {:ok, "/uploads/pdf_music/#{filename}"}
      end)

    case uploaded_paths do
      [uploaded_path | _] -> Map.put(params, "pdf_music_copy", uploaded_path)
      [] -> params
    end
  end

  defp rejection_changeset(params) do
    {%{}, %{rejection_reason: :string}}
    |> Ecto.Changeset.cast(params, [:rejection_reason])
    |> Ecto.Changeset.validate_required([:rejection_reason])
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
  attr :upload, :any, required: true

  defp pdf_music_form(assigns) do
    ~H"""
    <.form
      for={@form}
      id="pdf-music-form"
      phx-change="validate"
      phx-submit="save"
      class="space-y-6"
    >
      <div class="hidden">
        <.input field={@form[:created_by]} type="number" />
        <.input field={@form[:updated_by]} type="number" />
        <.input field={@form[:status]} type="text" />
        <.input field={@form[:pdf_music_copy]} type="text" />
      </div>
      <div class="grid gap-5 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 sm:grid-cols-2 sm:p-5">
        <.input
          field={@form[:province]}
          type="text"
          label="Province"
          placeholder="e.g. Lusaka"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
        />
        <.input
          field={@form[:hymn_title]}
          type="text"
          label="Hymn title"
          placeholder="e.g. How Great Thou Art"
          autocomplete="off"
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#159a50] focus:ring-4 focus:ring-[#159a50]/15"
        />
        <div class="space-y-2">
          <label class="block text-sm font-bold text-[#313957]">PDF music copy</label>
          <.live_file_input
            upload={@upload}
            class="block w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] file:mr-4 file:rounded-full file:border-0 file:bg-[#5261d6] file:px-4 file:py-2 file:text-sm file:font-extrabold file:text-white hover:file:bg-[#3d49b2] focus:border-[#ff9818] focus:ring-4 focus:ring-[#ff9818]/15"
          />
          <p :if={current_pdf_path(@form)} class="text-xs font-bold text-[#727997]">
            Current file: {current_pdf_path(@form)}
          </p>
          <div :if={@upload.entries != []} id="pdf-music-upload-entries" class="grid gap-2">
            <div
              :for={entry <- @upload.entries}
              class="flex items-center justify-between gap-3 rounded-xl border border-[#edf0f7] bg-white px-4 py-3 text-sm font-bold text-[#626987]"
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
          <p
            :for={error <- upload_errors(@upload)}
            class="text-xs font-bold text-red-600"
          >
            {upload_error_to_string(error)}
          </p>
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
          <.icon name="hero-check" class="size-5" /> Save PDF Music
        </.button>
      </footer>
    </.form>
    """
  end

  attr :form, :any, required: true
  attr :pdf_music, :any, required: true
  attr :return_to, :string, required: true

  defp reject_form(assigns) do
    ~H"""
    <.form
      for={@form}
      id="pdf-music-reject-form"
      phx-change="validate_rejection"
      phx-submit="save_rejection"
      class="space-y-6"
    >
      <div class="rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4">
        <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#8b92ad]">
          Hymn title
        </p>
        <p class="mt-2 text-sm font-extrabold text-[#11152b]">
          {blank(@pdf_music.hymn_title)}
        </p>
      </div>

      <.input
        field={@form[:rejection_reason]}
        type="textarea"
        label="Referral reason"
        placeholder="State why this PDF music is being referred"
        class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#d88400] focus:ring-4 focus:ring-[#d88400]/15"
      />

      <footer class="flex flex-col-reverse gap-3 border-t border-[#edf0f7] pt-5 sm:flex-row sm:justify-end">
        <.link
          patch={@return_to}
          class="inline-flex items-center justify-center rounded-lg border border-[#dde2ef] bg-white px-5 py-3 text-sm font-extrabold text-[#313957] transition hover:bg-[#f7f9fc]"
        >
          Cancel
        </.link>
        <.button
          phx-disable-with="Referring..."
          variant="primary"
          class="inline-flex items-center justify-center gap-2 rounded-lg bg-[#d88400] px-5 py-3 text-sm font-extrabold text-white shadow-[0_12px_26px_rgba(216,132,0,0.22)] transition hover:-translate-y-0.5 hover:bg-[#b66f00]"
        >
          <.icon name="hero-arrow-uturn-left" class="size-5" /> Refer PDF Music
        </.button>
      </footer>
    </.form>
    """
  end

  attr :pdf_music, :any, required: true
  attr :audit_user_names, :map, required: true

  defp pdf_music_view(assigns) do
    ~H"""
    <div class="grid gap-4 sm:grid-cols-2">
      <.detail label="Province" value={@pdf_music.province} />
      <.detail label="Hymn Title" value={@pdf_music.hymn_title} />
      <div class="rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4">
        <p class="text-xs font-extrabold uppercase tracking-[0.14em] text-[#8b92ad]">
          PDF Music Copy
        </p>
        <p class="mt-2 text-sm font-extrabold text-[#11152b]">
          <.pdf_link path={@pdf_music.pdf_music_copy} />
        </p>
      </div>
      <.detail label="Referral Reason" value={@pdf_music.rejection_reason} />
      <.detail label="Status" value={status_label(@pdf_music.status)} />
      <.detail label="Maker" value={audit_name(@audit_user_names, @pdf_music.created_by)} />
      <.detail label="Checker" value={audit_name(@audit_user_names, @pdf_music.updated_by)} />
      <.detail label="Date Created" value={format_datetime(@pdf_music.inserted_at)} />
      <.detail label="Last Modified" value={format_datetime(@pdf_music.updated_at)} />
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
        class="inline-flex items-center gap-2 font-extrabold text-[#5261d6] transition hover:text-[#3d49b2]"
      >
        <.icon name="hero-document-text" class="size-4" /> Open PDF
      </a>
    <% end %>
    """
  end

  defp load_pdf_music(socket) do
    pdf_music =
      PdfMusicService.list_pdfmusics()
      |> filter_pdf_music(socket.assigns.search)
      |> apply_pdf_music_filters(socket.assigns.pdf_music_filters)
      |> sort_pdf_music(socket.assigns.sort_by, socket.assigns.sort_dir)

    total_count = length(pdf_music)
    total_pages = total_pages(total_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    page_pdf_music =
      pdf_music
      |> Enum.drop((page - 1) * socket.assigns.per_page)
      |> Enum.take(socket.assigns.per_page)

    socket
    |> assign(:filter_form, to_form(%{"q" => socket.assigns.search}, as: :filter))
    |> assign(
      :pdf_music_filter_form,
      to_form(socket.assigns.pdf_music_filters, as: :pdf_music_filters)
    )
    |> assign(:total_count, total_count)
    |> assign(:total_pages, total_pages)
    |> assign(:page, page)
    |> assign(
      :per_page_form,
      to_form(%{"value" => Integer.to_string(socket.assigns.per_page)}, as: :per_page)
    )
    |> assign(:audit_user_names, audit_user_names(page_pdf_music))
    |> stream(:pdf_music, page_pdf_music, reset: true)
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

  defp filter_pdf_music(pdf_music, search) do
    search = search |> to_string() |> String.trim() |> String.downcase()

    if search == "" do
      pdf_music
    else
      Enum.filter(pdf_music, fn record ->
        [
          record.province,
          record.hymn_title,
          record.pdf_music_copy,
          record.rejection_reason,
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

  defp apply_pdf_music_filters(pdf_music, filters) do
    filters = normalize_pdf_music_filters(filters)

    pdf_music
    |> filter_by_pdf_music_status(filters["status"])
    |> filter_by_created_from(filters["from_date"])
    |> filter_by_created_to(filters["to_date"])
  end

  defp filter_by_pdf_music_status(pdf_music, status)
       when status in ["pending", "approved", "referred"] do
    Enum.filter(pdf_music, &(&1.status == status))
  end

  defp filter_by_pdf_music_status(pdf_music, _status), do: pdf_music

  defp filter_by_created_from(pdf_music, ""), do: pdf_music
  defp filter_by_created_from(pdf_music, nil), do: pdf_music

  defp filter_by_created_from(pdf_music, date_string) do
    case Date.from_iso8601(date_string) do
      {:ok, date} ->
        Enum.filter(pdf_music, fn record ->
          record.inserted_at
          |> date_from_datetime()
          |> case do
            nil -> false
            inserted_date -> Date.compare(inserted_date, date) != :lt
          end
        end)

      {:error, _reason} ->
        pdf_music
    end
  end

  defp filter_by_created_to(pdf_music, ""), do: pdf_music
  defp filter_by_created_to(pdf_music, nil), do: pdf_music

  defp filter_by_created_to(pdf_music, date_string) do
    case Date.from_iso8601(date_string) do
      {:ok, date} ->
        Enum.filter(pdf_music, fn record ->
          record.inserted_at
          |> date_from_datetime()
          |> case do
            nil -> false
            inserted_date -> Date.compare(inserted_date, date) != :gt
          end
        end)

      {:error, _reason} ->
        pdf_music
    end
  end

  defp default_pdf_music_filters do
    %{
      "status" => "all",
      "from_date" => "",
      "to_date" => ""
    }
  end

  defp normalize_pdf_music_filters(filters) do
    filters = filters || %{}

    default_pdf_music_filters()
    |> Map.merge(%{
      "status" =>
        normalize_filter_value(
          Map.get(filters, "status"),
          ["all", "pending", "approved", "referred"],
          "all"
        ),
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

  defp sort_pdf_music(pdf_music, sort_by, sort_dir) do
    sorted = Enum.sort_by(pdf_music, &sort_value(&1, sort_by))

    if sort_dir == "desc", do: Enum.reverse(sorted), else: sorted
  end

  defp sort_value(pdf_music, "province"), do: normalize(pdf_music.province)
  defp sort_value(pdf_music, "hymn_title"), do: normalize(pdf_music.hymn_title)
  defp sort_value(pdf_music, "pdf_music_copy"), do: normalize(pdf_music.pdf_music_copy)
  defp sort_value(pdf_music, "created_by"), do: pdf_music.created_by || 0
  defp sort_value(pdf_music, "updated_by"), do: pdf_music.updated_by || 0
  defp sort_value(pdf_music, "status"), do: normalize(pdf_music.status)
  defp sort_value(pdf_music, "inserted_at"), do: pdf_music.inserted_at || ~U[1970-01-01 00:00:00Z]
  defp sort_value(pdf_music, "updated_at"), do: pdf_music.updated_at || ~U[1970-01-01 00:00:00Z]
  defp sort_value(pdf_music, _sort_by), do: pdf_music.id || 0

  defp normalize(value), do: value |> to_string() |> String.downcase()

  defp current_pdf_path(form) do
    form[:pdf_music_copy].value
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
      "" -> "P"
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

  defp approved_status?(status), do: status == "approved"
  defp referred_status?(status), do: status == "referred"
  defp pending_status?(status), do: status == "pending"

  defp status_label("approved"), do: "Approved"
  defp status_label("referred"), do: "Referred"
  defp status_label("pending"), do: "Pending"
  defp status_label(_status), do: "Pending"

  defp upload_error_to_string(:too_large), do: "The selected PDF is too large."
  defp upload_error_to_string(:too_many_files), do: "Select only one PDF file."
  defp upload_error_to_string(:not_accepted), do: "Only PDF files are allowed."
  defp upload_error_to_string(error), do: "Upload error: #{inspect(error)}"

  defp modal_subtitle(:new), do: "Create a PDF music record without leaving the list."
  defp modal_subtitle(:edit), do: "Update the PDF music details; checker is set from your login."
  defp modal_subtitle(:view), do: "Review the PDF music record and audit fields."
  defp modal_subtitle(:reject), do: "Give the reason before marking this PDF music as referred."
  defp modal_subtitle(_action), do: nil

  defp modal_icon(:new), do: "hero-plus"
  defp modal_icon(:edit), do: "hero-pencil-square"
  defp modal_icon(:view), do: "hero-eye"
  defp modal_icon(:reject), do: "hero-arrow-uturn-left"
  defp modal_icon(_action), do: "hero-document-text"

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value

  defp blank?(nil), do: true
  defp blank?(""), do: true
  defp blank?(_value), do: false
end
