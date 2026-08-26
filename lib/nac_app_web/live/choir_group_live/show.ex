defmodule NacAppWeb.ChoirGroupLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.ChoirGroupService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Choir group {@choir_group.id}
        <:subtitle>This is a choir_group record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/choirgroups"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/choirgroups/#{@choir_group}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit choir_group
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Group name">{@choir_group.group_name}</:item>
        <:item title="Created by">{@choir_group.created_by}</:item>
        <:item title="Updated by">{@choir_group.updated_by}</:item>
        <:item title="Status">{@choir_group.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Choir group")
     |> assign(:choir_group, ChoirGroupService.get_choir_group!(id))}
  end
end
