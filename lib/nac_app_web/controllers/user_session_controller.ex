defmodule NacAppWeb.UserSessionController do
  use NacAppWeb, :controller

  alias NacApp.LogsService
  alias NacApp.User
  alias NacAppWeb.RoleAccess
  alias NacAppWeb.UserAuth

  def create(conn, %{"user" => %{"email" => email, "password" => password} = user_params}) do
    email = String.trim(email)
    password = String.trim(password)
    user = User.get_user_by_email(email)

    cond do
      User.blocked?(user) ->
        record_login_attempt(conn, "blocked_login_attempt", user, email)

        conn
        |> put_flash(:error, "Your account is blocked. Contact an administrator.")
        |> redirect(to: "/#login")

      User.valid_password?(user, password) and not RoleAccess.system_access?(user) ->
        {:ok, _user} = User.reset_login_attempts(user)
        record_login_attempt(conn, "unauthorized_login_attempt", user, email)

        conn
        |> put_flash(:error, "You are not authorized to access the system.")
        |> redirect(to: "/#login")

      User.valid_password?(user, password) ->
        {:ok, user} = User.reset_login_attempts(user)
        record_session_log(conn, "login", user)
        UserAuth.log_in_user(conn, user, user_params)

      user ->
        {:ok, user} = User.record_failed_login(user)
        activity = if User.blocked?(user), do: "account_blocked", else: "failed_login_attempt"
        record_login_attempt(conn, activity, user, email)

        conn
        |> put_flash(:error, failed_login_message(user))
        |> redirect(to: "/#login")

      true ->
        record_login_attempt(conn, "failed_login_attempt", nil, email)

        conn
        |> put_flash(:error, "Invalid email or password")
        |> redirect(to: "/#login")
    end
  end

  def create(conn, _params) do
    record_login_attempt(conn, "invalid_login_request", nil, "unknown")

    conn
    |> put_flash(:error, "Enter your email and password")
    |> redirect(to: "/#login")
  end

  def delete(conn, %{"reason" => "browser_back"}) do
    conn
    |> UserAuth.log_out_user()
  end

  def delete(conn, %{"reason" => "no_system_access"}) do
    record_session_log(conn, "logout", conn.assigns[:current_user])

    conn
    |> put_flash(:error, "You are not authorized to access the system.")
    |> UserAuth.log_out_user()
  end

  def delete(conn, _params) do
    record_session_log(conn, "logout", conn.assigns[:current_user])

    conn
    |> put_flash(:info, "Logged out successfully.")
    |> UserAuth.log_out_user()
  end

  def keep_alive(conn, _params) do
    send_resp(conn, :no_content, "")
  end

  defp failed_login_message(user) do
    if User.blocked?(user) do
      "Your account has been blocked after 3 failed login attempts."
    else
      "Invalid email or password"
    end
  end

  defp record_session_log(_conn, _activity, nil), do: :ok

  defp record_session_log(conn, activity, user) do
    LogsService.record_activity(activity,
      description: session_description(activity, user),
      user_id: user.id,
      ip_address: remote_ip(conn),
      os_type: user_agent(conn)
    )
  end

  defp record_login_attempt(conn, activity, user, email) do
    LogsService.record_activity(activity,
      description: login_attempt_description(activity, email),
      user_id: if(user, do: user.id, else: email),
      ip_address: remote_ip(conn),
      os_type: user_agent(conn)
    )
  end

  defp login_attempt_description(activity, email) do
    "#{activity |> String.replace("_", " ") |> String.capitalize()} for #{email}"
  end

  defp session_description(activity, user) do
    "#{String.capitalize(activity)} #{user_display_name(user)}"
  end

  defp user_display_name(user) do
    name =
      [Map.get(user, :first_name), Map.get(user, :second_name)]
      |> Enum.reject(&is_nil/1)
      |> Enum.map(&String.trim(to_string(&1)))
      |> Enum.reject(&(&1 == ""))
      |> Enum.join(" ")

    cond do
      name != "" -> "#{name} (#{user.email})"
      user.email -> user.email
      true -> "User ##{user.id}"
    end
  end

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
