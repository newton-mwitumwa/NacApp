defmodule NacAppWeb.LogLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.LogsService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Log {@log.id}
        <:subtitle>This is a log record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/logs"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/logs/#{@log}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit log
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Activity">{@log.activity}</:item>
        <:item title="Description">{@log.description}</:item>
        <:item title="Ip address">{@log.ip_address}</:item>
        <:item title="User">{@log.user_id}</:item>
        <:item title="Os type">{@log.os_type}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Log")
     |> assign(:log, LogsService.get_log!(id))}
  end
end
