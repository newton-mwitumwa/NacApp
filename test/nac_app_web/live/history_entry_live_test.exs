defmodule NacAppWeb.HistoryEntryLiveTest do
  use NacAppWeb.ConnCase

  import NacApp.RoleServiceFixtures
  import NacApp.UserFixtures
  import Phoenix.LiveViewTest

  alias NacApp.HistoryService

  test "creates a landing-page history entry from settings", %{conn: conn} do
    role =
      role_fixture(
        is_stuff: "true",
        status: "A",
        rights: %{
          "view_history_entry" => "true",
          "create_history_entry" => "true"
        }
      )

    user = users_fixture(role_id: role.id, status: "A")

    conn =
      init_test_session(conn,
        user_id: user.id,
        last_seen_at: System.system_time(:second)
      )

    {:ok, view, _html} = live(conn, ~p"/history_settings")
    assert has_element?(view, "#history-entries-table")

    view |> element("#new-history-entry") |> render_click()
    assert_patch(view, ~p"/history_settings/new")

    view
    |> form("#history-entry-form",
      history_entry: %{
        year_label: "2026",
        description: "Configured from settings.",
        status: "A"
      }
    )
    |> render_submit()

    assert Enum.any?(HistoryService.list_active_history_entries(), &(&1.year_label == "2026"))
  end

  test "options dropdown supports view, edit, delete, activate, and deactivate", %{conn: conn} do
    role =
      role_fixture(
        is_stuff: "true",
        status: "A",
        rights: %{
          "view_history_entry" => "true",
          "update_history_entry" => "true",
          "delete_history_entry" => "true"
        }
      )

    user = users_fixture(role_id: role.id, status: "A")

    {:ok, entry} =
      HistoryService.create_history_entry(%{
        year_label: "Options",
        description: "Options dropdown test.",
        display_order: 20,
        status: "A"
      })

    conn =
      init_test_session(conn,
        user_id: user.id,
        last_seen_at: System.system_time(:second)
      )

    {:ok, view, _html} = live(conn, ~p"/history_settings")

    assert has_element?(view, "#history-entry-options-#{entry.id}")
    assert has_element?(view, "a[href='/history_settings/#{entry.id}/view']", "View")
    assert has_element?(view, "a[href='/history_settings/#{entry.id}/edit']", "Edit")
    assert has_element?(view, "#delete-history-entry-#{entry.id}", "Delete")
    assert has_element?(view, "#deactivate-history-entry-#{entry.id}", "Deactivate")
    refute has_element?(view, "#activate-history-entry-#{entry.id}")

    view |> element("#deactivate-history-entry-#{entry.id}") |> render_click()
    assert HistoryService.get_history_entry!(entry.id).status == "D"
    assert has_element?(view, "#activate-history-entry-#{entry.id}", "Activate")

    view |> element("#activate-history-entry-#{entry.id}") |> render_click()
    assert HistoryService.get_history_entry!(entry.id).status == "A"

    view |> element("a[href='/history_settings/#{entry.id}/view']") |> render_click()
    assert_patch(view, ~p"/history_settings/#{entry.id}/view")
    assert has_element?(view, "#history-entry-view")
  end

  test "filters, sorts, and paginates history milestones", %{conn: conn} do
    role =
      role_fixture(
        is_stuff: "true",
        status: "A",
        rights: %{"view_history_entry" => "true"}
      )

    user = users_fixture(role_id: role.id, status: "A")

    entries =
      for number <- 1..12 do
        {:ok, entry} =
          HistoryService.create_history_entry(%{
            year_label: "Test #{String.pad_leading(Integer.to_string(number), 2, "0")}",
            description: "Milestone #{number}",
            display_order: 100 + number,
            status: if(number == 12, do: "D", else: "A")
          })

        entry
      end

    conn =
      init_test_session(conn,
        user_id: user.id,
        last_seen_at: System.system_time(:second)
      )

    {:ok, view, _html} = live(conn, ~p"/history_settings")

    assert has_element?(view, "#history-next-page:not([disabled])")
    view |> element("#history-next-page") |> render_click()
    assert has_element?(view, "#history-entry-options-#{List.last(entries).id}")

    render_change(view, "filter", %{"filter" => %{"q" => "Test 12", "status" => ""}})
    assert has_element?(view, "#history-entry-options-#{List.last(entries).id}")
    refute has_element?(view, "#history-entry-options-#{List.first(entries).id}")

    render_change(view, "filter", %{"filter" => %{"q" => "", "status" => "D"}})
    assert has_element?(view, "#history-entry-options-#{List.last(entries).id}")

    view |> element("#sort-history-year_label") |> render_click()
    assert has_element?(view, "#sort-history-year_label")
  end
end
