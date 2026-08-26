defmodule NacAppWeb.MinisterLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.MinisterService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Minister {@minister.id}
        <:subtitle>This is a minister record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/ministers"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/ministers/#{@minister}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit minister
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Ministry name">{@minister.ministry_name}</:item>
        <:item title="Created by">{@minister.created_by}</:item>
        <:item title="Updated by">{@minister.updated_by}</:item>
        <:item title="Status">{@minister.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Minister")
     |> assign(:minister, MinisterService.get_minister!(id))}
  end
end
