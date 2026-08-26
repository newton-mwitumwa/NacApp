defmodule NacAppWeb.UsersLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.User

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Users {@users.id}
        <:subtitle>This is a users record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/user"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/user/#{@users}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit users
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="First name">{@users.first_name}</:item>
        <:item title="Second name">{@users.second_name}</:item>
        <:item title="Role name">{@users.role_name}</:item>
        <:item title="Login attempts">{@users.login_attempts}</:item>
        <:item title="Password">{@users.password}</:item>
        <:item title="Role">{@users.role_id}</:item>
        <:item title="Phone number">{@users.phone_number}</:item>
        <:item title="Email">{@users.email}</:item>
        <:item title="Created by">{audit_name(@audit_user_names, @users.created_by)}</:item>
        <:item title="Updated by">{audit_name(@audit_user_names, @users.updated_by)}</:item>
        <:item title="Ministerial position">{@users.ministerial_position}</:item>
        <:item title="Church district">{@users.church_district}</:item>
        <:item title="Church area">{@users.church_area}</:item>
        <:item title="Church sub district">{@users.church_sub_district}</:item>
        <:item title="Congregation">{@users.congregation}</:item>
        <:item title="Status">{@users.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    users = User.get_users!(id)

    {:ok,
     socket
     |> assign(:page_title, "Show Users")
     |> assign(:users, users)
     |> assign(:audit_user_names, audit_user_names(users))}
  end

  defp audit_user_names(record) do
    User.user_name_map([record.created_by, record.updated_by])
  end

  defp audit_name(_names, nil), do: "-"
  defp audit_name(names, id), do: Map.get(names, id, "User #{id}")
end
