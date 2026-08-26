defmodule NacAppWeb.Layouts do
  @moduledoc """
  Application layout components.
  """
  use NacAppWeb, :html

  embed_templates "layouts/*"

  attr :flash, :map, default: %{}, doc: "the map of flash messages to display"
  attr :current_user, :any, default: nil
  attr :current_scope, :any, default: nil
  slot :inner_block, required: true

  def app(assigns) do
    assigns =
      assigns
      |> assign(:show_region?, can?(assigns.current_user, "view_region"))
      |> assign(:show_ministers?, can?(assigns.current_user, "view_minister"))
      |> assign(:show_choir_leaders?, can?(assigns.current_user, "view_choir_leader"))
      |> assign(:show_dashboard_search?, can?(assigns.current_user, "view_dashboard_search"))
      |> assign(
        :show_dashboard_notifications?,
        can?(assigns.current_user, "view_dashboard_notifications")
      )
      |> assign(:username, username(assigns.current_user))
      |> assign(:user_initials, user_initials(assigns.current_user))
      |> assign(:current_user_id, current_user_id(assigns.current_user))

    ~H"""
    <main id="app-layout" class="min-h-screen bg-[#f6f8ff] text-[#11152b]">
      <.flash_group flash={@flash} />
      <section class="grid min-h-screen min-w-0 bg-white lg:grid-cols-[17rem_minmax(0,1fr)]">
        <.dashboard_sidebar
          current_user={@current_user}
          show_region?={@show_region?}
          show_ministers?={@show_ministers?}
          show_choir_leaders?={@show_choir_leaders?}
        />
        <div class="min-w-0 bg-[#f8f9fe] lg:h-screen lg:overflow-y-auto">
          <.dashboard_header
            current_user={@current_user}
            current_user_id={@current_user_id}
            username={@username}
            user_initials={@user_initials}
            show_dashboard_search?={@show_dashboard_search?}
            show_dashboard_notifications?={@show_dashboard_notifications?}
            show_ministers?={@show_ministers?}
          />
          {render_slot(@inner_block)}
        </div>
      </section>
    </main>
    """
  end

  attr :current_user, :any, default: nil
  attr :current_user_id, :any, default: nil
  attr :username, :string, required: true
  attr :user_initials, :string, required: true
  attr :show_dashboard_search?, :boolean, default: false
  attr :show_dashboard_notifications?, :boolean, default: false
  attr :show_ministers?, :boolean, default: false

  def dashboard_header(assigns) do
    ~H"""
    <header
      id="dashboard-content-header"
      class="sticky top-0 z-40 flex flex-col gap-4 border-b border-[#eef0fb] bg-[#f8f9fe]/95 px-4 py-5 backdrop-blur-xl sm:px-6 md:flex-row md:items-center md:justify-between lg:px-8 xl:px-10"
    >
      <div class="hidden md:block"></div>

      <div class="flex items-center gap-3 text-[#17182f]">
        <div
          :if={@show_dashboard_search?}
          class="relative"
          data-dashboard-menu-root
          data-dashboard-search-endpoint={~p"/global_search"}
        >
          <button
            id="dashboard-search-button"
            type="button"
            class="grid size-10 place-items-center rounded-full transition hover:bg-[#f5f6fb] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/15"
            aria-label="Search"
            aria-expanded="false"
            aria-controls="dashboard-search-panel"
            data-dashboard-menu-toggle
          >
            <.icon name="hero-magnifying-glass" class="size-5" />
          </button>

          <div
            id="dashboard-search-panel"
            class="absolute right-0 top-12 z-50 w-[min(22rem,calc(100vw-2rem))] rounded-2xl border border-[#eef0fb] bg-white p-4 text-left shadow-[0_24px_60px_rgba(26,35,91,0.16)]"
            role="dialog"
            aria-label="Dashboard search"
            hidden
            data-dashboard-menu-panel
          >
            <form id="dashboard-search-form" data-dashboard-search-form>
              <label
                for="dashboard-search-input"
                class="mb-2 block text-xs font-extrabold uppercase tracking-[0.14em] text-[#8d93b1]"
              >
                Search system
              </label>
              <div class="flex items-center gap-2 rounded-xl border border-[#dfe5f2] bg-[#f8f9fe] px-3 py-2 focus-within:border-[#5261d6] focus-within:ring-4 focus-within:ring-[#5261d6]/10">
                <.icon name="hero-magnifying-glass" class="size-4 text-[#8d93b1]" />
                <input
                  id="dashboard-search-input"
                  type="search"
                  class="min-w-0 flex-1 bg-transparent text-sm font-bold text-[#11152b] outline-none placeholder:text-[#a2aac0]"
                  placeholder="Find registers, users, tickets..."
                  autocomplete="off"
                  data-dashboard-search-input
                />
              </div>
            </form>

            <div class="mt-3 max-h-72 space-y-1 overflow-y-auto" data-dashboard-search-results>
              <.dashboard_search_link
                :if={can?(@current_user, "view_church_register")}
                navigate={~p"/church_register"}
                icon="hero-clipboard-document-check"
              >
                Church Register
              </.dashboard_search_link>
              <.dashboard_search_link
                :if={can?(@current_user, "view_attendance_register")}
                navigate={~p"/attendance_register"}
                icon="hero-clipboard-document-check"
              >
                Attendance
              </.dashboard_search_link>
              <.dashboard_search_link
                :if={can?(@current_user, "view_user")}
                navigate={~p"/user_manage"}
                icon="hero-identification"
              >
                User Management
              </.dashboard_search_link>
              <.dashboard_search_link
                :if={@show_ministers?}
                navigate={~p"/apostles"}
                icon="hero-academic-cap"
              >
                Ministers Management
              </.dashboard_search_link>
              <.dashboard_search_link
                :if={can?(@current_user, "view_announcement")}
                navigate={~p"/announcements"}
                icon="hero-megaphone"
              >
                Announcements
              </.dashboard_search_link>
              <.dashboard_search_link
                :if={can?(@current_user, "view_ticket_allocation")}
                navigate={~p"/ticket_allocation"}
                icon="hero-ticket"
              >
                Ticket Allocation
              </.dashboard_search_link>
              <p
                class="hidden rounded-xl bg-[#f8f9fe] px-3 py-4 text-center text-sm font-bold text-[#8d93b1]"
                data-dashboard-search-empty
              >
                No matching results.
              </p>
            </div>
          </div>
        </div>

        <div :if={@show_dashboard_notifications?} class="relative" data-dashboard-menu-root>
          <button
            id="dashboard-notifications-button"
            type="button"
            class="relative grid size-10 place-items-center rounded-full transition hover:bg-[#f5f6fb] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/15"
            aria-label="Notifications"
            aria-expanded="false"
            aria-controls="dashboard-notifications-panel"
            data-dashboard-menu-toggle
          >
            <.icon name="hero-bell" class="size-5" />
            <span class="absolute right-2 top-2 size-2 rounded-full bg-[#ff7a80]"></span>
          </button>

          <div
            id="dashboard-notifications-panel"
            class="absolute right-0 top-12 z-50 w-[min(20rem,calc(100vw-2rem))] rounded-2xl border border-[#eef0fb] bg-white p-4 text-left shadow-[0_24px_60px_rgba(26,35,91,0.16)]"
            role="dialog"
            aria-label="Notifications"
            hidden
            data-dashboard-menu-panel
          >
            <div class="flex items-center justify-between">
              <h2 class="text-sm font-extrabold text-[#11152b]">Notifications</h2>
              <span class="rounded-full bg-[#fff5f5] px-2 py-1 text-[0.65rem] font-extrabold text-[#ff7a80]">
                New
              </span>
            </div>
            <div class="mt-4 rounded-xl bg-[#f8f9fe] px-4 py-5 text-center">
              <.icon name="hero-bell-alert" class="mx-auto size-7 text-[#8d93b1]" />
              <p class="mt-2 text-sm font-extrabold text-[#252b50]">No new notifications</p>
              <p class="mt-1 text-xs font-semibold text-[#8d93b1]">
                Updates and alerts will appear here.
              </p>
            </div>
            <.link
              :if={can?(@current_user, "view_announcement")}
              navigate={~p"/announcements"}
              class="mt-3 flex items-center justify-center gap-2 rounded-xl bg-[#5261d6] px-4 py-2.5 text-sm font-extrabold text-white transition hover:bg-[#3d49b2]"
            >
              <.icon name="hero-megaphone" class="size-4" /> View announcements
            </.link>
          </div>
        </div>

        <div class="relative" data-dashboard-menu-root>
          <button
            id="dashboard-user-menu-button"
            type="button"
            class="flex items-center gap-3 rounded-full py-1 pl-1 pr-2 transition hover:bg-[#f5f6fb] focus:outline-none focus:ring-4 focus:ring-[#5261d6]/15"
            aria-label="User menu"
            aria-expanded="false"
            aria-controls="dashboard-user-menu-panel"
            data-dashboard-menu-toggle
          >
            <span
              aria-label={@username}
              class="grid size-9 place-items-center rounded-full bg-[#10143b] text-sm font-extrabold text-white ring-2 ring-[#eef0fb]"
            >
              {@user_initials}
            </span>
            <span class="hidden text-sm font-bold sm:inline">{@username}</span>
            <.icon name="hero-chevron-down" class="size-4 text-[#8d93b1]" />
          </button>

          <div
            id="dashboard-user-menu-panel"
            class="absolute right-0 top-12 z-50 w-[min(18rem,calc(100vw-2rem))] rounded-2xl border border-[#eef0fb] bg-white p-2 text-left shadow-[0_24px_60px_rgba(26,35,91,0.16)]"
            role="menu"
            aria-label="User menu"
            hidden
            data-dashboard-menu-panel
          >
            <div class="border-b border-[#eef0fb] px-3 py-3">
              <p class="text-sm font-extrabold text-[#11152b]">{@username}</p>
              <p class="text-xs font-semibold text-[#8d93b1]">Signed in</p>
            </div>
            <.link
              id="dashboard-profile-link"
              navigate={profile_path(@current_user_id)}
              class="mt-2 flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-bold text-[#252b50] transition hover:bg-[#f5f7ff]"
              role="menuitem"
            >
              <.icon name="hero-user-circle" class="size-5 text-[#5261d6]" /> Edit Profile
            </.link>
            <.link
              id="dashboard-change-password-link"
              navigate={password_path(@current_user_id)}
              class="flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-bold text-[#252b50] transition hover:bg-[#f5f7ff]"
              role="menuitem"
            >
              <.icon name="hero-lock-closed" class="size-5 text-[#5261d6]" /> Change Password
            </.link>
            <.link
              id="dashboard-user-logout-link"
              href={~p"/users/log_out"}
              class="flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-bold text-[#d88400] transition hover:bg-[#fff7e8]"
              role="menuitem"
            >
              <.icon name="hero-arrow-left-on-rectangle" class="size-5" /> Log out
            </.link>
          </div>
        </div>
      </div>
    </header>
    """
  end

  attr :current_user, :any, default: nil
  attr :show_region?, :boolean, default: false
  attr :show_ministers?, :boolean, default: false
  attr :show_choir_leaders?, :boolean, default: false

  def dashboard_sidebar(assigns) do
    ~H"""
    <div id="dashboard-navigation" class="nac-app-navigation">
      <button
        id="dashboard-navigation-toggle"
        type="button"
        class="nac-app-navigation-toggle sticky top-0 z-40 flex w-full cursor-pointer items-center justify-between gap-3 border-b border-white/10 bg-[#10143b] px-4 py-3 text-white shadow-[0_16px_36px_rgba(16,20,59,0.22)] lg:hidden"
        aria-controls="dashboard-sidebar"
        aria-expanded="false"
        data-sidebar-shell-toggle
      >
        <span class="inline-flex min-w-0 items-center gap-3">
          <span class="grid size-10 shrink-0 place-items-center overflow-hidden rounded-lg bg-white">
            <img src={~p"/images/image2.png"} alt="NAC" class="h-full w-full object-cover" />
          </span>
          <span class="truncate text-sm font-extrabold">NAC Menu</span>
        </span>
        <.icon name="hero-bars-3" class="size-6" />
      </button>

      <aside
        id="dashboard-sidebar"
        class="flex flex-col bg-[#10143b] px-4 py-5 text-[#74799b] sm:px-5 lg:sticky lg:top-0 lg:h-screen lg:overflow-y-auto lg:py-7"
      >
        <.link navigate={~p"/dashboard"} class="flex items-center gap-3 text-white">
          <span class="grid size-12 place-items-center overflow-hidden rounded-xl bg-white shadow-[0_12px_24px_rgba(255,152,24,0.22)]">
            <img src={~p"/images/image2.png"} alt="NAC" class="h-full w-full object-cover" />
          </span>
          <span class="text-base font-extrabold">NAC</span>
        </.link>

        <nav class="mt-6 grid gap-2 text-sm font-bold sm:grid-cols-2 lg:mt-10 lg:block lg:space-y-2">
          <.sidebar_link
            id="dashboard-overview-link"
            navigate={~p"/dashboard"}
            icon="hero-chart-bar-square"
          >
            Overview
          </.sidebar_link>

          <.sidebar_menu
            :if={can?(@current_user, "view_user")}
            id="dashboard-users-menu"
            menu="users"
            icon="hero-users"
            label="Users"
          >
            <.sidebar_child_link
              :if={can?(@current_user, "view_user")}
              id="dashboard-user-management-link"
              navigate={~p"/user_manage"}
              icon="hero-identification"
            >
              User Management
            </.sidebar_child_link>
          </.sidebar_menu>

          <.sidebar_menu
            :if={
              can?(@current_user, "view_apostle_area") or
                can?(@current_user, "view_apostle_district") or
                can?(@current_user, "view_apostle_sub_district") or
                can?(@current_user, "view_congregation")
            }
            id="dashboard-locale-menu"
            menu="locale"
            icon="hero-map-pin"
            label="Locale"
          >
            <.sidebar_child_link
              :if={can?(@current_user, "view_apostle_area")}
              id="dashboard-apostle-area-link"
              navigate={~p"/apostlearea"}
              icon="hero-map"
            >
              Apostle Area
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={can?(@current_user, "view_apostle_district")}
              id="dashboard-apostle-district-link"
              navigate={~p"/apostledistricts"}
              icon="hero-map-pin"
            >
              District
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={can?(@current_user, "view_apostle_sub_district")}
              id="dashboard-apostle-sub-district-link"
              navigate={~p"/apostlesubdistricts"}
              icon="hero-map-pin"
            >
              Sub-District
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={can?(@current_user, "view_congregation")}
              id="dashboard-apostle-congregation-link"
              navigate={~p"/congregations"}
              icon="hero-home-modern"
            >
              Congregation
            </.sidebar_child_link>
          </.sidebar_menu>

          <.sidebar_menu
            :if={
              @show_region? or can?(@current_user, "view_apostle_area_register") or
                can?(@current_user, "view_apostle_district_register") or
                can?(@current_user, "view_congregation_register") or
                can?(@current_user, "view_attendance_register") or
                can?(@current_user, "view_church_register") or
                can?(@current_user, "view_orchestra_member") or
                can?(@current_user, "view_orchestra_instrument")
            }
            id="dashboard-register-menu"
            menu="register"
            icon="hero-clipboard-document-list"
            label="Register"
          >
            <details
              id="dashboard-choir-register-menu"
              class="group/choir"
              data-sidebar-menu="choir-register"
            >
              <summary class="flex cursor-pointer list-none items-center gap-2 rounded-lg px-3 py-2 text-sm text-[#9aa0c0] transition hover:bg-white/5 hover:text-white [&::-webkit-details-marker]:hidden">
                <.icon name="hero-musical-note" class="size-4" /> Choir Register
                <.icon
                  name="hero-chevron-down"
                  class="ml-auto size-3.5 transition group-open/choir:rotate-180"
                />
              </summary>
              <div class="mt-1 space-y-1 pl-6">
                <.sidebar_child_link
                  :if={@show_region?}
                  id="dashboard-region-link"
                  navigate={~p"/region"}
                  icon="hero-globe-alt"
                >
                  Region
                </.sidebar_child_link>
                <.sidebar_child_link
                  :if={can?(@current_user, "view_apostle_area_register")}
                  id="dashboard-apostle-area-register-link"
                  navigate={~p"/apostle_area_register"}
                  icon="hero-map"
                >
                  Apostle Area
                </.sidebar_child_link>
                <.sidebar_child_link
                  :if={can?(@current_user, "view_apostle_district_register")}
                  id="dashboard-apostle-district-register-link"
                  navigate={~p"/apostle_district_register"}
                  icon="hero-map-pin"
                >
                  District
                </.sidebar_child_link>
                <.sidebar_child_link
                  :if={can?(@current_user, "view_congregation_register")}
                  id="dashboard-apostle-congregation-register-link"
                  navigate={~p"/apostle_congregation_register"}
                  icon="hero-home-modern"
                >
                  Congregation
                </.sidebar_child_link>
              </div>
            </details>

            <.sidebar_child_link
              :if={can?(@current_user, "view_attendance_register")}
              id="layout-attendance-register-link"
              navigate={~p"/attendance_register"}
              icon="hero-clipboard-document-check"
            >
              Attendance
            </.sidebar_child_link>
            <details
              :if={
                can?(@current_user, "view_orchestra_member") or
                  can?(@current_user, "view_orchestra_instrument")
              }
              id="dashboard-orchestra-register-menu"
              class="group/orchestra"
              data-sidebar-menu="orchestra-register"
            >
              <summary class="flex cursor-pointer list-none items-center gap-2 rounded-lg px-3 py-2 text-sm text-[#9aa0c0] transition hover:bg-white/5 hover:text-white [&::-webkit-details-marker]:hidden">
                <.icon name="hero-musical-note" class="size-4" /> Orchestra Register
                <.icon
                  name="hero-chevron-down"
                  class="ml-auto size-3.5 transition group-open/orchestra:rotate-180"
                />
              </summary>
              <div class="mt-1 space-y-1 pl-6">
                <.sidebar_child_link
                  :if={can?(@current_user, "view_orchestra_member")}
                  id="layout-orchestra-members-link"
                  navigate={~p"/orchestra_members"}
                  icon="hero-users"
                >
                  Orchestra Members
                </.sidebar_child_link>
                <.sidebar_child_link
                  :if={can?(@current_user, "view_orchestra_instrument")}
                  id="layout-orchestra-instruments-link"
                  navigate={~p"/orchestra_instruments"}
                  icon="hero-musical-note"
                >
                  Instruments
                </.sidebar_child_link>
              </div>
            </details>
            <.sidebar_child_link
              :if={can?(@current_user, "view_church_register")}
              id="layout-church-register-link"
              navigate={~p"/church_register"}
              icon="hero-clipboard-document-check"
            >
              Church Register
            </.sidebar_child_link>
          </.sidebar_menu>

          <.sidebar_menu
            :if={can?(@current_user, "view_choir_group") or can?(@current_user, "view_choir_leader")}
            id="layout-music-leaders-menu"
            menu="music-leaders"
            icon="hero-musical-note"
            label="Music Leaders"
          >
            <.sidebar_child_link
              :if={can?(@current_user, "view_choir_group")}
              id="dashboard-main-choir-management-link"
              navigate={~p"/choir_group_management"}
              icon="hero-musical-note"
            >
              Choir groups
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={can?(@current_user, "view_choir_leader")}
              id="dashboard-orchestra-choir-management-link"
              navigate={~p"/choir_leader_management"}
              icon="hero-musical-note"
            >
              Choir leaders
            </.sidebar_child_link>
          </.sidebar_menu>

          <.sidebar_menu
            :if={
              can?(@current_user, "view_ticket_class") or
                can?(@current_user, "view_ticket_allocation")
            }
            id="dashboard-tickets-menu"
            menu="tickets"
            icon="hero-ticket"
            label="Ticket Management"
          >
            <.sidebar_child_link
              :if={can?(@current_user, "view_ticket_class")}
              id="dashboard-apostle-area-ticket-link"
              navigate={~p"/ticket_class"}
              icon="hero-ticket"
            >
              Ticket Class
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={can?(@current_user, "view_ticket_allocation")}
              id="dashboard-apostle-congregation-ticket-link"
              navigate={~p"/ticket_allocation"}
              icon="hero-ticket"
            >
              Ticket Allocation
            </.sidebar_child_link>
          </.sidebar_menu>

          <.sidebar_menu
            :if={@show_ministers?}
            id="layout-ministers-menu"
            menu="ministers"
            icon="hero-briefcase"
            label="Ministers"
          >
            <.sidebar_child_link
              id="layout-minister-management-link"
              navigate={~p"/minister_manage"}
              icon="hero-briefcase"
            >
              Ministerial Maintenance
            </.sidebar_child_link>
            <.sidebar_child_link
              id="dashboard-apostle-management-link"
              navigate={~p"/apostles"}
              icon="hero-academic-cap"
            >
              Ministers Management
            </.sidebar_child_link>
          </.sidebar_menu>

          <.sidebar_menu
            :if={
              can?(@current_user, "view_user_role") or can?(@current_user, "view_theme") or
                can?(@current_user, "view_program_event") or
                can?(@current_user, "view_history_entry") or
                can?(@current_user, "view_announcement") or
                can?(@current_user, "view_choir_level") or
                can?(@current_user, "view_feedback") or
                can_access?(@current_user, "/rehearsal_plans")
            }
            id="dashboard-settings-menu"
            menu="settings"
            icon="hero-cog-6-tooth"
            label="Settings"
          >
            <.sidebar_child_link
              :if={can?(@current_user, "view_user_role")}
              id="dashboard-roles-link"
              navigate={~p"/roles"}
              icon="hero-key"
            >
              Role Management
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={can_access?(@current_user, "/rehearsal_plans")}
              navigate={~p"/rehearsal_plans"}
              icon="hero-musical-note"
            >
              Add Rehearsal plan
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={can?(@current_user, "view_theme")}
              id="dashboard-choir-events-link"
              navigate={~p"/themes"}
              icon="hero-musical-note"
            >
              Add Yearly Theme
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={can?(@current_user, "view_program_event")}
              id="dashboard-program-events-link"
              navigate={~p"/program_events"}
              icon="hero-calendar-days"
            >
              Program Events
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={can?(@current_user, "view_history_entry")}
              id="dashboard-history-settings-link"
              navigate={~p"/history_settings"}
              icon="hero-clock"
            >
              Page History
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={can?(@current_user, "view_announcement")}
              id="dashboard-announcements-link"
              navigate={~p"/announcements"}
              icon="hero-megaphone"
            >
              Add Announcement
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={can?(@current_user, "view_choir_level")}
              navigate={~p"/choirlevels"}
              icon="hero-adjustments-horizontal"
            >
              Choir Levels
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={can?(@current_user, "view_feedback")}
              navigate={~p"/feedback"}
              icon="hero-chat-bubble-left-right"
            >
              Feedback
            </.sidebar_child_link>
          </.sidebar_menu>

          <.sidebar_menu
            :if={
              can?(@current_user, "view_pdf_music") or
                can?(@current_user, "view_audio_class_group") or
                can?(@current_user, "view_audio_music")
            }
            id="dashboard-pdf-music-menu"
            menu="pdf_music"
            icon="hero-document-text"
            label="PDF Music Management"
          >
            <.sidebar_child_link
              :if={can?(@current_user, "view_pdf_music")}
              navigate={~p"/pdf_music_management"}
              icon="hero-document-text"
            >
              PDF Music Management
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={can?(@current_user, "view_audio_class_group")}
              navigate={~p"/audio_class_group"}
              icon="hero-speaker-wave"
            >
              Audio Class Group
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={can?(@current_user, "view_audio_music")}
              navigate={~p"/audio_music_management"}
              icon="hero-musical-note"
            >
              Audio Management
            </.sidebar_child_link>
          </.sidebar_menu>

          <.sidebar_menu
            :if={can?(@current_user, "reports")}
            id="dashboard-reports-menu"
            menu="reports"
            icon="hero-chart-pie"
            label="Reports"
          >
            <.sidebar_child_link navigate={~p"/choir_reports"} icon="hero-chart-pie">
              Choir Reports
            </.sidebar_child_link>
            <.sidebar_child_link navigate={~p"/music_pdf_reports"} icon="hero-document-chart-bar">
              Music PDF Reports
            </.sidebar_child_link>
            <.sidebar_child_link
              :if={@show_choir_leaders?}
              navigate={~p"/music_leaders_reports"}
              icon="hero-user-group"
            >
              Music Leaders Reports
            </.sidebar_child_link>
          </.sidebar_menu>

          <div class="mt-6 grid gap-2 text-sm font-bold sm:grid-cols-3 lg:mt-auto lg:block lg:space-y-2">
            <.sidebar_link
              :if={can?(@current_user, "view_log")}
              navigate={~p"/logs"}
              icon="hero-chat-bubble-left-right"
            >
              Logs
            </.sidebar_link>
          </div>
        </nav>
      </aside>
    </div>
    """
  end

  attr :id, :string, default: nil
  attr :menu, :string, required: true
  attr :icon, :string, required: true
  attr :label, :string, required: true
  slot :inner_block, required: true

  def sidebar_menu(assigns) do
    ~H"""
    <details id={@id} class="group" data-sidebar-menu={@menu}>
      <summary class="flex cursor-pointer list-none items-center gap-3 rounded-xl px-3 py-3 transition hover:bg-white/5 hover:text-white [&::-webkit-details-marker]:hidden">
        <.icon name={@icon} class="size-5" /> {@label}
        <.icon name="hero-chevron-down" class="ml-auto size-4 transition group-open:rotate-180" />
      </summary>
      <div class="mt-1 space-y-1 pl-8">
        {render_slot(@inner_block)}
      </div>
    </details>
    """
  end

  attr :id, :string, default: nil
  attr :navigate, :string, required: true
  attr :icon, :string, required: true
  slot :inner_block, required: true

  def sidebar_link(assigns) do
    ~H"""
    <.link
      id={@id}
      navigate={@navigate}
      class="flex items-center gap-3 rounded-xl px-3 py-3 transition hover:bg-white/5 hover:text-white"
    >
      <.icon name={@icon} class="size-5" /> {render_slot(@inner_block)}
    </.link>
    """
  end

  attr :id, :string, default: nil
  attr :navigate, :string, required: true
  attr :icon, :string, required: true
  slot :inner_block, required: true

  def sidebar_child_link(assigns) do
    ~H"""
    <.link
      id={@id}
      navigate={@navigate}
      class="flex items-center gap-2 rounded-lg px-3 py-2 text-sm text-[#9aa0c0] transition hover:bg-white/5 hover:text-white"
    >
      <.icon name={@icon} class="size-4" /> {render_slot(@inner_block)}
    </.link>
    """
  end

  attr :navigate, :string, required: true
  attr :icon, :string, required: true
  slot :inner_block, required: true

  def dashboard_search_link(assigns) do
    ~H"""
    <.link
      navigate={@navigate}
      class="flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-bold text-[#252b50] transition hover:bg-[#f5f7ff]"
      data-dashboard-search-item
    >
      <.icon name={@icon} class="size-4 text-[#5261d6]" /> {render_slot(@inner_block)}
    </.link>
    """
  end

  attr :flash, :map, default: %{}, doc: "the map of flash messages to display"

  def flash_group(assigns) do
    ~H"""
    <.flash kind={:info} flash={@flash} />
    <.flash kind={:error} flash={@flash} />
    """
  end

  defp can_access?(current_user, path) do
    can?(current_user, NacAppWeb.RoleAccess.permission_for_path(path))
  end

  defp username(nil), do: "User"

  defp username(user) do
    [Map.get(user, :first_name), Map.get(user, :second_name)]
    |> Enum.map(&(&1 |> to_string() |> String.trim()))
    |> Enum.reject(&(&1 == ""))
    |> Enum.join(" ")
    |> case do
      "" -> Map.get(user, :email) || "User"
      name -> name
    end
  end

  defp user_initials(nil), do: "U"

  defp user_initials(user) do
    [Map.get(user, :first_name), Map.get(user, :second_name)]
    |> Enum.map(fn name ->
      name
      |> to_string()
      |> String.trim()
      |> String.first()
    end)
    |> Enum.reject(&is_nil/1)
    |> Enum.join()
    |> String.upcase()
    |> case do
      "" -> "U"
      initials -> initials
    end
  end

  defp current_user_id(nil), do: nil
  defp current_user_id(user), do: Map.get(user, :id)

  defp profile_path(nil), do: ~p"/user_manage"
  defp profile_path(user_id), do: ~p"/user/#{user_id}/edit"

  defp password_path(nil), do: ~p"/user_manage"
  defp password_path(user_id), do: ~p"/user/#{user_id}/edit?change_password=true"
end
