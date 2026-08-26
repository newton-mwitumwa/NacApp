defmodule NacAppWeb.Router do
  use NacAppWeb, :router

  import NacAppWeb.UserAuth

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {NacAppWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :put_no_store_headers
    plug :fetch_current_user
  end

  pipeline :public_browser_without_csrf do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {NacAppWeb.Layouts, :root}
    plug :put_secure_browser_headers
    plug :put_no_store_headers
    plug :fetch_current_user
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :authorized_user do
    plug :require_authenticated_user
    plug :require_authorized_role
  end

  scope "/", NacAppWeb do
    pipe_through :browser

    get "/", PageController, :home

    get "/.well-known/appspecific/com.chrome.devtools.json",
        PageController,
        :chrome_devtools_config

    get "/register_attendance", PageController, :attendance_register
    post "/register_attendance", PageController, :submit_attendance_register
    get "/qr_attendance/code.svg", PageController, :qr_attendance_code
    get "/qr_attendance", PageController, :qr_attendance
    get "/register_choir_member", PageController, :choir_member_register
    post "/register_choir_member", PageController, :submit_choir_member_register
    post "/contact", PageController, :contact_message
    post "/users/log_in", UserSessionController, :create
    get "/users/log_out", UserSessionController, :delete
    delete "/users/log_out", UserSessionController, :delete
  end

  scope "/", NacAppWeb do
    pipe_through :public_browser_without_csrf

    post "/qr_attendance", PageController, :submit_qr_attendance
  end

  scope "/", NacAppWeb do
    pipe_through [:browser, :authorized_user]

    get "/dashboard", PageController, :dashboard
    get "/global_search", GlobalSearchController, :index
    post "/users/session/keep_alive", UserSessionController, :keep_alive

    live_session :authenticated,
      on_mount: [
        {NacAppWeb.UserAuth, :mount_current_user},
        {NacAppWeb.UserAuth, :require_authorized_role}
      ] do
      live "/user", UsersLive.Index, :index
      live "/user_manage", UsersLive.Index, :index
      live "/user/new", UsersLive.Index, :new
      live "/user/:id/view", UsersLive.Index, :view
      live "/user/:id", UsersLive.Show, :show
      live "/user/:id/edit", UsersLive.Index, :edit

      live "/apostlearea", ApostleareasLive.Index, :index
      live "/apostlearea/new", ApostleareasLive.Index, :new
      live "/apostlearea/:id/view", ApostleareasLive.Index, :view
      live "/apostlearea/:id", ApostleareasLive.Show, :show
      live "/apostlearea/:id/edit", ApostleareasLive.Index, :edit

      live "/apostledistricts", ApostleDistrictLive.Index, :index
      live "/apostledistricts/new", ApostleDistrictLive.Index, :new
      live "/apostledistricts/:id/view", ApostleDistrictLive.Index, :view
      live "/apostledistricts/:id", ApostleDistrictLive.Show, :show
      live "/apostledistricts/:id/edit", ApostleDistrictLive.Index, :edit

      live "/apostlesubdistricts", ApostleSubDistrictLive.Index, :index
      live "/apostlesubdistricts/new", ApostleSubDistrictLive.Index, :new
      live "/apostlesubdistricts/:id/view", ApostleSubDistrictLive.Index, :view
      live "/apostlesubdistricts/:id", ApostleSubDistrictLive.Show, :show
      live "/apostlesubdistricts/:id/edit", ApostleSubDistrictLive.Index, :edit

      live "/congregations", CongregationLive.Index, :index
      live "/congregations/new", CongregationLive.Index, :new
      live "/congregations/:id/view", CongregationLive.Index, :view
      live "/congregations/:id", CongregationLive.Show, :show
      live "/congregations/:id/edit", CongregationLive.Index, :edit

      live "/apostles", ApostleLive.Index, :index
      live "/apostles/new", ApostleLive.Index, :new
      live "/apostles/:id/view", ApostleLive.Index, :view
      live "/apostles/:id", ApostleLive.Show, :show
      live "/apostles/:id/edit", ApostleLive.Index, :edit

      live "/ministers", MinisterLive.Index, :index
      live "/minister_manage", MinisterLive.Index, :index
      live "/ministers/new", MinisterLive.Index, :new
      live "/ministers/:id/view", MinisterLive.Index, :view
      live "/ministers/:id", MinisterLive.Show, :show
      live "/ministers/:id/edit", MinisterLive.Index, :edit

      live "/roles", RoleLive.Index, :index
      live "/roles/new", RoleLive.Index, :new
      live "/roles/:id/view", RoleLive.Index, :view
      live "/roles/:id", RoleLive.Show, :show
      live "/roles/:id/edit", RoleLive.Index, :edit

      live "/region", CongrgationRegisterLive.Index, :region
      live "/region/new", CongrgationRegisterLive.Index, :region_new
      live "/region/:id/view", CongrgationRegisterLive.Index, :region_view
      live "/region/:id/edit", CongrgationRegisterLive.Index, :region_edit
      live "/region/:id/transfer", CongrgationRegisterLive.Index, :region_transfer

      live "/attendance_register", AttendanceRegisterLive.Index, :index
      live "/attendance_register/new", AttendanceRegisterLive.Index, :new
      live "/attendance_register/:id/view", AttendanceRegisterLive.Index, :view
      live "/attendance_register/:id/edit", AttendanceRegisterLive.Index, :edit

      live "/apostle_area_register", CongrgationRegisterLive.Index, :area_register
      live "/apostle_area_register/new", CongrgationRegisterLive.Index, :area_register_new
      live "/apostle_area_register/:id/view", CongrgationRegisterLive.Index, :area_register_view
      live "/apostle_area_register/:id/edit", CongrgationRegisterLive.Index, :area_register_edit

      live "/apostle_area_register/:id/transfer",
           CongrgationRegisterLive.Index,
           :area_register_transfer

      live "/apostle_district_register", CongrgationRegisterLive.Index, :district_register
      live "/apostle_district_register/new", CongrgationRegisterLive.Index, :district_register_new

      live "/apostle_district_register/:id/view",
           CongrgationRegisterLive.Index,
           :district_register_view

      live "/apostle_district_register/:id/edit",
           CongrgationRegisterLive.Index,
           :district_register_edit

      live "/apostle_district_register/:id/transfer",
           CongrgationRegisterLive.Index,
           :district_register_transfer

      live "/apostle_congregation_register", CongrgationRegisterLive.Index, :index
      live "/apostle_congregation_register/new", CongrgationRegisterLive.Index, :new
      live "/apostle_congregation_register/:id/view", CongrgationRegisterLive.Index, :view
      live "/apostle_congregation_register/:id/edit", CongrgationRegisterLive.Index, :edit
      live "/apostle_congregation_register/:id/transfer", CongrgationRegisterLive.Index, :transfer

      live "/congrgationregisters", CongrgationRegisterLive.Index, :index
      live "/congrgationregisters/new", CongrgationRegisterLive.Form, :new
      live "/congrgationregisters/:id", CongrgationRegisterLive.Show, :show
      live "/congrgationregisters/:id/edit", CongrgationRegisterLive.Form, :edit

      live "/choirlevels", ChoirLevelLive.Index, :index
      live "/choirlevels/new", ChoirLevelLive.Index, :new
      live "/choirlevels/:id/view", ChoirLevelLive.Index, :view
      live "/choirlevels/:id", ChoirLevelLive.Show, :show
      live "/choirlevels/:id/edit", ChoirLevelLive.Index, :edit

      live "/choir_levels", ChoirLevelLive.Index, :index
      live "/choir_levels/new", ChoirLevelLive.Index, :new
      live "/choir_levels/:id/view", ChoirLevelLive.Index, :view
      live "/choir_levels/:id/edit", ChoirLevelLive.Index, :edit

      live "/church_register", ChurchRegisterLive.Index, :index
      live "/church_register/new", ChurchRegisterLive.Index, :new
      live "/church_register/:id/view", ChurchRegisterLive.Index, :view
      live "/church_register/:id/edit", ChurchRegisterLive.Index, :edit
      live "/church_register/:id/transfer", ChurchRegisterLive.Index, :transfer

      live "/churchregisters", ChurchRegisterLive.Index, :index
      live "/churchregisters/new", ChurchRegisterLive.Index, :new
      live "/churchregisters/:id/view", ChurchRegisterLive.Index, :view
      live "/churchregisters/:id", ChurchRegisterLive.Show, :show
      live "/churchregisters/:id/edit", ChurchRegisterLive.Index, :edit
      live "/churchregisters/:id/transfer", ChurchRegisterLive.Index, :transfer

      live "/orchestra_members", OrchestraMemberLive.Index, :index
      live "/orchestra_members/new", OrchestraMemberLive.Index, :new
      live "/orchestra_members/:id/edit", OrchestraMemberLive.Index, :edit
      live "/orchestra_members/:id/view", OrchestraMemberLive.Index, :view
      live "/orchestra_instruments", OrchestraInstrumentLive.Index, :index
      live "/orchestra_instruments/new", OrchestraInstrumentLive.Index, :new
      live "/orchestra_instruments/:id/edit", OrchestraInstrumentLive.Index, :edit
      live "/orchestra_instruments/:id/view", OrchestraInstrumentLive.Index, :view

      live "/choirgroups", ChoirGroupLive.Index, :index
      live "/choirgroups/new", ChoirGroupLive.Index, :new
      live "/choirgroups/:id/view", ChoirGroupLive.Index, :view
      live "/choirgroups/:id", ChoirGroupLive.Show, :show
      live "/choirgroups/:id/edit", ChoirGroupLive.Index, :edit

      live "/choir_group_management", ChoirGroupLive.Index, :index
      live "/choir_group_management/new", ChoirGroupLive.Index, :new
      live "/choir_group_management/:id/view", ChoirGroupLive.Index, :view
      live "/choir_group_management/:id/edit", ChoirGroupLive.Index, :edit

      live "/choirleaders", ChoirLeaderLive.Index, :index
      live "/choirleaders/new", ChoirLeaderLive.Index, :new
      live "/choirleaders/:id/view", ChoirLeaderLive.Index, :view
      live "/choirleaders/:id", ChoirLeaderLive.Show, :show
      live "/choirleaders/:id/edit", ChoirLeaderLive.Index, :edit

      live "/choir_leader_management", ChoirLeaderLive.Index, :index
      live "/choir_leader_management/new", ChoirLeaderLive.Index, :new
      live "/choir_leader_management/:id/view", ChoirLeaderLive.Index, :view
      live "/choir_leader_management/:id/edit", ChoirLeaderLive.Index, :edit

      live "/ticketclasses", TicketClassLive.Index, :index
      live "/ticketclasses/new", TicketClassLive.Index, :new
      live "/ticketclasses/:id/view", TicketClassLive.Index, :view
      live "/ticketclasses/:id", TicketClassLive.Show, :show
      live "/ticketclasses/:id/edit", TicketClassLive.Index, :edit

      live "/ticket_class", TicketClassLive.Index, :index
      live "/ticket_class/new", TicketClassLive.Index, :new
      live "/ticket_class/:id/view", TicketClassLive.Index, :view
      live "/ticket_class/:id/edit", TicketClassLive.Index, :edit

      live "/ticketallocation", TicketAllocationLive.Index, :index
      live "/ticketallocation/new", TicketAllocationLive.Index, :new
      live "/ticketallocation/:id/view", TicketAllocationLive.Index, :view
      live "/ticketallocation/:id", TicketAllocationLive.Show, :show
      live "/ticketallocation/:id/edit", TicketAllocationLive.Index, :edit

      live "/ticket_allocation", TicketAllocationLive.Index, :index
      live "/ticket_allocation/new", TicketAllocationLive.Index, :new
      live "/ticket_allocation/print-setup", TicketAllocationLive.Index, :print_setup
      live "/ticket_allocation/:id/view", TicketAllocationLive.Index, :view
      live "/ticket_allocation/:id/edit", TicketAllocationLive.Index, :edit
      live "/ticket_allocation/:id/print-setup", TicketAllocationLive.Index, :print_setup

      live "/announcements", AnnouncementLive.Index, :index
      live "/announcements/new", AnnouncementLive.Index, :new
      live "/announcements/:id/view", AnnouncementLive.Index, :view
      live "/announcements/:id", AnnouncementLive.Show, :show
      live "/announcements/:id/edit", AnnouncementLive.Index, :edit

      live "/themes", ThemeLive.Index, :index
      live "/themes/new", ThemeLive.Index, :new
      live "/themes/:id/view", ThemeLive.Index, :view
      live "/themes/:id", ThemeLive.Show, :show
      live "/themes/:id/edit", ThemeLive.Index, :edit

      live "/program_events", ProgramEventLive.Index, :index
      live "/program_events/new", ProgramEventLive.Index, :new
      live "/program_events/:id/view", ProgramEventLive.Index, :view
      live "/program_events/:id/edit", ProgramEventLive.Index, :edit

      live "/rehearsal_plans", RehearsalPlanLive.Index, :index
      live "/rehearsal_plans/new", RehearsalPlanLive.Index, :new
      live "/rehearsal_plans/:id/view", RehearsalPlanLive.Index, :view
      live "/rehearsal_plans/:id/edit", RehearsalPlanLive.Index, :edit

      live "/history_settings", HistoryEntryLive.Index, :index
      live "/history_settings/new", HistoryEntryLive.Index, :new
      live "/history_settings/:id/view", HistoryEntryLive.Index, :view
      live "/history_settings/:id/edit", HistoryEntryLive.Index, :edit

      live "/logs", LogLive.Index, :index
      live "/logs/new", LogLive.Form, :new
      live "/logs/:id", LogLive.Show, :show
      live "/logs/:id/edit", LogLive.Form, :edit

      live "/pdf_music_management", PdfMusicLive.Index, :index
      live "/pdf_music_management/new", PdfMusicLive.Index, :new
      live "/pdf_music_management/:id/view", PdfMusicLive.Index, :view
      live "/pdf_music_management/:id/reject", PdfMusicLive.Index, :reject
      live "/pdf_music_management/:id/edit", PdfMusicLive.Index, :edit

      live "/pdfmusics", PdfMusicLive.Index, :index
      live "/pdfmusics/new", PdfMusicLive.Index, :new
      live "/pdfmusics/:id/view", PdfMusicLive.Index, :view
      live "/pdfmusics/:id/reject", PdfMusicLive.Index, :reject
      live "/pdfmusics/:id", PdfMusicLive.Index, :view
      live "/pdfmusics/:id/edit", PdfMusicLive.Index, :edit

      live "/audio_class_group", AudioClassGroupLive.Index, :index
      live "/audio_class_group/new", AudioClassGroupLive.Index, :new
      live "/audio_class_group/:id/view", AudioClassGroupLive.Index, :view
      live "/audio_class_group/:id/edit", AudioClassGroupLive.Index, :edit

      live "/audio_music_management", AudioMusicLive.Index, :index
      live "/audio_music_management/new", AudioMusicLive.Index, :new
      live "/audio_music_management/:id/view", AudioMusicLive.Index, :view
      live "/audio_music_management/:id/edit", AudioMusicLive.Index, :edit

      live "/choir_reports", ChoirReportLive.Index, :index
      live "/music_pdf_reports", MusicPdfReportLive.Index, :index
      live "/music_leaders_reports", MusicLeadersReportLive.Index, :index
      live "/downloaded_pdf_reports", DownloadedPdfReportLive.Index, :index

      live "/feedback", FeedBackLive.Index, :index
      live "/feedback/new", FeedBackLive.Form, :new
      live "/feedback/:id", FeedBackLive.Show, :show
      live "/feedback/:id/edit", FeedBackLive.Form, :edit

      live "/ticket/print-multiple", TicketBulkPrintLive.Index, :index
      live "/ticket/print/:id", TicketPrintLive.Index, :index
    end
  end

  # Other scopes may use custom stacks.
  # scope "/api", NacAppWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:nac_app, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: NacAppWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end

  defp put_no_store_headers(conn, _opts) do
    conn
    |> put_resp_header("cache-control", "no-store, no-cache, must-revalidate, private")
    |> put_resp_header("pragma", "no-cache")
    |> put_resp_header("expires", "0")
  end
end
