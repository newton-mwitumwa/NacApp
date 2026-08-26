defmodule NacAppWeb.ThemeLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.ThemeService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Theme {@theme.id}
        <:subtitle>This is a theme record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/themes"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/themes/#{@theme}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit theme
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Bible verse">{@theme.bible_verse}</:item>
        <:item title="Bible word">{@theme.bible_word}</:item>
        <:item title="Theme">{@theme.theme}</:item>
        <:item title="Created by">{@theme.created_by}</:item>
        <:item title="Updated by">{@theme.updated_by}</:item>
        <:item title="Status">{@theme.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Theme")
     |> assign(:theme, ThemeService.get_theme!(id))}
  end
end
