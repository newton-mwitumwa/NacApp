defmodule NacAppWeb.CongrgationRegisterLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.CongrgationRegisterService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Congrgation register {@congrgation_register.id}
        <:subtitle>This is a congrgation_register record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/congrgationregisters"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button
            variant="primary"
            navigate={~p"/congrgationregisters/#{@congrgation_register}/edit?return_to=show"}
          >
            <.icon name="hero-pencil-square" /> Edit congrgation_register
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Congregation">{@congrgation_register.congregation_id}</:item>
        <:item title="First name">{@congrgation_register.first_name}</:item>
        <:item title="Last name">{@congrgation_register.last_name}</:item>
        <:item title="Mobile number">{@congrgation_register.mobile_number}</:item>
        <:item title="Choir category">{@congrgation_register.choir_category}</:item>
        <:item title="Choir group">{@congrgation_register.choir_group}</:item>
        <:item title="Choir level ID">{@congrgation_register.choir_level_id}</:item>
        <:item title="Member number">{@congrgation_register.member_number}</:item>
        <:item title="Created by">{@congrgation_register.created_by}</:item>
        <:item title="Updated by">{@congrgation_register.updated_by}</:item>
        <:item title="Status">{@congrgation_register.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Congrgation register")
     |> assign(:congrgation_register, CongrgationRegisterService.get_congrgation_register!(id))}
  end
end
