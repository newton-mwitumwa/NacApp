defmodule NacAppWeb.UsersLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.User
  alias NacApp.User.Users
  alias NacAppWeb.UserAuth

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage users records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="users-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:first_name]} type="text" label="First name" />
        <.input field={@form[:second_name]} type="text" label="Second name" />
        <.input field={@form[:role_name]} type="text" label="Role name" />
        <.input field={@form[:login_attempts]} type="number" label="Login attempts" />
        <.input field={@form[:password]} type="text" label="Password" />
        <.input field={@form[:role_id]} type="number" label="Role" />
        <.input field={@form[:phone_number]} type="number" label="Phone number" />
        <.input field={@form[:email]} type="text" label="Email" />
        <.input field={@form[:created_by]} type="number" label="Created by" />
        <.input field={@form[:updated_by]} type="number" label="Updated by" />
        <.input field={@form[:ministerial_position]} type="number" label="Ministerial position" />
        <.input field={@form[:church_district]} type="number" label="Church district" />
        <.input field={@form[:church_area]} type="number" label="Church area" />
        <.input field={@form[:church_sub_district]} type="number" label="Church sub district" />
        <.input field={@form[:congregation]} type="number" label="Congregation" />
        <.input field={@form[:status]} type="text" label="Status" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Users</.button>
          <.button navigate={return_path(@return_to, @users)}>Cancel</.button>
        </footer>
      </.form>
    </Layouts.app>
    """
  end

  @impl true
  def mount(params, _session, socket) do
    {:ok,
     socket
     |> assign(:return_to, return_to(params["return_to"]))
     |> apply_action(socket.assigns.live_action, params)}
  end

  defp return_to("show"), do: "show"
  defp return_to(_), do: "index"

  defp apply_action(socket, :edit, %{"id" => id}) do
    users = User.get_users!(id)

    socket
    |> assign(:page_title, "Edit Users")
    |> assign(:users, users)
    |> assign(:form, to_form(User.change_users(users)))
  end

  defp apply_action(socket, :new, _params) do
    users = %Users{}

    socket
    |> assign(:page_title, "New Users")
    |> assign(:users, users)
    |> assign(:form, to_form(User.change_users(users)))
  end

  @impl true
  def handle_event("validate", %{"users" => users_params}, socket) do
    changeset = User.change_users(socket.assigns.users, users_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"users" => users_params}, socket) do
    save_users(socket, socket.assigns.live_action, users_params)
  end

  defp save_users(socket, :edit, users_params) do
    users_params = UserAuth.put_current_user_audit_attrs(users_params, socket, :update)

    case User.update_users(socket.assigns.users, users_params) do
      {:ok, users} ->
        {:noreply,
         socket
         |> put_flash(:info, "Users updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, users))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_users(socket, :new, users_params) do
    users_params = UserAuth.put_current_user_audit_attrs(users_params, socket, :create)

    case User.create_users(users_params) do
      {:ok, users} ->
        {:noreply,
         socket
         |> put_flash(:info, "Users created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, users))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _users), do: ~p"/user"
  defp return_path("show", users), do: ~p"/user/#{users}"
end
