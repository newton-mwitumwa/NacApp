defmodule NacAppWeb.AnnouncementLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.AnnouncementsService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Announcement {@announcement.id}
        <:subtitle>This is a announcement record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/announcements"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button
            variant="primary"
            navigate={~p"/announcements/#{@announcement}/edit?return_to=show"}
          >
            <.icon name="hero-pencil-square" /> Edit announcement
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Announcement">{@announcement.announcement}</:item>
        <:item title="Announcement type">{@announcement.announcement_type}</:item>
        <:item title="Duration">{@announcement.duration}</:item>
        <:item title="Date and time">{@announcement.date_and_time}</:item>
        <:item title="Venue">{@announcement.venue}</:item>
        <:item title="Description">{@announcement.description}</:item>
        <:item title="Created by">{@announcement.created_by}</:item>
        <:item title="Updated by">{@announcement.updated_by}</:item>
        <:item title="Status">{@announcement.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Announcement")
     |> assign(:announcement, AnnouncementsService.get_announcement!(id))}
  end
end
