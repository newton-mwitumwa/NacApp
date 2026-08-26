defmodule NacAppWeb.UserAuth do
  import Plug.Conn
  import Phoenix.Controller
  import Phoenix.Component, only: [assign_new: 3]

  alias NacApp.LogsService
  alias NacApp.User
  alias NacAppWeb.RoleAccess
  alias Phoenix.LiveView

  @max_age 60 * 60 * 24 * 60
  @session_timeout_seconds 5 * 60
  @remember_me_cookie "_nac_app_user_remember_me"
  @remember_me_indicator_cookie "_nac_app_remembered"
  @remember_me_options [sign: true, max_age: @max_age, same_site: "Lax"]
  @remember_me_indicator_options [max_age: @max_age, same_site: "Lax", http_only: false]
  @audited_live_events ~w(
    active
    activate
    approve
    cancel-upload
    clear_filters
    clear_pdf_music_filters
    deactivate
    delete
    prepare_print
    reset_password
    save
    save_rejection
    toggle_landing_choir_register_button
    unblock
    upload_attendance
  )

  def log_in_user(conn, user, params \\ %{}) do
    user_return_to = get_session(conn, :user_return_to)

    conn
    |> renew_session()
    |> put_session(:user_id, user.id)
    |> put_session(:live_socket_id, "users_sessions:#{user.id}")
    |> put_session(:last_seen_at, now())
    |> put_session(:remember_me, remember_me?(params))
    |> maybe_write_remember_me_cookie(user, params)
    |> redirect(to: user_return_to || RoleAccess.landing_path(user))
  end

  defp maybe_write_remember_me_cookie(conn, user, %{"remember_me" => "true"}) do
    conn
    |> put_resp_cookie(@remember_me_cookie, Integer.to_string(user.id), @remember_me_options)
    |> put_resp_cookie(@remember_me_indicator_cookie, "true", @remember_me_indicator_options)
  end

  defp maybe_write_remember_me_cookie(conn, _user, _params) do
    conn
    |> delete_resp_cookie(@remember_me_cookie)
    |> delete_resp_cookie(@remember_me_indicator_cookie)
  end

  defp remember_me?(%{"remember_me" => "true"}), do: true
  defp remember_me?(_params), do: false

  defp renew_session(conn) do
    conn
    |> configure_session(renew: true)
    |> clear_session()
  end

  def log_out_user(conn) do
    if live_socket_id = get_session(conn, :live_socket_id) do
      NacAppWeb.Endpoint.broadcast(live_socket_id, "disconnect", %{})
    end

    conn
    |> renew_session()
    |> delete_resp_cookie(@remember_me_cookie)
    |> delete_resp_cookie(@remember_me_indicator_cookie)
    |> redirect(to: "/")
  end

  def fetch_current_user(conn, _opts) do
    {user_id, conn} = ensure_user_id(conn)
    user = user_id && User.get_users(user_id)

    cond do
      User.blocked?(user) ->
        conn
        |> expire_session()
        |> assign(:current_user, nil)

      user ->
        conn
        |> put_session(:last_seen_at, now())
        |> assign(:current_user, user)

      true ->
        assign(conn, :current_user, nil)
    end
  end

  def on_mount(:mount_current_user, _params, session, socket) do
    if session_expired?(session) do
      {:halt, LiveView.redirect(socket, to: "/users/log_out")}
    else
      mount_current_user(socket, session)
    end
  end

  def on_mount(:require_authorized_role, _params, _session, socket) do
    socket =
      socket
      |> LiveView.attach_hook(:require_authorized_role_path, :handle_params, fn _params,
                                                                                url,
                                                                                socket ->
        path = URI.parse(url).path
        permission = RoleAccess.permission_for_path(path)

        if RoleAccess.can?(socket.assigns[:current_user], permission) or
             self_service_user_path?(path, socket.assigns[:current_user]) do
          {:cont, Phoenix.Component.assign(socket, :current_path, path)}
        else
          record_live_action(socket, "unauthorized_page_access", path)
          {:halt, unauthorized_live_redirect(socket)}
        end
      end)
      |> LiveView.attach_hook(:require_authorized_role_event, :handle_event, fn event,
                                                                                params,
                                                                                socket ->
        permission =
          RoleAccess.permission_for_event(
            event,
            socket.assigns[:current_path],
            socket.assigns[:live_action]
          )

        if RoleAccess.can?(socket.assigns[:current_user], permission) or
             self_service_user_event?(
               event,
               socket.assigns[:current_path],
               socket.assigns[:current_user]
             ) do
          record_live_event(socket, event, params)
          {:cont, socket}
        else
          record_live_event(socket, "unauthorized_#{event}", params)
          {:halt, unauthorized_live_event(socket)}
        end
      end)

    {:cont, socket}
  end

  def current_user_id(%{assigns: %{current_user: %{id: id}}}), do: id
  def current_user_id(_socket), do: nil

  def put_current_user_audit_attrs(attrs, socket, :create) do
    attrs
    |> Map.delete("updated_by")
    |> Map.put("created_by", current_user_id(socket))
  end

  def put_current_user_audit_attrs(attrs, socket, :update) do
    attrs
    |> Map.delete("created_by")
    |> Map.put("updated_by", current_user_id(socket))
  end

  defp mount_current_user(socket, session) do
    socket =
      assign_new(socket, :current_user, fn ->
        user_id = session["user_id"] || session[:user_id]
        user_id && User.get_users(user_id)
      end)

    cond do
      User.blocked?(socket.assigns[:current_user]) ->
        {:halt, LiveView.redirect(socket, to: "/users/log_out")}

      socket.assigns[:current_user] &&
          not RoleAccess.system_access?(socket.assigns[:current_user]) ->
        {:halt, LiveView.redirect(socket, to: "/users/log_out?reason=no_system_access")}

      true ->
        {:cont, socket}
    end
  end

  defp self_service_user_event?("save", path, current_user),
    do: self_service_user_path?(path, current_user)

  defp self_service_user_event?(_event, _path, _current_user), do: false

  defp self_service_user_path?(path, %{id: current_user_id}) do
    case Regex.run(~r"^/user/(\d+)/edit/?$", to_string(path)) do
      [_, user_id] -> to_string(current_user_id) == user_id
      _ -> false
    end
  end

  defp self_service_user_path?(_path, _current_user), do: false

  defp ensure_user_id(conn) do
    cond do
      session_expired?(conn) ->
        {nil, expire_session(conn)}

      user_id = get_session(conn, :user_id) ->
        {user_id, conn}

      true ->
        conn = fetch_cookies(conn, signed: [@remember_me_cookie])

        case conn.cookies[@remember_me_cookie] do
          nil ->
            {nil, conn}

          user_id ->
            conn =
              conn
              |> put_session(:user_id, user_id)
              |> put_session(:last_seen_at, now())
              |> put_session(:remember_me, true)

            {user_id, conn}
        end
    end
  end

  defp session_expired?(conn_or_session) do
    if session_value(conn_or_session, :remember_me) in [true, "true"] do
      false
    else
      case session_value(conn_or_session, :last_seen_at) do
        nil -> false
        last_seen_at -> now() - normalize_timestamp(last_seen_at) > @session_timeout_seconds
      end
    end
  end

  defp session_value(%Plug.Conn{} = conn, key), do: get_session(conn, key)
  defp session_value(session, key), do: session[Atom.to_string(key)] || session[key]

  defp normalize_timestamp(timestamp) when is_integer(timestamp), do: timestamp

  defp normalize_timestamp(timestamp) when is_binary(timestamp) do
    case Integer.parse(timestamp) do
      {value, _rest} -> value
      :error -> 0
    end
  end

  defp normalize_timestamp(_timestamp), do: 0

  defp expire_session(conn) do
    conn
    |> renew_session()
    |> delete_resp_cookie(@remember_me_cookie)
    |> delete_resp_cookie(@remember_me_indicator_cookie)
  end

  defp now, do: System.system_time(:second)

  def redirect_if_user_is_authenticated(conn, _opts) do
    if conn.assigns[:current_user] do
      conn
      |> redirect(to: RoleAccess.landing_path(conn.assigns.current_user))
      |> halt()
    else
      conn
    end
  end

  def require_authenticated_user(conn, _opts) do
    if conn.assigns[:current_user] do
      conn
    else
      record_conn_action(conn, "unauthenticated_page_access")

      conn
      |> put_flash(:error, "You must log in to access this page.")
      |> maybe_store_return_to()
      |> redirect(to: "/#login")
      |> halt()
    end
  end

  def require_authorized_role(conn, _opts) do
    permission = RoleAccess.permission_for_path(conn.request_path)

    cond do
      not RoleAccess.system_access?(conn.assigns[:current_user]) ->
        record_conn_action(conn, "unauthorized_system_access")

        conn
        |> expire_session()
        |> put_flash(:error, "You are not authorized to access the system.")
        |> redirect(to: "/#login")
        |> halt()

      RoleAccess.can?(conn.assigns[:current_user], permission) or
          self_service_user_path?(conn.request_path, conn.assigns[:current_user]) ->
        conn

      true ->
        record_conn_action(conn, "unauthorized_page_access")

        conn
        |> put_flash(:error, "You are not authorized to access that page.")
        |> redirect(to: RoleAccess.landing_path(conn.assigns[:current_user]))
        |> halt()
    end
  end

  defp maybe_store_return_to(%{method: "GET"} = conn) do
    put_session(conn, :user_return_to, current_path(conn))
  end

  defp maybe_store_return_to(conn), do: conn

  defp unauthorized_live_redirect(socket) do
    socket
    |> LiveView.put_flash(:error, "You are not authorized to access that page.")
    |> LiveView.redirect(to: RoleAccess.landing_path(socket.assigns[:current_user]))
  end

  defp unauthorized_live_event(socket) do
    LiveView.put_flash(socket, :error, "You are not authorized to perform that action.")
  end

  defp record_live_event(socket, event, params) do
    event = to_string(event)

    if event in @audited_live_events or String.starts_with?(event, "unauthorized_") do
      path = socket.assigns[:current_path] || "unknown"
      id = value_from(params, ["id", :id])

      record_live_action(socket, event, path,
        description:
          [activity_description(event, path), id && "record ##{id}"]
          |> Enum.reject(&is_nil/1)
          |> Enum.join(" - ")
      )
    else
      :ok
    end
  end

  defp record_live_action(socket, activity, path, opts \\ []) do
    user = socket.assigns[:current_user]

    LogsService.record_activity(activity,
      description: Keyword.get(opts, :description) || activity_description(activity, path),
      user_id: user_id(user),
      ip_address: "live",
      os_type: "live"
    )
  end

  defp record_conn_action(conn, activity) do
    LogsService.record_activity(activity,
      description: activity_description(activity, conn.request_path),
      user_id: user_id(conn.assigns[:current_user]),
      ip_address: remote_ip(conn),
      os_type: user_agent(conn)
    )
  end

  defp activity_description("unauthenticated_page_access", path),
    do: "Unauthenticated access to #{path_label(path)}"

  defp activity_description("unauthorized_page_access", path),
    do: "Unauthorized access to #{path_label(path)}"

  defp activity_description("unauthorized_system_access", _path), do: "Unauthorized system access"

  defp activity_description(activity, path) do
    "Performed #{activity_label(activity)} on #{path_label(path)}"
  end

  defp activity_label(activity) do
    activity
    |> to_string()
    |> String.trim_leading("unauthorized_")
    |> String.replace(["_", "-"], " ")
    |> String.split()
    |> Enum.map_join(" ", &String.capitalize/1)
  end

  defp path_label(path) do
    path
    |> to_string()
    |> URI.parse()
    |> Map.get(:path)
    |> case do
      nil -> "Unknown Page"
      "" -> "Home Page"
      "/" -> "Home Page"
      path -> path
    end
    |> String.trim("/")
    |> String.split("/", trim: true)
    |> Enum.map(&path_segment_label/1)
    |> case do
      [] -> "Home Page"
      segments -> Enum.join(segments, " / ")
    end
  end

  defp path_segment_label(segment) do
    if Regex.match?(~r/^\d+$/, segment) do
      "Record ##{segment}"
    else
      segment
      |> String.replace(["_", "-"], " ")
      |> String.split()
      |> Enum.map_join(" ", &String.capitalize/1)
    end
  end

  defp user_id(%{id: id}), do: id
  defp user_id(_user), do: "anonymous"

  defp value_from(nil, _keys), do: nil

  defp value_from(source, keys) when is_map(source) do
    Enum.find_value(keys, &Map.get(source, &1))
  end

  defp value_from(_source, _keys), do: nil

  defp remote_ip(conn) do
    conn.remote_ip
    |> Tuple.to_list()
    |> Enum.join(".")
  rescue
    _ -> "unknown"
  end

  defp user_agent(conn) do
    conn
    |> get_req_header("user-agent")
    |> List.first()
    |> case do
      nil -> "unknown"
      "" -> "unknown"
      user_agent -> String.slice(user_agent, 0, 255)
    end
  end
end
