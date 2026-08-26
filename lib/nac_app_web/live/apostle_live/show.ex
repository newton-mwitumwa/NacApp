defmodule NacAppWeb.ApostleLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.ApostleService
  alias NacApp.MinisterService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Apostle {@apostle.id}
        <:subtitle>This is a apostle record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/apostles"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/apostles/#{@apostle}/edit"}>
            <.icon name="hero-pencil-square" /> Edit apostle
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Apostle area">{@apostle.apostle_area_id}</:item>
        <:item title="Apostle first name">{@apostle.apostle_first_name}</:item>
        <:item title="Apostle last name">{@apostle.apostle_last_name}</:item>
        <:item title="Apostle man number">{@apostle.apostle_man_number}</:item>
        <:item title="Ministerial position">{@ministerial_position}</:item>
        <:item title="Mobile number">{@apostle.mobile_number}</:item>
        <:item title="Created by">{@apostle.created_by}</:item>
        <:item title="Updated by">{@apostle.updated_by}</:item>
        <:item title="Status">{@apostle.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    apostle = ApostleService.get_apostle!(id)

    {:ok,
     socket
     |> assign(:page_title, "Show Apostle")
     |> assign(:apostle, apostle)
     |> assign(:ministerial_position, ministerial_position(apostle.ministery_id))}
  end

  defp ministerial_position(nil), do: "-"

  defp ministerial_position(id) do
    id
    |> List.wrap()
    |> MinisterService.minister_name_map()
    |> Map.get(id, "Position #{id}")
  end
end
