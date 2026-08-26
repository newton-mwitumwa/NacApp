defmodule NacAppWeb.ApostleareasLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.ApostleService
  alias NacApp.Apostlearea
  alias NacApp.Apostlearea.Apostleareas
  alias NacAppWeb.UserAuth

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <section class="min-h-screen bg-[#f8f9fe] px-4 py-6 sm:px-6 lg:px-10">
        <div class="mx-auto max-w-4xl">
          <div class="mb-6 flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
            <.header>
              {@page_title}
              <:subtitle>
                Capture the core details needed to register an apostle area.
              </:subtitle>
            </.header>

            <.button
              navigate={return_path(@return_to, @apostleareas)}
              class="inline-flex items-center justify-center gap-2 rounded-lg border border-[#dde2ef] bg-white px-4 py-2.5 text-sm font-bold text-[#313957] shadow-sm transition hover:-translate-y-0.5 hover:border-[#c8d0e2] hover:bg-[#f7f9fc] hover:shadow-md"
            >
              <.icon name="hero-arrow-left" class="size-4" /> Back
            </.button>
          </div>

          <div class="overflow-hidden rounded-2xl border border-[#e3e8f4] bg-white shadow-[0_24px_80px_rgba(17,21,43,0.08)]">
            <div class="relative overflow-hidden border-b border-[#edf0f7] bg-[#11152b] px-5 py-6 text-white sm:px-7 sm:py-8">
              <div class="relative z-10 flex flex-col gap-5 sm:flex-row sm:items-end sm:justify-between">
                <div class="max-w-2xl">
                  <div class="inline-flex items-center gap-2 rounded-full border border-white/10 bg-white/10 px-3 py-1 text-xs font-extrabold uppercase tracking-[0.16em] text-[#ffbd74]">
                    <.icon name="hero-map-pin" class="size-4" /> Locale setup
                  </div>
                  <h2 class="mt-4 text-2xl font-extrabold sm:text-3xl">
                    Apostle area
                  </h2>
                </div>

                <div class="flex w-full items-center gap-3 rounded-xl border border-white/10 bg-white/10 px-4 py-3 sm:w-auto">
                  <span class="grid size-10 place-items-center rounded-lg bg-[#ff9818] text-white">
                    <.icon name="hero-identification" class="size-5" />
                  </span>
                  <div>
                    <p class="text-xs font-bold uppercase tracking-[0.12em] text-[#b8bfd5]">Record</p>
                    <p class="text-sm font-extrabold text-white">
                      {if @apostleareas.id, do: "ID #{@apostleareas.id}", else: "New area"}
                    </p>
                  </div>
                </div>
              </div>
            </div>

            <.form
              for={@form}
              id="apostleareas-form"
              phx-change="validate"
              phx-submit="save"
              class="px-5 py-6 sm:px-7 sm:py-8"
            >
              <div class="hidden">
                <.input field={@form[:created_by]} type="number" />
                <.input field={@form[:updated_by]} type="number" />
                <.input field={@form[:status]} type="text" />
              </div>

              <div
                id="apostleareas-details-section"
                class="grid gap-5 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 sm:p-5"
              >
                <div class="flex items-center gap-3">
                  <span class="grid size-10 place-items-center rounded-lg bg-[#fff4e8] text-[#d86f00]">
                    <.icon name="hero-squares-plus" class="size-5" />
                  </span>
                  <div>
                    <h3 class="text-base font-extrabold text-[#11152b]">Area details</h3>
                    <p class="text-sm text-[#66708f]">
                      Keep the name readable and the code short for tables and reports.
                    </p>
                  </div>
                </div>

                <div class="grid gap-4 sm:grid-cols-2">
                  <div class="sm:col-span-2">
                    <.input
                      field={@form[:apostlearea_name]}
                      type="text"
                      label="Apostle Area Name"
                      placeholder="e.g. Lusaka East"
                      autocomplete="off"
                      class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#ff9818] focus:ring-4 focus:ring-[#ff9818]/15"
                    />
                  </div>

                  <.input
                    field={@form[:apostlearea_code]}
                    type="text"
                    label="Apostle area code"
                    placeholder="e.g. LSK-E"
                    autocomplete="off"
                    class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold uppercase text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#ff9818] focus:ring-4 focus:ring-[#ff9818]/15"
                  />

                  <.input
                    field={@form[:apostle_name]}
                    type="select"
                    label="Apostle"
                    prompt="Select apostle"
                    options={@apostle_options}
                    class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#159a50] focus:ring-4 focus:ring-[#159a50]/15"
                  />
                </div>
              </div>

              <footer class="flex flex-col-reverse gap-3 border-t border-[#edf0f7] pt-6 sm:flex-row sm:items-center sm:justify-end">
                <.button
                  navigate={return_path(@return_to, @apostleareas)}
                  class="inline-flex items-center justify-center gap-2 rounded-lg border border-[#dde2ef] bg-white px-5 py-3 text-sm font-extrabold text-[#313957] transition hover:-translate-y-0.5 hover:bg-[#f7f9fc]"
                >
                  Cancel
                </.button>
                <.button
                  phx-disable-with="Saving..."
                  variant="primary"
                  class="inline-flex items-center justify-center gap-2 rounded-lg bg-[#ff9818] px-5 py-3 text-sm font-extrabold text-white shadow-[0_12px_26px_rgba(255,152,24,0.28)] transition hover:-translate-y-0.5 hover:bg-[#ea8508] focus:outline-none focus:ring-4 focus:ring-[#ff9818]/25"
                >
                  <.icon name="hero-check" class="size-5" /> Save
                </.button>
              </footer>
            </.form>
          </div>
        </div>
      </section>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> assign(:return_to, return_to(params["return_to"]))
     |> assign(:apostle_options, apostle_options())
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    apostleareas = Apostlearea.get_apostleareas!(id)

    socket
    |> assign(:page_title, "Edit Apostleareas")
    |> assign(:apostleareas, apostleareas)
    |> assign(:form, to_form(Apostlearea.change_apostleareas(apostleareas)))
  end

  defp apply_action(socket, :new, _params) do
    apostleareas = %Apostleareas{}

    socket
    |> assign(:page_title, "New Apostleareas")
    |> assign(:apostleareas, apostleareas)
    |> assign(:form, to_form(Apostlearea.change_apostleareas(apostleareas)))
  end

  @impl true
  def handle_event("validate", %{"apostleareas" => apostleareas_params}, socket) do
    changeset = Apostlearea.change_apostleareas(socket.assigns.apostleareas, apostleareas_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"apostleareas" => apostleareas_params}, socket) do
    save_apostleareas(socket, socket.assigns.live_action, apostleareas_params)
  end

  defp save_apostleareas(socket, :edit, apostleareas_params) do
    apostleareas_params =
      UserAuth.put_current_user_audit_attrs(apostleareas_params, socket, :update)

    case Apostlearea.update_apostleareas(socket.assigns.apostleareas, apostleareas_params) do
      {:ok, apostleareas} ->
        {:noreply,
         socket
         |> put_flash(:info, "Apostleareas updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, apostleareas))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_apostleareas(socket, :new, apostleareas_params) do
    apostleareas_params =
      UserAuth.put_current_user_audit_attrs(apostleareas_params, socket, :create)

    case Apostlearea.create_apostleareas(apostleareas_params) do
      {:ok, apostleareas} ->
        {:noreply,
         socket
         |> put_flash(:info, "Apostleareas created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, apostleareas))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _apostleareas), do: ~p"/apostlearea"
  defp return_path("show", apostleareas), do: ~p"/apostlearea/#{apostleareas}"

  defp apostle_options do
    ApostleService.list_apostles()
    |> Enum.reject(&deleted_status?(&1.status))
    |> Enum.sort_by(&full_apostle_name/1)
    |> Enum.map(fn apostle -> {full_apostle_name(apostle), apostle.id} end)
  end

  defp full_apostle_name(apostle) do
    [apostle.apostle_first_name, apostle.apostle_last_name]
    |> Enum.map(&to_string/1)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.join(" ")
    |> case do
      "" -> "Apostle #{apostle.id}"
      name -> name
    end
  end

  defp deleted_status?(status), do: status in ["DEL", "deleted", "Deleted"]
end
