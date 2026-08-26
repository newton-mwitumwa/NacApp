defmodule NacAppWeb.ChurchRegisterLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.ChurchRegisterService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Church register {@church_register.id}
        <:subtitle>This is a church_register record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/churchregisters"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button
            variant="primary"
            navigate={~p"/churchregisters/#{@church_register}/edit?return_to=show"}
          >
            <.icon name="hero-pencil-square" /> Edit church_register
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Apostle area">{@church_register.apostle_area_id}</:item>
        <:item title="Apostle district">{@church_register.apostle_district_id}</:item>
        <:item title="Congregation">{@church_register.congregation_id}</:item>
        <:item title="First name">{@church_register.first_name}</:item>
        <:item title="Last name">{@church_register.last_name}</:item>
        <:item title="Date of baptism">{@church_register.date_of_baptism}</:item>
        <:item title="Baptised by">{@church_register.baptised_by}</:item>
        <:item title="Holy sealing date">{@church_register.holy_sealing_date}</:item>
        <:item title="Sealed by">{@church_register.sealed_by}</:item>
        <:item title="Date of birth">{@church_register.date_of_birth}</:item>
        <:item title="Member number">{@church_register.member_number}</:item>
        <:item title="Created by">{@church_register.created_by}</:item>
        <:item title="Updated by">{@church_register.updated_by}</:item>
        <:item title="Status">{@church_register.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Church register")
     |> assign(:church_register, ChurchRegisterService.get_church_register!(id))}
  end
end
