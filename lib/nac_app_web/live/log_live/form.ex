defmodule NacAppWeb.LogLive.Form do
  use NacAppWeb, :live_view

  alias NacApp.LogsService
  alias NacApp.LogsService.Log

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash} current_user={assigns[:current_user]}>
      <.header>
        {@page_title}
        <:subtitle>Use this form to manage log records in your database.</:subtitle>
      </.header>

      <.form for={@form} id="log-form" phx-change="validate" phx-submit="save">
        <.input field={@form[:activity]} type="text" label="Activity" />
        <.input field={@form[:description]} type="text" label="Description" />
        <.input field={@form[:ip_address]} type="text" label="Ip address" />
        <.input field={@form[:user_id]} type="text" label="User" />
        <.input field={@form[:os_type]} type="text" label="Os type" />
        <footer>
          <.button phx-disable-with="Saving..." variant="primary">Save Log</.button>
          <.button navigate={return_path(@return_to, @log)}>Cancel</.button>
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
    log = LogsService.get_log!(id)

    socket
    |> assign(:page_title, "Edit Log")
    |> assign(:log, log)
    |> assign(:form, to_form(LogsService.change_log(log)))
  end

  defp apply_action(socket, :new, _params) do
    log = %Log{}

    socket
    |> assign(:page_title, "New Log")
    |> assign(:log, log)
    |> assign(:form, to_form(LogsService.change_log(log)))
  end

  @impl true
  def handle_event("validate", %{"log" => log_params}, socket) do
    changeset = LogsService.change_log(socket.assigns.log, log_params)
    {:noreply, assign(socket, form: to_form(changeset, action: :validate))}
  end

  def handle_event("save", %{"log" => log_params}, socket) do
    save_log(socket, socket.assigns.live_action, log_params)
  end

  defp save_log(socket, :edit, log_params) do
    case LogsService.update_log(socket.assigns.log, log_params) do
      {:ok, log} ->
        {:noreply,
         socket
         |> put_flash(:info, "Log updated successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, log))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp save_log(socket, :new, log_params) do
    case LogsService.create_log(log_params) do
      {:ok, log} ->
        {:noreply,
         socket
         |> put_flash(:info, "Log created successfully")
         |> push_navigate(to: return_path(socket.assigns.return_to, log))}

      {:error, %Ecto.Changeset{} = changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  defp return_path("index", _log), do: ~p"/logs"
  defp return_path("show", log), do: ~p"/logs/#{log}"
end
