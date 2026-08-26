defmodule NacAppWeb.ApostleDistrictLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.Apostlearea
  alias NacApp.ApostledistrictService
  alias NacApp.User

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Apostle district {@apostle_district.id}
        <:subtitle>This is a apostle_district record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/apostledistricts"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button
            variant="primary"
            navigate={~p"/apostledistricts/#{@apostle_district}/edit?return_to=show"}
          >
            <.icon name="hero-pencil-square" /> Edit apostle_district
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Apostlearea">
          {apostlearea_name(@apostlearea_names, @apostle_district.apostlearea_id)}
        </:item>
        <:item title="Apostledistrict name">{@apostle_district.apostledistrict_name}</:item>
        <:item title="Created by">
          {audit_name(@audit_user_names, @apostle_district.created_by)}
        </:item>
        <:item title="Updated by">
          {audit_name(@audit_user_names, @apostle_district.updated_by)}
        </:item>
        <:item title="Status">{@apostle_district.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    apostle_district = ApostledistrictService.get_apostle_district!(id)

    {:ok,
     socket
     |> assign(:page_title, "Show Apostle district")
     |> assign(:apostle_district, apostle_district)
     |> assign(:apostlearea_names, apostlearea_names(apostle_district))
     |> assign(:audit_user_names, audit_user_names(apostle_district))}
  end

  defp apostlearea_names(record) do
    Apostlearea.apostlearea_name_map([record.apostlearea_id])
  end

  defp apostlearea_name(_names, nil), do: "-"
  defp apostlearea_name(names, id), do: Map.get(names, id, "Area #{id}")

  defp audit_user_names(record) do
    User.user_name_map([record.created_by, record.updated_by])
  end

  defp audit_name(_names, nil), do: "-"
  defp audit_name(names, id), do: Map.get(names, id, "User #{id}")
end
