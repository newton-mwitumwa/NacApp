defmodule NacAppWeb.ApostleareasLive.Show do
  use NacAppWeb, :live_view

  alias NacApp.Apostlearea
  alias NacApp.User

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        Apostleareas {@apostleareas.id}
        <:subtitle>This is a apostleareas record from your database.</:subtitle>
        <:actions>
          <.button navigate={~p"/apostlearea"}>
            <.icon name="hero-arrow-left" />
          </.button>
          <.button variant="primary" navigate={~p"/apostlearea/#{@apostleareas}/edit?return_to=show"}>
            <.icon name="hero-pencil-square" /> Edit apostleareas
          </.button>
        </:actions>
      </.header>

      <.list>
        <:item title="Apostlearea name">{@apostleareas.apostlearea_name}</:item>
        <:item title="Apostlearea code">{@apostleareas.apostlearea_code}</:item>
        <:item title="Apostle name">{@apostleareas.apostle_name}</:item>
        <:item title="Created by">{audit_name(@audit_user_names, @apostleareas.created_by)}</:item>
        <:item title="Updated by">{audit_name(@audit_user_names, @apostleareas.updated_by)}</:item>
        <:item title="Status">{@apostleareas.status}</:item>
      </.list>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"id" => id}, _session, socket) do
    apostleareas = Apostlearea.get_apostleareas!(id)

    {:ok,
     socket
     |> assign(:page_title, "Show Apostleareas")
     |> assign(:apostleareas, apostleareas)
     |> assign(:audit_user_names, audit_user_names(apostleareas))}
  end

  defp audit_user_names(record) do
    User.user_name_map([record.created_by, record.updated_by])
  end

  defp audit_name(_names, nil), do: "-"
  defp audit_name(names, id), do: Map.get(names, id, "User #{id}")
end
