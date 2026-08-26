defmodule NacAppWeb.RoleLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.RoleService

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Role {@role.id}
        <:subtitle>This is a role record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/roles"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/roles/#{@role}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit role
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Is stuff">{@role.is_stuff}</:item>
        <:item title="Role name">{@role.role_name}</:item>
        <:item title="Rights">{@role.rights}</:item>
        <:item title="Role">{@role.role}</:item>
        <:item title="Created by">{@role.created_by}</:item>
        <:item title="Updated by">{@role.updated_by}</:item>
        <:item title="Status">{@role.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Show Role")
     |> assign(:role, RoleService.get_role!(id))}
  end
end
