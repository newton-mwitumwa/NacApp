defmodule NacAppWeb.ChoirLeaderLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.ChoirLeaderService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Choir leader {@choir_leader.id}
        <:subtitle>This is a choir_leader record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/choirleaders"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/choirleaders/#{@choir_leader}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit choir_leader
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Choir group">{@choir_leader.choir_group_id}</:item>
        <:item title="Apostle area">{@choir_leader.apostle_area_id}</:item>
        <:item title="Apostle district">{@choir_leader.apostle_district_id}</:item>
        <:item title="Congrgation">{@choir_leader.congrgation_id}</:item>
        <:item title="First name">{@choir_leader.first_name}</:item>
        <:item title="Last name">{@choir_leader.last_name}</:item>
        <:item title="Position">{@choir_leader.position}</:item>
        <:item title="Created by">{@choir_leader.created_by}</:item>
        <:item title="Updated by">{@choir_leader.updated_by}</:item>
        <:item title="Status">{@choir_leader.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Choir leader")
     |> assign(:choir_leader, ChoirLeaderService.get_choir_leader!(id))}
  end
end
