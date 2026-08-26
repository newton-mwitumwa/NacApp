defmodule NacAppWeb.FeedBackLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.FeedBackService
  alias NacApp.FeedBackService.FeedBack

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <main
        id="feedback-form-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p class="text-xs font-extrabold uppercase tracking-[0.22em] text-[#5261d6]">
              Contact management
            </p>
            <h2 class="mt-2 text-3xl font-extrabold tracking-normal text-[#11152b]">
              {@page_title}
            </h2>
            <ol class="mt-3 flex flex-wrap items-center gap-2 text-sm font-semibold text-[#8b92ad]">
              <li>
                <.link navigate={~p"/dashboard"} class="text-[#5261d6] hover:text-[#10143b]">
                  Home
                </.link>
              </li>
              <li class="text-[#c5cada]">/</li>
              <li>
                <.link navigate={~p"/feedback"} class="text-[#5261d6] hover:text-[#10143b]">
                  Feedback
                </.link>
              </li>
              <li class="text-[#c5cada]">/</li>
              <li class="text-[#5f6682]">{form_action_label(@live_action)}</li>
            </ol>
          </div>

          <.link
            id="feedback-form-back"
            navigate={return_path(@return_to, @feed_back)}
            class="inline-flex items-center justify-center gap-2 rounded-full border border-[#dde2ef] bg-white px-5 py-3 text-sm font-extrabold text-[#5261d6] shadow-sm transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff]"
          >
            <.icon name="hero-arrow-left" class="size-5" /> Back
          </.link>
        </div>

        <section class="mt-7 overflow-hidden rounded-2xl border border-[#e8ebf6] bg-white shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
          <div class="border-b border-[#eef0f7] px-5 py-5">
            <div class="flex items-start gap-4">
              <span class="grid size-12 shrink-0 place-items-center rounded-xl bg-[#eef1ff] text-[#5261d6]">
                <.icon name="hero-chat-bubble-left-right" class="size-6" />
              </span>
              <div>
                <h3 class="text-xl font-extrabold text-[#11152b]">Feedback Details</h3>
                <p class="mt-1 text-sm leading-6 text-[#626987]">
                  Review the sender, consent, message, and internal status for this contact entry.
                </p>
              </div>
            </div>
          </div>

          <.form
            for={@form}
            id="feed_back-form"
            phx-change="validate"
            phx-submit="save"
            class="space-y-6 px-5 py-6"
          >
            <div class="grid gap-5 lg:grid-cols-2">
              <.input
                field={@form[:reporter_name]}
                type="text"
                label="Reporter name"
                autocomplete="off"
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
              <.input
                field={@form[:reporter_email]}
                type="email"
                label="Reporter email"
                autocomplete="off"
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
              <.input
                field={@form[:protection_value]}
                type="text"
                label="Spam answer"
                autocomplete="off"
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#ff9818] focus:ring-4 focus:ring-[#ff9818]/15"
              />
              <.input
                field={@form[:status]}
                type="select"
                label="Status"
                options={[{"Active", "A"}, {"Inactive", "D"}]}
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#159a50] focus:ring-4 focus:ring-[#159a50]/15"
              />
              <div class="lg:col-span-2">
                <.input
                  field={@form[:message]}
                  type="textarea"
                  label="Message"
                  class="min-h-40 w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition placeholder:text-[#a2aac0] focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
                />
              </div>
            </div>

            <div class="grid gap-4 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4 sm:grid-cols-3">
              <.input
                field={@form[:isagree]}
                type="checkbox"
                label="Consent received"
                class="rounded border-[#dce3ef] text-[#5261d6] focus:ring-[#5261d6]/20"
              />
              <.input
                field={@form[:created_by]}
                type="number"
                label="Created by"
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
              <.input
                field={@form[:updated_by]}
                type="number"
                label="Updated by"
                class="w-full rounded-lg border border-[#dce3ef] bg-white px-3.5 py-3 text-sm font-semibold text-[#11152b] shadow-sm outline-none transition focus:border-[#5261d6] focus:ring-4 focus:ring-[#5261d6]/15"
              />
            </div>

            <footer class="flex flex-col-reverse gap-3 border-t border-[#edf0f7] pt-5 sm:flex-row sm:justify-end">
              <.link
                navigate={return_path(@return_to, @feed_back)}
                class="inline-flex items-center justify-center rounded-lg border border-[#dde2ef] bg-white px-5 py-3 text-sm font-extrabold text-[#313957] transition hover:bg-[#f7f9fc]"
              >
                Cancel
              </.link>
              <.button
                phx-disable-with="Saving..."
                variant="primary"
                class="inline-flex items-center justify-center gap-2 rounded-lg bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_12px_26px_rgba(82,97,214,0.28)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2]"
              >
                <.icon name="hero-check" class="size-5" /> Save Feedback
              </.button>
            </footer>
          </.form>
        </section>
      </main>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> assign(:return_to, return_to(params["return_to"]))
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    feed_back = FeedBackService.get_feed_back!(id)

    socket
    |> assign(:page_title, "Edit Feed back")
    |> assign(:feed_back, feed_back)
    |> assign(:form, to_form(FeedBackService.change_feed_back(feed_back)))
  end

  defp apply_action(socket, :new, _params) do
    feed_back = %FeedBack{}

    socket
    |> assign(:page_title, "New Feed back")
    |> assign(:feed_back, feed_back)
    |> assign(:form, to_form(FeedBackService.change_feed_back(feed_back)))
  end

  @impl true
  def handle_event("validate", %{"feed_back" => feed_back_params}, socket) do
    changeset = FeedBackService.change_feed_back(socket.assigns.feed_back, feed_back_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"feed_back" => feed_back_params}, socket) do
    save_feed_back(socket, socket.assigns.live_action, feed_back_params)
  end

  defp save_feed_back(socket, :edit, feed_back_params) do
    case FeedBackService.update_feed_back(socket.assigns.feed_back, feed_back_params) do
      {:ok, feed_back} ->
        {:noreply,
         socket
         |> put_flash(:info, "Feed back updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, feed_back))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_feed_back(socket, :new, feed_back_params) do
    case FeedBackService.create_feed_back(feed_back_params) do
      {:ok, feed_back} ->
        {:noreply,
         socket
         |> put_flash(:info, "Feed back created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, feed_back))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _feed_back), do: ~p"/feedback"
  defp return_path("show", feed_back), do: ~p"/feedback/#{feed_back}"

  defp form_action_label(:new), do: "New"
  defp form_action_label(:edit), do: "Edit"
  defp form_action_label(_action), do: "Manage"
end
