defmodule NacAppWeb.ApostleSubDistrictLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.ApostleSubdistrictService
  alias NacApp.ApostledistrictService
  alias NacApp.User

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Apostle sub district {@apostle_sub_district.id}
        <:subtitle>This is a apostle_sub_district record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/apostlesubdistricts"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button
            variant="primary"
            navigate={~p"/apostlesubdistricts/#{@apostle_sub_district}/edit?return_to=show"}
          >
            <.icon name="hero-pencil-square" /> Edit apostle_sub_district
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="District">
          {district_name(@district_names, @apostle_sub_district.district_id)}
        </:item>
        <:item title="Subdistrict name">{@apostle_sub_district.subdistrict_name}</:item>
        <:item title="Created by">
          {audit_name(@audit_user_names, @apostle_sub_district.created_by)}
        </:item>
        <:item title="Updated by">
          {audit_name(@audit_user_names, @apostle_sub_district.updated_by)}
        </:item>
        <:item title="Status">{@apostle_sub_district.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    apostle_sub_district = ApostleSubdistrictService.get_apostle_sub_district!(id)

    {:ok,
     socket
     |> assign(:page_title, "Show Apostle sub district")
     |> assign(:apostle_sub_district, apostle_sub_district)
     |> assign(:district_names, district_names(apostle_sub_district))
     |> assign(:audit_user_names, audit_user_names(apostle_sub_district))}
  end

  defp district_names(record) do
    ApostledistrictService.apostledistrict_name_map([record.district_id])
  end

  defp district_name(_names, nil), do: "-"
  defp district_name(names, id), do: Map.get(names, id, "District #{id}")

  defp audit_user_names(record) do
    User.user_name_map([record.created_by, record.updated_by])
  end

  defp audit_name(_names, nil), do: "-"
  defp audit_name(names, id), do: Map.get(names, id, "User #{id}")
end
