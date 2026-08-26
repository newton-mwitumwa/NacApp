defmodule NacAppWeb.FeedBackLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.FeedBackService
  alias NacApp.User

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <main
        id="feedback-show-page"
        class="min-h-screen w-full bg-[#f7f8fd] px-3 py-5 text-[#151936] sm:px-5 lg:px-8"
      >
        <div class="flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p class="text-xs font-extrabold uppercase tracking-[0.22em] text-[#5261d6]">
              Contact management
            </p>
            <h2 class="mt-2 text-3xl font-extrabold tracking-normal text-[#11152b]">
              Feedback #{@feed_back.id}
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
              <li class="text-[#5f6682]">Show</li>
            </ol>
          </div>

          <div class="flex flex-col gap-3 sm:flex-row sm:items-center">
            <.link
              id="feedback-show-back"
              navigate={~p"/feedback"}
              class="inline-flex items-center justify-center gap-2 rounded-full border border-[#dde2ef] bg-white px-5 py-3 text-sm font-extrabold text-[#5261d6] shadow-sm transition hover:border-[#5261d6]/40 hover:bg-[#f7f8ff]"
            >
              <.icon name="hero-arrow-left" class="size-5" /> Back
            </.link>
            <.link
              id="feedback-show-edit"
              navigate={~p"/feedback/#{@feed_back}/edit?return_to=show"}
              class="inline-flex items-center justify-center gap-2 rounded-full bg-[#5261d6] px-5 py-3 text-sm font-extrabold text-white shadow-[0_14px_28px_rgba(82,97,214,0.24)] transition hover:-translate-y-0.5 hover:bg-[#3d49b2]"
            >
              <.icon name="hero-pencil-square" class="size-5" /> Edit
            </.link>
          </div>
        </div>

        <section class="mt-7 grid gap-5 xl:grid-cols-[0.9fr_1.1fr]">
          <div class="rounded-2xl border border-[#e8ebf6] bg-white p-5 shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
            <div class="flex items-start gap-4">
              <span class="grid size-14 shrink-0 place-items-center rounded-2xl bg-[#eef1ff] text-lg font-extrabold text-[#5261d6]">
                {initials(@feed_back.reporter_name)}
              </span>
              <div class="min-w-0">
                <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#5261d6]">
                  Reporter
                </p>
                <h3 class="mt-1 break-words text-2xl font-extrabold text-[#11152b]">
                  {blank(@feed_back.reporter_name)}
                </h3>
                <p class="mt-2 break-words text-sm font-semibold text-[#626987]">
                  {blank(@feed_back.reporter_email)}
                </p>
              </div>
            </div>

            <div class="mt-6 grid gap-3 sm:grid-cols-2">
              <.fact
                icon="hero-check-badge"
                label="Consent"
                value={consent_label(@feed_back.isagree)}
                tone={if(@feed_back.isagree, do: "green", else: "amber")}
              />
              <.fact
                icon="hero-signal"
                label="Status"
                value={status_label(@feed_back.status)}
                tone={if(active_status?(@feed_back.status), do: "green", else: "blue")}
              />
              <.fact
                icon="hero-shield-check"
                label="Spam Answer"
                value={blank(@feed_back.protection_value)}
                tone="amber"
              />
              <.fact
                icon="hero-clock"
                label="Created"
                value={format_datetime(@feed_back.inserted_at)}
                tone="blue"
              />
            </div>
          </div>

          <div class="rounded-2xl border border-[#e8ebf6] bg-white p-5 shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
            <div class="flex items-center gap-3">
              <span class="grid size-11 place-items-center rounded-xl bg-[#fff7e8] text-[#d88400]">
                <.icon name="hero-chat-bubble-left-ellipsis" class="size-6" />
              </span>
              <div>
                <p class="text-xs font-extrabold uppercase tracking-[0.2em] text-[#d88400]">
                  Message
                </p>
                <h3 class="mt-1 text-xl font-extrabold text-[#11152b]">Contact Feedback</h3>
              </div>
            </div>

            <div class="mt-5 rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-5">
              <p class="whitespace-pre-wrap break-words text-sm font-semibold leading-7 text-[#313957]">
                {blank(@feed_back.message)}
              </p>
            </div>
          </div>
        </section>

        <section class="mt-5 rounded-2xl border border-[#e8ebf6] bg-white p-5 shadow-[0_20px_60px_rgba(20,27,72,0.08)]">
          <div class="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
            <.detail label="Created by" value={audit_name(@audit_user_names, @feed_back.created_by)} />
            <.detail label="Updated by" value={audit_name(@audit_user_names, @feed_back.updated_by)} />
            <.detail label="Updated" value={format_datetime(@feed_back.updated_at)} />
            <.detail label="Record ID" value={"##{@feed_back.id}"} />
          </div>
        </section>
      </main>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    feed_back = FeedBackService.get_feed_back!(id)

    {:ok,
     socket
     |> assign(:page_title, "Show Feed back")
     |> assign(:feed_back, feed_back)
     |> assign(:audit_user_names, audit_user_names(feed_back))}
  end

  attr :icon, :string, required: true
  attr :label, :string, required: true
  attr :value, :string, required: true
  attr :tone, :string, default: "blue"

  defp fact(assigns) do
    ~H"""
    <div class={[
      "rounded-xl border p-4",
      @tone == "green" && "border-[#d8f4e2] bg-[#f4fcf7]",
      @tone == "amber" && "border-[#ffe8bd] bg-[#fffaf0]",
      @tone == "blue" && "border-[#e1e6ff] bg-[#f7f8ff]"
    ]}>
      <div class="flex items-center gap-3">
        <span class={[
          "grid size-9 place-items-center rounded-lg",
          @tone == "green" && "bg-[#eafaf0] text-[#159a50]",
          @tone == "amber" && "bg-[#fff1d6] text-[#d88400]",
          @tone == "blue" && "bg-[#eef1ff] text-[#5261d6]"
        ]}>
          <.icon name={@icon} class="size-5" />
        </span>
        <div class="min-w-0">
          <p class="text-xs font-extrabold uppercase tracking-wide text-[#8b92ad]">{@label}</p>
          <p class="mt-1 break-words text-sm font-extrabold text-[#151936]">{@value}</p>
        </div>
      </div>
    </div>
    """
  end

  attr :label, :string, required: true
  attr :value, :string, required: true

  defp detail(assigns) do
    ~H"""
    <div class="rounded-xl border border-[#edf0f7] bg-[#fcfdff] p-4">
      <p class="text-xs font-extrabold uppercase tracking-wide text-[#8b92ad]">{@label}</p>
      <p class="mt-2 break-words text-sm font-extrabold text-[#151936]">{@value}</p>
    </div>
    """
  end

  defp audit_user_names(feed_back) do
    [feed_back.created_by, feed_back.updated_by]
    |> Enum.reject(&(&1 in [nil, 0]))
    |> User.user_name_map()
  end

  defp audit_name(_names, nil), do: "-"
  defp audit_name(_names, 0), do: "Public contact"
  defp audit_name(names, id), do: Map.get(names, id, "User #{id}")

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
      "" -> "F"
      value -> value
    end
  end

  defp consent_label(true), do: "Agreed"
  defp consent_label(_value), do: "Not agreed"

  defp active_status?(status), do: status in ["A", "active", "Active"]
  defp status_label(status), do: if(active_status?(status), do: "Active", else: "Inactive")

  defp format_datetime(nil), do: "-"

  defp format_datetime(%DateTime{} = datetime) do
    Calendar.strftime(datetime, "%d/%m/%Y %H:%M:%S")
  end

  defp format_datetime(%NaiveDateTime{} = datetime) do
    Calendar.strftime(datetime, "%d/%m/%Y %H:%M:%S")
  end

  defp blank(nil), do: "-"
  defp blank(""), do: "-"
  defp blank(value), do: value
end
