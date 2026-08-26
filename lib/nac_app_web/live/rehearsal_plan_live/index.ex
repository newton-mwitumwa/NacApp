defmodule NacAppWeb.RehearsalPlanLive.Index do
  use NacAppWeb, :live_view

  alias NacApp.ProgramEventService
  alias NacApp.RehearsalPlanService
  alias NacApp.RehearsalPlanService.RehearsalPlan

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.record_modal
        :if={@live_action in [:new, :edit, :view]}
        title={@page_title}
        subtitle="Manage the event rehearsal notes and preparation plan."
        icon="hero-musical-note"
        return_to={~p"/rehearsal_plans"}
        wide
      >
        <%= if @live_action == :view do %>
          <div id="rehearsal-plan-view" class="space-y-5">
            <div>
              <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#8b92ad]">
                Program Event
              </p>
              <p class="mt-1 text-lg font-extrabold text-[#11152b]">
                {program_event_name(@program_event_names, @rehearsal_plan.program_event_id)}
              </p>
            </div>
            <div>
              <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#8b92ad]">
                Date
              </p>
              <p class="mt-1 font-bold text-[#151936]">{format_date(@rehearsal_plan.date)}</p>
            </div>
            <div>
              <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#8b92ad]">
                Rehearsal Plan
              </p>
              <p class="mt-2 whitespace-pre-wrap rounded-xl bg-[#f7f8fd] p-4 text-sm font-semibold leading-6 text-[#424967]">
                {@rehearsal_plan.rehearsal_plan}
              </p>
            </div>
          </div>
        <% else %>
          <.form
            for={@form}
            id="rehearsal-plan-form"
            phx-change="validate"
            phx-submit="save"
            class="space-y-5"
          >
            <.input
              field={@form[:program_event_id]}
              type="select"
              label="Program Event"
              prompt="Choose a program event"
              options={@program_event_options}
              class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
            />
            <.input
              field={@form[:date]}
              type="date"
              label="Date"
              class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
            />
            <.input
              field={@form[:rehearsal_plan]}
              type="textarea"
              label="Rehearsal Plan"
              class="min-h-40 w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
            />
            <div class="flex flex-col-reverse gap-3 sm:flex-row sm:justify-end">
              <.link
                patch={~p"/rehearsal_plans"}
                class="inline-flex items-center justify-center rounded-full border border-[#dde2ef] bg-white px-5 py-3 text-sm font-extrabold text-[#5261d6] transition hover:bg-[#f7f8ff]"
              >
                Cancel
              </.link>
              <button
                id="save-rehearsal-plan"
                type="submit"
                class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2]"
              >
                <.icon name="hero-check" class="size-5" /> Save Plan
              </button>
            </div>
          </.form>
        <% end %>
      </.record_modal>

      <main
        id="rehearsal-plans-index-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="w-full">
          <div class="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
            <div>
              <h2 class="text-3xl font-extrabold tracking-normal text-[#11152b]">
                Rehearsal Plans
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
                <li class="text-[#5f6682]">Settings</li>
                <li class="text-[#c5cada]">/</li>
                <li class="text-[#5f6682]">Rehearsal Plans</li>
              </ol>
            </div>

            <.link
              id="new-rehearsal-plan-link"
              patch={~p"/rehearsal_plans/new"}
              class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/20"
            >
              <.icon name="hero-plus" class="size-5" /> New Rehearsal Plan
            </.link>
          </div>

          <div class="mt-7 overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
            <div class="flex flex-col gap-3 border-b border-[#eef0f7] px-5 py-5 sm:flex-row sm:items-center sm:justify-between">
              <div>
                <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                  Rehearsal management
                </p>
                <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">
                  Rehearsal plan table
                </h3>
              </div>
              <div class="flex items-center gap-2 rounded-full bg-[#f5f6fb] px-4 py-3 text-sm font-bold text-[#727997]">
                <.icon name="hero-table-cells" class="size-5 text-[#5261d6]" />
                {@total_count} records
              </div>
            </div>

            <div class="max-w-full overflow-x-auto">
              <table id="rehearsal-plans-table" class="w-full min-w-[64rem] text-left text-sm">
                <thead class="bg-[#f5f7ff] text-xs font-extrabold uppercase tracking-wide text-[#626987]">
                  <tr>
                    <th class="px-5 py-4">Program Event</th>
                    <th class="px-5 py-4">Date</th>
                    <th class="px-5 py-4">Rehearsal Plan</th>
                    <th class="px-5 py-4">Landing Page</th>
                    <th class="px-5 py-4">Created</th>
                    <th class="px-5 py-4">Action</th>
                  </tr>
                </thead>
                <tbody id="rehearsal-plans" phx-update="stream" class="divide-y divide-[#eef0f7]">
                  <tr id="rehearsal-plans-empty" class="hidden only:table-row">
                    <td colspan="6" class="px-5 py-12 text-center text-sm font-bold text-[#8b92ad]">
                      No rehearsal plans found.
                    </td>
                  </tr>
                  <tr
                    :for={{id, rehearsal_plan} <- @streams.rehearsal_plans}
                    id={id}
                    class="transition hover:bg-[#fafbff]"
                  >
                    <td class="px-5 py-4">
                      <p class="font-extrabold text-[#151936]">
                        {program_event_name(@program_event_names, rehearsal_plan.program_event_id)}
                      </p>
                      <p class="mt-0.5 text-xs font-semibold text-[#8b92ad]">
                        Event ID #{rehearsal_plan.program_event_id}
                      </p>
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {format_date(rehearsal_plan.date)}
                    </td>
                    <td class="max-w-xl px-5 py-4 font-semibold text-[#626987]">
                      <p class="line-clamp-2">{rehearsal_plan.rehearsal_plan}</p>
                    </td>
                    <td class="px-5 py-4">
                      <span class={[
                        "inline-flex rounded-md px-3 py-2 text-xs font-extrabold",
                        rehearsal_plan.show_on_dashboard && "bg-[#eafaf0] text-[#159a50]",
                        !rehearsal_plan.show_on_dashboard && "bg-[#eef4ff] text-[#4171d6]"
                      ]}>
                        {if rehearsal_plan.show_on_dashboard, do: "Shown", else: "Hidden"}
                      </span>
                    </td>
                    <td class="px-5 py-4 font-semibold text-[#626987]">
                      {format_datetime(rehearsal_plan.inserted_at)}
                    </td>
                    <td class="px-5 py-4">
                      <details class="relative">
                        <summary class="inline-flex cursor-pointer list-none items-center gap-2 rounded-full bg-[#5261d6] px-4 py-2 text-xs font-extrabold text-white shadow-[0_10px_20px_rgba(82,97,214,0.2)] transition hover:bg-[#3d49b2] [&::-webkit-details-marker]:hidden">
                          Options <.icon name="hero-chevron-down" class="size-4" />
                        </summary>
                        <div class="absolute right-0 z-20 mt-2 w-40 overflow-hidden rounded-xl border border-[#e8ebf6] bg-white py-2 shadow-2xl">
                          <.link
                            patch={~p"/rehearsal_plans/#{rehearsal_plan}/view"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-eye" class="size-4" /> View
                          </.link>
                          <.link
                            patch={~p"/rehearsal_plans/#{rehearsal_plan}/edit"}
                            class="flex items-center gap-2 px-4 py-2 text-sm font-bold text-[#5261d6] transition hover:bg-[#f5f7ff]"
                          >
                            <.icon name="hero-pencil-square" class="size-4" /> Edit
                          </.link>
                          <button
                            :if={!rehearsal_plan.show_on_dashboard}
                            type="button"
                            phx-click="show_on_dashboard"
                            phx-value-id={rehearsal_plan.id}
                            class="flex w-full items-center gap-2 px-4 py-2 text-left text-sm font-bold text-[#159a50] transition hover:bg-[#eafaf0]"
                          >
                            <.icon name="hero-eye" class="size-4" /> Show on Landing
                          </button>
                          <button
                            :if={rehearsal_plan.show_on_dashboard}
                            type="button"
                            phx-click="hide_from_dashboard"
                            phx-value-id={rehearsal_plan.id}
                            class="flex w-full items-center gap-2 px-4 py-2 text-left text-sm font-bold text-[#d88400] transition hover:bg-[#fff7e8]"
                          >
                            <.icon name="hero-eye-slash" class="size-4" /> Hide from Landing
                          </button>
                          <button
                            type="button"
                            phx-click="delete"
                            phx-value-id={rehearsal_plan.id}
                            data-confirm="Delete this rehearsal plan?"
                            class="flex w-full items-center gap-2 px-4 py-2 text-left text-sm font-bold text-red-600 transition hover:bg-red-50"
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
     |> assign(:page_title, "Rehearsal Plans")
     |> assign(:rehearsal_plan, nil)
     |> assign(:form, nil)
     |> assign(:program_event_options, program_event_options())
     |> load_rehearsal_plans()}
  end

  @impl true
  def handle_params(params, _url, socket) do
    {:noreply, apply_action(socket, socket.assigns.live_action, params)}
  end

  defp apply_action(socket, :new, _params) do
    rehearsal_plan = %RehearsalPlan{}

    socket
    |> assign(:page_title, "Create Rehearsal Plan")
    |> assign(:rehearsal_plan, rehearsal_plan)
    |> assign(:form, to_form(RehearsalPlanService.change_rehearsal_plan(rehearsal_plan)))
  end

  defp apply_action(socket, :edit, %{"id" => id}) do
    rehearsal_plan = RehearsalPlanService.get_rehearsal_plan!(id)

    socket
    |> assign(:page_title, "Edit Rehearsal Plan")
    |> assign(:rehearsal_plan, rehearsal_plan)
    |> assign(:form, to_form(RehearsalPlanService.change_rehearsal_plan(rehearsal_plan)))
  end

  defp apply_action(socket, :view, %{"id" => id}) do
    rehearsal_plan = RehearsalPlanService.get_rehearsal_plan!(id)

    socket
    |> assign(:page_title, "View Rehearsal Plan")
    |> assign(:rehearsal_plan, rehearsal_plan)
    |> assign(:form, nil)
  end

  defp apply_action(socket, :index, _params) do
    socket
    |> assign(:page_title, "Rehearsal Plans")
    |> assign(:rehearsal_plan, nil)
    |> assign(:form, nil)
  end

  @impl true
  def handle_event("validate", %{"rehearsal_plan" => params}, socket) do
    changeset = RehearsalPlanService.change_rehearsal_plan(socket.assigns.rehearsal_plan, params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  @impl true
  def handle_event("save", %{"rehearsal_plan" => params}, socket) do
    save_rehearsal_plan(socket, socket.assigns.live_action, params)
  end

  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    rehearsal_plan = RehearsalPlanService.get_rehearsal_plan!(id)
    {:ok, _} = RehearsalPlanService.delete_rehearsal_plan(rehearsal_plan)

    {:noreply,
     socket
     |> put_flash(:info, "Rehearsal plan deleted successfully")
     |> load_rehearsal_plans()}
  end

  @impl true
  def handle_event("show_on_dashboard", %{"id" => id}, socket) do
    {:ok, _} = RehearsalPlanService.show_on_dashboard(id)

    {:noreply,
     socket
     |> put_flash(:info, "Rehearsal plan will show on the landing page")
     |> load_rehearsal_plans()}
  end

  @impl true
  def handle_event("hide_from_dashboard", %{"id" => id}, socket) do
    {:ok, _} = RehearsalPlanService.hide_from_dashboard(id)

    {:noreply,
     socket
     |> put_flash(:info, "Rehearsal plan hidden from the landing page")
     |> load_rehearsal_plans()}
  end

  defp save_rehearsal_plan(socket, :new, params) do
    case RehearsalPlanService.create_rehearsal_plan(params) do
      {:ok, _rehearsal_plan} ->
        {:noreply,
         socket
         |> put_flash(:info, "Rehearsal plan created successfully")
         |> load_rehearsal_plans()
         |> push_patch(to: ~p"/rehearsal_plans")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_rehearsal_plan(socket, :edit, params) do
    case RehearsalPlanService.update_rehearsal_plan(socket.assigns.rehearsal_plan, params) do
      {:ok, _rehearsal_plan} ->
        {:noreply,
         socket
         |> put_flash(:info, "Rehearsal plan updated successfully")
         |> load_rehearsal_plans()
         |> push_patch(to: ~p"/rehearsal_plans")}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp load_rehearsal_plans(socket) do
    rehearsal_plans = RehearsalPlanService.list_rehearsal_plans()
    program_event_names = ProgramEventService.program_event_name_map(event_ids(rehearsal_plans))

    socket
    |> assign(:total_count, length(rehearsal_plans))
    |> assign(:program_event_names, program_event_names)
    |> stream(:rehearsal_plans, rehearsal_plans, reset: true)
  end

  defp program_event_options do
    ProgramEventService.list_program_events()
    |> Enum.map(&{&1.program_name, &1.id})
  end

  defp event_ids(rehearsal_plans) do
    Enum.map(rehearsal_plans, & &1.program_event_id)
  end

  defp program_event_name(program_event_names, id) do
    Map.get(program_event_names, id, "Program event ##{id}")
  end

  defp format_date(nil), do: "-"

  defp format_date(%Date{} = date) do
    Calendar.strftime(date, "%d %b %Y")
  end

  defp format_datetime(nil), do: "-"

  defp format_datetime(%DateTime{} = datetime) do
    Calendar.strftime(datetime, "%d %b %Y, %H:%M")
  end
end
