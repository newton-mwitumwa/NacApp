defmodule NacAppWeb.ApostleSubDistrictLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.ApostleSubdistrictService
  alias NacApp.ApostleSubdistrictService.ApostleSubDistrict
  alias NacApp.ApostledistrictService
  alias NacApp.User
  alias NacAppWeb.UserAuth

  @per_page 10
  @per_page_options [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 200, 500, 1000, 2000, 5000, 10000]
  @sortable_fields ~w(district name created_by updated_by status inserted_at updated_at)

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.record_modal
        :if={@live_action in [:new, :edit, :view]}
        title={@page_title}
        subtitle={modal_subtitle(@live_action)}
        icon={modal_icon(@live_action)}
        return_to={~p"/apostlesubdistricts"}
        wide={@live_action != :view}
      >
        <%= if @live_action == :view do %>
          <.sub_district_view
            apostle_sub_district={@apostle_sub_district}
            district_names={@district_names}
            audit_user_names={@audit_user_names}
          />
        <% else %>
          <.sub_district_form
            form={@form}
            return_to={~p"/apostlesubdistricts"}
            district_options={@district_options}
          />
        <% end %>
      </.record_modal>

      <main
        id="apostlesubdistricts-index-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="w-full">
          <div class="page-header flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h2 class="main-content-title text-3xl font-extrabold tracking-normal text-[#11152b]">
                Listing Apostle Sub Districts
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
                <li class="breadcrumb-item active text-[#5f6682]" aria-current="page">Locale</li>
                <li class="text-[#c5cada]">/</li>
                <li class="breadcrumb-item active text-[#5f6682]" aria-current="page">
                  Sub District List
                </li>
              </ol>
            </div>

            <div class="form-group">
              <.link
                patch={~p"/apostlesubdistricts/new"}
                class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/20"
              >
                <.icon name="hero-plus" class="size-5" /> New Sub District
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
                        Locale management
                      </p>
                      <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">Sub districts</h3>
                    </div>

                    <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
                      <.form
                        for={@filter_form}
                        id="apostlesubdistricts-search-form"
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
                          placeholder="Search sub districts..."
                          class="w-full rounded-full border border-[#e2e6f3] bg-[#f9faff] py-3 pl-12 pr-4 text-sm font-semibold text-[#151936] outline-none transition placeholder:text-[#9aa0b8] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/10 sm:w-80"
                        />
                      </.form>

                      <div class="flex items-center gap-2 rounded-full bg-[#f5f6fb] px-4 py-3 text-sm font-bold text-[#727997]">
                        <.icon name="hero-table-cells" class="size-5 text-[#5261d6]" />
                        {@total_count} records
                      </div>
                    </div>
                  </div>

                  <div class="table-responsive max-w-full overflow-x-auto">
                    <table
                      id="dt-basic-example"
                      class="table w-full min-w-[60rem] text-left text-sm text-nowrap text-md-nowrap table-striped mg-b-0"
                    >
                      <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                        <tr>
                          <th class="px-5 py-4">
                            <.sort_button
                              field="district"
                              label="District"
                              sort_by={@sort_by}
                              sort_dir={@sort_dir}
                            />
                          </th>
                          <th class="px-5 py-4">
                            <.sort_button
                              field="name"
                              label="Sub District"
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
                      <tbody
                        id="apostlesubdistricts"
                        phx-update="stream"
                        class="divide-y divide-[#eef0f7]"
                      >
                        <tr id="apostlesubdistricts-empty" class="hidden only:table-row">
                          <td
                            colspan="8"
                            class="px-5 py-12 text-center text-sm font-bold text-[#8b92ad]"
                          >
                            No sub districts found.
                          </td>
                        </tr>
                        <tr
                          :for={{id, apostle_sub_district} <- @streams.apostlesubdistricts}
                          id={id}
                          class="transition hover:bg-[#fafbff]"
                        >
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {district_name(@district_names, apostle_sub_district.district_id)}
                          </td>
                          <td class="px-5 py-4">
                            <div class="flex items-center gap-3">
                              <span class="grid size-10 shrink-0 place-items-center rounded-full bg-[#eef1ff] text-sm font-extrabold text-[#5261d6]">
                                {initials(apostle_sub_district.subdistrict_name)}
                              </span>
                              <div>
                                <p class="font-extrabold text-[#151936]">
                                  {apostle_sub_district.subdistrict_name}
                                </p>
                                <p class="mt-0.5 text-xs font-semibold text-[#8b92ad]">
                                  ID #{apostle_sub_district.id}
                                </p>
                              </div>
                            </div>
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {audit_name(@audit_user_names, apostle_sub_district.created_by)}
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {audit_name(@audit_user_names, apostle_sub_district.updated_by)}
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {format_datetime(apostle_sub_district.inserted_at)}
                          </td>
                          <td class="px-5 py-4 font-semibold text-[#626987]">
                            {format_datetime(apostle_sub_district.updated_at)}
                          </td>
                          <td class="px-5 py-4">
                            <span class={[
                              "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                              active_status?(apostle_sub_district.status) &&
                                "bg-[#eafaf0] text-[#159a50]",
                              !active_status?(apostle_sub_district.status) &&
                                "bg-[#eef4ff] text-[#4171d6]"
                            ]}>
                              {status_label(apostle_sub_district.status)}
                            </span>
                          </td>
                          <td class="px-5 py-4">
                            <details class="relative">
                              <summary class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white shadow-[0_10px_20px_rgba(82,97,214,0.2)] transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden">
                                Options <.icon name="hero-chevron-down" class="size-4" />
                              </summary>
                              <div class="absolute right-0 z-20 mt-2 w-40 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                                <.link
                                  patch={~p"/apostlesubdistricts/#{apostle_sub_district}/view"}
                                  class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                                >
                                  <.icon name="hero-eye" class="size-4" /> View
                                </.link>
                                <.link
                                  patch={~p"/apostlesubdistricts/#{apostle_sub_district}/edit"}
                                  class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                                >
                                  <.icon name="hero-pencil-square" class="size-4" /> Edit
                                </.link>
                                <.link
                                  :if={active_status?(apostle_sub_district.status)}
                                  phx-click="deactivate"
                                  phx-value-id={apostle_sub_district.id}
                                  data-confirm="Deactivate this sub district?"
                                  class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#d88400] transition hover:bg-[#fff7e8]"
                                >
                                  <.icon name="hero-no-symbol" class="size-4" /> Deactivate
                                </.link>
                                <.link
                                  :if={!active_status?(apostle_sub_district.status)}
                                  phx-click="active"
                                  phx-value-id={apostle_sub_district.id}
                                  data-confirm="Activate this sub district?"
                                  class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#159a50] transition hover:bg-[#eafaf0]"
                                >
                                  <.icon name="hero-check-circle" class="size-4" /> Activate
                                </.link>
                                <.link
                                  phx-click="delete"
                                  phx-value-id={apostle_sub_district.id}
                                  data-confirm="Delete this sub district?"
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
                    <p class="text-sm font-bold text-[#727997]">
                      Showing page {@page} of {@total_pages}
                    </p>
                    <.form
                      for={@per_page_form}
                      id="apostle-sub-district-per-page-form"
                      phx-change="per_page"
                      class="flex items-center gap-2"
                    >
                      <label
                        for="apostle-sub-district-per-page"
                        class="text-sm font-bold text-[#727997]"
                      >
                        Rows
                      </label>
                      <select
                        id="apostle-sub-district-per-page"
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
                        id="apostlesubdistricts-prev-page"
                        type="button"
                        phx-click="page"
                        phx-value-page={@page - 1}
                        disabled={@page <= 1}
                        class="inline-flex items-center gap-2 rounded-full border border-[#e2e6f3] bg-white px-4 py-2 text-sm font-extrabold text-[#5261d6] transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff] disabled:cursor-not-allowed disabled:opacity-40"
                      >
                        <.icon name="hero-chevron-left" class="size-4" /> Previous
                      </button>
                      <button
                        id="apostlesubdistricts-next-page"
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
     |> assign(:page_title, "Listing Apostle Sub Districts")
     |> assign(:apostle_sub_district, nil)
     |> assign(:form, nil)
     |> assign(:district_options, district_options())
     |> assign(:district_names, %{})
     |> assign(:audit_user_names, %{})
     |> assign(:search, "")
     |> assign(:sort_by, "inserted_at")
     |> assign(:sort_dir, "desc")
     |> assign(:page, 1)
     |> assign(:per_page, @per_page)
     |> assign(:per_page_options, @per_page_options)
     |> load_apostlesubdistricts()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :new, _params) do
    apostle_sub_district = %ApostleSubDistrict{status: "D"}

    socket
    |> assign(:page_title, "Create Apostle Sub District")
    |> assign(:apostle_sub_district, apostle_sub_district)
    |> assign(
      :form,
      to_form(ApostleSubdistrictService.change_apostle_sub_district(apostle_sub_district))
    )
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    apostle_sub_district = ApostleSubdistrictService.get_apostle_sub_district!(id)

    socket
    |> assign(:page_title, "Edit Apostle Sub District")
    |> assign(:apostle_sub_district, apostle_sub_district)
    |> merge_district_names([apostle_sub_district])
    |> merge_audit_user_names([apostle_sub_district])
    |> assign(
      :form,
      to_form(ApostleSubdistrictService.change_apostle_sub_district(apostle_sub_district))
    )
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    apostle_sub_district = ApostleSubdistrictService.get_apostle_sub_district!(id)

    socket
    |> assign(:page_title, "View Apostle Sub District")
    |> assign(:apostle_sub_district, apostle_sub_district)
    |> merge_district_names([apostle_sub_district])
    |> merge_audit_user_names([apostle_sub_district])
    |> assign(:form, nil)
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Listing Apostle Sub Districts")
    |> assign(:apostle_sub_district, nil)
    |> assign(:form, nil)
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    {:ok, _} =
      ApostleSubdistrictService.soft_delete_apostle_sub_district(
        id,
        UserAuth.current_user_id(socket)
      )

    {:noreply,
     socket
     |> put_flash(:info, "Apostle sub district deleted successfully")
     |> load_apostlesubdistricts()}
  end

  @impl true
  def handle_event("active", %{"id" => id}, socket) do
    {:ok, _} =
      ApostleSubdistrictService.activate_apostle_sub_district(
        id,
        UserAuth.current_user_id(socket)
      )

    {:noreply,
     socket
     |> put_flash(:info, "Apostle sub district activated successfully")
     |> load_apostlesubdistricts()}
  end

  @impl true
  def handle_event("deactivate", %{"id" => id}, socket) do
    {:ok, _} =
      ApostleSubdistrictService.deactivate_apostle_sub_district(
        id,
        UserAuth.current_user_id(socket)
      )

    {:noreply,
     socket
     |> put_flash(:info, "Apostle sub district deactivated successfully")
     |> load_apostlesubdistricts()}
  end

  @impl true
  def handle_event("validate", %{"apostle_sub_district" => params}, socket) do
    changeset =
      ApostleSubdistrictService.change_apostle_sub_district(
        socket.assigns.apostle_sub_district,
        params
      )

    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"apostle_sub_district" => params}, socket) do
    save_apostle_sub_district(socket, socket.assigns.live_action, params)
  end

  @impl true
  def handle_event("search", %{"filter" => %{"q" => search}}, socket) do
    {:noreply,
     socket
     |> assign(:search, search)
     |> assign(:page, 1)
     |> load_apostlesubdistricts()}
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
     |> load_apostlesubdistricts()}
  end

  def handle_event("sort", _params, socket), do: {:noreply, socket}

  @impl true
  def handle_event("page", %{"page" => page}, socket) do
    {:noreply,
     socket
     |> assign(:page, parse_page(page))
     |> load_apostlesubdistricts()}
  end

  @impl true
  def handle_event("per_page", %{"per_page" => %{"value" => per_page}}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_apostlesubdistricts()}
  end

  def handle_event("per_page", %{"per_page" => per_page}, socket) do
    {:noreply,
     socket
     |> assign(:per_page, parse_per_page(per_page))
     |> assign(:page, 1)
     |> load_apostlesubdistricts()}
  end

  defp save_apostle_sub_district(socket, :edit, params) do
    params = UserAuth.put_current_user_audit_attrs(params, socket, :update)

    case ApostleSubdistrictService.update_apostle_sub_district(
           socket.assigns.apostle_sub_district,
           params
         ) do
      {:ok, _apostle_sub_district} ->
        {:noreply,
         socket
         |> put_flash(:info, "Apostle sub district updated successfully")
         |> load_apostlesubdistricts()
         |> push_patch(to: ~p"/apostlesubdistricts")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_apostle_sub_district(socket, :new, params) do
    params = UserAuth.put_current_user_audit_attrs(params, socket, :create)

    case ApostleSubdistrictService.create_apostle_sub_district(params) do
      {:ok, _apostle_sub_district} ->
        {:noreply,
         socket
         |> put_flash(:info, "Apostle sub district created successfully")
         |> load_apostlesubdistricts()
         |> push_patch(to: ~p"/apostlesubdistricts")}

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
  attr :district_options, :list, required: true

  defp sub_district_form(assigns) do
    ~H"""
    <.form
      for={@form}
      id="apostle_sub_district-form"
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
          field={@form[:district_id]}
          type="select"
          label="District"
          prompt="Select district"
          options={@district_options}
          class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#ff9818] focus:ring-4 focus:ring-[#ff9818]/15"
        />
        <.input
          field={@form[:subdistrict_name]}
          type="text"
          label="Sub district name"
          placeholder="e.g. Lusaka West"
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
          <.icon name="hero-check" class="size-5" /> Save Sub District
        </.button>
      </footer>
    </.form>
    """
  end

  attr :apostle_sub_district, :any, required: true
  attr :district_names, :map, required: true
  attr :audit_user_names, :map, required: true

  defp sub_district_view(assigns) do
    ~H"""
    <div class="grid gap-4 sm:grid-cols-2">
      <.detail
        label="District"
        value={district_name(@district_names, @apostle_sub_district.district_id)}
      />
      <.detail label="Sub District" value={@apostle_sub_district.subdistrict_name} />
      <.detail label="Status" value={status_label(@apostle_sub_district.status)} />
      <.detail label="Maker" value={audit_name(@audit_user_names, @apostle_sub_district.created_by)} />
      <.detail
        label="Checker"
        value={audit_name(@audit_user_names, @apostle_sub_district.updated_by)}
      />
      <.detail label="Date Created" value={format_datetime(@apostle_sub_district.inserted_at)} />
      <.detail label="Last Modified" value={format_datetime(@apostle_sub_district.updated_at)} />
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

  defp load_apostlesubdistricts(socket) do
    apostlesubdistricts =
      ApostleSubdistrictService.list_apostlesubdistricts()
      |> Enum.reject(&deleted_status?(&1.status))

    district_names = district_name_map(apostlesubdistricts)

    apostlesubdistricts =
      apostlesubdistricts
      |> filter_apostlesubdistricts(socket.assigns.search, district_names)
      |> sort_apostlesubdistricts(socket.assigns.sort_by, socket.assigns.sort_dir, district_names)

    total_count = length(apostlesubdistricts)
    total_pages = total_pages(total_count, socket.assigns.per_page)
    page = clamp(socket.assigns.page, 1, total_pages)

    page_apostlesubdistricts =
      apostlesubdistricts
      |> Enum.drop((page - 1) * socket.assigns.per_page)
      |> Enum.take(socket.assigns.per_page)

    socket
    |> assign(:filter_form, to_form(%{"q" => socket.assigns.search}, as: :filter))
    |> assign(:total_count, total_count)
    |> assign(:total_pages, total_pages)
    |> assign(:page, page)
    |> assign(
      :per_page_form,
      to_form(%{"value" => Integer.to_string(socket.assigns.per_page)}, as: :per_page)
    )
    |> assign(:district_names, district_names)
    |> assign(:audit_user_names, audit_user_names(page_apostlesubdistricts))
    |> stream(:apostlesubdistricts, page_apostlesubdistricts, reset: true)
  end

  defp merge_district_names(socket, records) do
    assign(
      socket,
      :district_names,
      Map.merge(socket.assigns[:district_names] || %{}, district_name_map(records))
    )
  end

  defp district_name_map(records) do
    records
    |> Enum.map(& &1.district_id)
    |> ApostledistrictService.apostledistrict_name_map()
  end

  defp district_name(_names, nil), do: "-"
  defp district_name(names, id), do: Map.get(names, id, "District #{id}")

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

  defp district_options do
    ApostledistrictService.list_active_apostledistricts()
    |> Enum.map(fn district ->
      {district.apostledistrict_name, district.id}
    end)
  end

  defp filter_apostlesubdistricts(apostlesubdistricts, search, district_names) do
    search = search |> to_string() |> String.trim() |> String.downcase()

    if search == "" do
      apostlesubdistricts
    else
      Enum.filter(apostlesubdistricts, fn apostle_sub_district ->
        [
          district_name(district_names, apostle_sub_district.district_id),
          apostle_sub_district.subdistrict_name,
          apostle_sub_district.created_by,
          apostle_sub_district.updated_by,
          apostle_sub_district.status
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

  defp sort_apostlesubdistricts(apostlesubdistricts, sort_by, sort_dir, district_names) do
    sorted = Enum.sort_by(apostlesubdistricts, &sort_value(&1, sort_by, district_names))

    if sort_dir == "desc", do: Enum.reverse(sorted), else: sorted
  end

  defp sort_value(apostle_sub_district, "district", district_names),
    do: normalize(district_name(district_names, apostle_sub_district.district_id))

  defp sort_value(apostle_sub_district, "name", _district_names),
    do: normalize(apostle_sub_district.subdistrict_name)

  defp sort_value(apostle_sub_district, "created_by", _district_names),
    do: apostle_sub_district.created_by || 0

  defp sort_value(apostle_sub_district, "updated_by", _district_names),
    do: apostle_sub_district.updated_by || 0

  defp sort_value(apostle_sub_district, "status", _district_names),
    do: normalize(apostle_sub_district.status)

  defp sort_value(apostle_sub_district, "inserted_at", _district_names),
    do: apostle_sub_district.inserted_at || ~U[1970-01-01 00:00:00Z]

  defp sort_value(apostle_sub_district, "updated_at", _district_names),
    do: apostle_sub_district.updated_at || ~U[1970-01-01 00:00:00Z]

  defp sort_value(apostle_sub_district, _sort_by, _district_names),
    do: apostle_sub_district.id || 0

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
      "" -> "S"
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

  defp modal_subtitle(:new), do: "Create a sub district without leaving the list."
  defp modal_subtitle(:edit), do: "Update the sub district; checker is set from your login."
  defp modal_subtitle(:view), do: "Review the sub district and audit fields."
  defp modal_subtitle(_action), do: nil

  defp modal_icon(:new), do: "hero-plus"
  defp modal_icon(:edit), do: "hero-pencil-square"
  defp modal_icon(:view), do: "hero-eye"
  defp modal_icon(_action), do: "hero-window"

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value
end
