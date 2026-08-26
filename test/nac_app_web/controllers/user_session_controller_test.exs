defmodule NacAppWeb.UserSessionControllerTest do
  use NacAppWeb.ConnCase

  import NacApp.RoleServiceFixtures
  import NacApp.UserFixtures

  alias NacApp.User

  test "logs the user in and redirects to the dashboard", %{conn: conn} do
    role = role_fixture(status: "A", rights: %{"dashboard" => "true"})

    user =
      users_fixture(
        email: "admin@example.com",
        password: "Admin@123",
        login_attempts: 2,
        role_id: role.id
      )

    conn =
      post(conn, ~p"/users/log_in", %{
        "user" => %{"email" => user.email, "password" => "Admin@123"}
      })

    assert redirected_to(conn) == ~p"/dashboard"
    assert get_session(conn, :user_id) == user.id
    assert is_integer(get_session(conn, :last_seen_at))

    user = User.get_users(user.id)
    assert user.login_attempts == 0
  end

  test "remember me creates a persistent session that does not expire from inactivity", %{
    conn: conn
  } do
    role = role_fixture(status: "A", rights: %{"dashboard" => "true"})
    user = users_fixture(email: "remembered@example.com", password: "Admin@123", role_id: role.id)

    conn =
      post(conn, ~p"/users/log_in", %{
        "user" => %{
          "email" => user.email,
          "password" => "Admin@123",
          "remember_me" => "true"
        }
      })

    assert get_session(conn, :remember_me) == true
    assert conn.resp_cookies["_nac_app_user_remember_me"].max_age == 60 * 60 * 24 * 60
    assert conn.resp_cookies["_nac_app_remembered"].max_age == 60 * 60 * 24 * 60

    conn =
      conn
      |> recycle()
      |> init_test_session(
        user_id: user.id,
        remember_me: true,
        last_seen_at: System.system_time(:second) - 121
      )
      |> post(~p"/users/session/keep_alive")

    assert response(conn, 204) == ""
    assert get_session(conn, :user_id) == user.id
  end

  test "user with no enabled permissions is returned to login", %{conn: conn} do
    role = role_fixture(is_stuff: "true", status: "A", rights: %{})

    user =
      users_fixture(
        email: "no-access@example.com",
        password: "Admin@123",
        role_id: role.id,
        status: "A"
      )

    conn =
      post(conn, ~p"/users/log_in", %{
        "user" => %{"email" => user.email, "password" => "Admin@123"}
      })

    assert redirected_to(conn) == "/#login"
    refute get_session(conn, :user_id)

    assert Phoenix.Flash.get(conn.assigns.flash, :error) ==
             "You are not authorized to access the system."
  end

  test "read-only user logs in to the first page they can view", %{conn: conn} do
    role =
      role_fixture(
        role_name: "Read Only",
        status: "A",
        rights: %{
          "view_attendance_register" => "true",
          "view_announcement" => "true"
        }
      )

    user =
      users_fixture(
        email: "read-only@example.com",
        password: "Admin@123",
        role_id: role.id,
        status: "A"
      )

    conn =
      post(conn, ~p"/users/log_in", %{
        "user" => %{"email" => user.email, "password" => "Admin@123"}
      })

    assert redirected_to(conn) == "/attendance_register"
    assert get_session(conn, :user_id) == user.id
  end

  test "signed-in user loses the session when every permission is disabled", %{conn: conn} do
    role = role_fixture(is_stuff: "true", status: "A", rights: %{})
    user = users_fixture(role_id: role.id, status: "A")

    conn =
      conn
      |> init_test_session(user_id: user.id, last_seen_at: System.system_time(:second))
      |> get(~p"/dashboard")

    assert redirected_to(conn) == "/#login"
    refute get_session(conn, :user_id)

    assert Phoenix.Flash.get(conn.assigns.flash, :error) ==
             "You are not authorized to access the system."
  end

  test "redirects back to login with invalid credentials", %{conn: conn} do
    user = users_fixture(email: "missing@example.com", password: "Admin@123", login_attempts: 0)

    conn =
      post(conn, ~p"/users/log_in", %{
        "user" => %{"email" => "missing@example.com", "password" => "wrong"}
      })

    assert redirected_to(conn) == "/#login"
    assert Phoenix.Flash.get(conn.assigns.flash, :error) == "Invalid email or password"

    user = User.get_users(user.id)
    assert user.login_attempts == 1
    refute user.status == "B"

    conn = get(recycle(conn), redirected_to(conn))
    document = conn |> html_response(200) |> LazyHTML.from_document()

    assert document
           |> LazyHTML.query("#flash-error.toast.z-\\[100\\][role='alert']")
           |> Enum.any?()
  end

  test "blocks the user after 3 failed login attempts", %{conn: conn} do
    user = users_fixture(email: "blocked@example.com", password: "Admin@123", login_attempts: 0)

    for _attempt <- 1..2 do
      conn =
        post(conn, ~p"/users/log_in", %{
          "user" => %{"email" => user.email, "password" => "wrong"}
        })

      assert redirected_to(conn) == "/#login"
      assert Phoenix.Flash.get(conn.assigns.flash, :error) == "Invalid email or password"
    end

    conn =
      post(conn, ~p"/users/log_in", %{
        "user" => %{"email" => user.email, "password" => "wrong"}
      })

    assert redirected_to(conn) == "/#login"

    assert Phoenix.Flash.get(conn.assigns.flash, :error) =~
             "blocked after 3 failed login attempts"

    user = User.get_users(user.id)
    assert user.login_attempts == 3
    assert user.status == "B"
  end

  test "blocked user cannot log in with the correct password", %{conn: conn} do
    user =
      users_fixture(
        email: "already-blocked@example.com",
        password: "Admin@123",
        login_attempts: 3,
        status: "B"
      )

    conn =
      post(conn, ~p"/users/log_in", %{
        "user" => %{"email" => user.email, "password" => "Admin@123"}
      })

    assert redirected_to(conn) == "/#login"
    assert Phoenix.Flash.get(conn.assigns.flash, :error) =~ "account is blocked"
    refute get_session(conn, :user_id)
  end

  test "locked user cannot log in with the correct password", %{conn: conn} do
    user =
      users_fixture(
        email: "already-locked@example.com",
        password: "Admin@123",
        login_attempts: 3,
        status: "locked"
      )

    conn =
      post(conn, ~p"/users/log_in", %{
        "user" => %{"email" => user.email, "password" => "Admin@123"}
      })

    assert redirected_to(conn) == "/#login"
    assert Phoenix.Flash.get(conn.assigns.flash, :error) =~ "account is blocked"
    refute get_session(conn, :user_id)
  end

  test "blocked signed-in user is removed from the session", %{conn: conn} do
    user =
      users_fixture(
        email: "blocked-session@example.com",
        password: "Admin@123",
        login_attempts: 3,
        status: "B"
      )

    conn =
      conn
      |> init_test_session(user_id: user.id, last_seen_at: System.system_time(:second))
      |> get(~p"/dashboard")

    assert redirected_to(conn) == "/#login"
    refute get_session(conn, :user_id)
    assert Phoenix.Flash.get(conn.assigns.flash, :error) == "You must log in to access this page."
  end

  test "redirects back to login when credentials are missing", %{conn: conn} do
    conn = post(conn, ~p"/users/log_in", %{})

    assert redirected_to(conn) == "/#login"
    assert Phoenix.Flash.get(conn.assigns.flash, :error) == "Enter your email and password"
  end

  test "redirects unauthenticated dashboard requests to login", %{conn: conn} do
    conn = get(conn, ~p"/dashboard")

    assert redirected_to(conn) == "/#login"
    assert Phoenix.Flash.get(conn.assigns.flash, :error) == "You must log in to access this page."
    assert get_session(conn, :user_return_to) == "/dashboard"
  end

  test "expires an inactive session after five minutes", %{conn: conn} do
    user = users_fixture()
    stale_last_seen_at = System.system_time(:second) - 301

    conn =
      conn
      |> init_test_session(user_id: user.id, last_seen_at: stale_last_seen_at)
      |> get(~p"/dashboard")

    assert redirected_to(conn) == "/#login"
    refute get_session(conn, :user_id)
    assert get_session(conn, :user_return_to) == "/dashboard"
  end

  test "keeps the session connected before five minutes of inactivity", %{conn: conn} do
    role = role_fixture(status: "A", rights: %{"dashboard" => "true"})
    user = users_fixture(role_id: role.id)
    recent_last_seen_at = System.system_time(:second) - 299

    conn =
      conn
      |> init_test_session(user_id: user.id, last_seen_at: recent_last_seen_at)
      |> get(~p"/dashboard")

    assert html_response(conn, 200)
    assert get_session(conn, :user_id) == user.id
    assert get_session(conn, :last_seen_at) > recent_last_seen_at
  end

  test "keeps an active session alive", %{conn: conn} do
    role = role_fixture(status: "A", rights: %{"dashboard" => "true"})
    user = users_fixture(role_id: role.id)
    previous_last_seen_at = System.system_time(:second) - 60

    conn =
      conn
      |> init_test_session(user_id: user.id, last_seen_at: previous_last_seen_at)
      |> post(~p"/users/session/keep_alive")

    assert response(conn, 204) == ""
    assert get_session(conn, :user_id) == user.id
    assert get_session(conn, :last_seen_at) > previous_last_seen_at
  end

  test "logs the user out", %{conn: conn} do
    user = users_fixture()

    conn =
      conn
      |> init_test_session(user_id: user.id)
      |> get(~p"/users/log_out")

    assert redirected_to(conn) == ~p"/"
    refute get_session(conn, :user_id)
    assert conn.resp_cookies["_nac_app_user_remember_me"].max_age == 0
    assert conn.resp_cookies["_nac_app_remembered"].max_age == 0
  end

  test "browser back reset clears the session without a logout flash", %{conn: conn} do
    user = users_fixture()

    conn =
      conn
      |> init_test_session(user_id: user.id, live_socket_id: "users_sessions:#{user.id}")
      |> get(~p"/users/log_out?reason=browser_back")

    assert redirected_to(conn) == ~p"/"
    refute get_session(conn, :user_id)
    refute Phoenix.Flash.get(conn.assigns.flash, :info)
    assert conn.resp_cookies["_nac_app_user_remember_me"].max_age == 0
    assert conn.resp_cookies["_nac_app_remembered"].max_age == 0
  end
end
