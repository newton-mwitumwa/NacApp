defmodule NacAppWeb.ChoirLevelLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.ChoirLevelRegisterService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Choir level {@choir_level.id}
        <:subtitle>This is a choir_level record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/choirlevels"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/choirlevels/#{@choir_level}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit choir_level
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Level name">{@choir_level.level_name}</:item>
        <:item title="Created by">{@choir_level.created_by}</:item>
        <:item title="Updated by">{@choir_level.updated_by}</:item>
        <:item title="Status">{@choir_level.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Choir level")
     |> assign(:choir_level, ChoirLevelRegisterService.get_choir_level!(id))}
  end
end
