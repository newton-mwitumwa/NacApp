defmodule NacAppWeb.CongregationLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.ApostleSubdistrictService
  alias NacApp.CongregationService
  alias NacApp.User

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Congregation {@congregation.id}
        <:subtitle>This is a congregation record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/congregations"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button
            variant="primary"
            navigate={~p"/congregations/#{@congregation}/edit?return_to=show"}
          >
            <.icon name="hero-pencil-square" /> Edit congregation
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Subdistrict">
          {subdistrict_name(@subdistrict_names, @congregation.subdistrict_id)}
        </:item>
        <:item title="Congregation name">{@congregation.congrgation_name}</:item>
        <:item title="Created by">{audit_name(@audit_user_names, @congregation.created_by)}</:item>
        <:item title="Updated by">{audit_name(@audit_user_names, @congregation.updated_by)}</:item>
        <:item title="Status">{@congregation.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    congregation = CongregationService.get_congregation!(id)

    {:ok,
     socket
     |> assign(:page_title, "Show Congregation")
     |> assign(:congregation, congregation)
     |> assign(:subdistrict_names, subdistrict_names(congregation))
     |> assign(:audit_user_names, audit_user_names(congregation))}
  end

  defp subdistrict_names(record) do
    ApostleSubdistrictService.apostlesubdistrict_name_map([record.subdistrict_id])
  end

  defp subdistrict_name(_names, nil), do: "-"
  defp subdistrict_name(names, id), do: Map.get(names, id, "Sub District #{id}")

  defp audit_user_names(record) do
    User.user_name_map([record.created_by, record.updated_by])
  end

  defp audit_name(_names, nil), do: "-"
  defp audit_name(names, id), do: Map.get(names, id, "User #{id}")
end
