defmodule NacAppWeb.AnnouncementLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.AnnouncementsServiceFixtures

  @create_attrs %{
    status: "some status",
    description: "some description",
    announcement: "some announcement",
    announcement_type: "some announcement_type",
    duration: "some duration",
    date_and_time: "2026-05-07T14:47:00",
    venue: "some venue",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    status: "some updated status",
    description: "some updated description",
    announcement: "some updated announcement",
    announcement_type: "some updated announcement_type",
    duration: "some updated duration",
    date_and_time: "2026-05-08T14:47:00",
    venue: "some updated venue",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{
    status: nil,
    description: nil,
    announcement: nil,
    announcement_type: nil,
    duration: nil,
    date_and_time: nil,
    venue: nil,
    created_by: nil,
    updated_by: nil
  }
  defp create_announcement(_) do
    announcement = announcement_fixture()

    %{announcement: announcement}
  end

  describe "Index" do
    setup [:create_announcement]

    test "lists all announcements", %{conn: conn, announcement: announcement} do
      {:ok, _index_live, html} = live(conn, ~p"/announcements")

      assert html =~ "Listing Announcements"
      assert html =~ announcement.announcement
    end

    test "saves new announcement", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/announcements")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Announcement")
               |> render_click()
               |> follow_redirect(conn, ~p"/announcements/new")

      assert render(form_live) =~ "New Announcement"

      assert form_live
             |> form("#announcement-form", announcement: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#announcement-form", announcement: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/announcements")

      html = render(index_live)
      assert html =~ "Announcement created successfully"
      assert html =~ "some announcement"
    end

    test "updates announcement in listing", %{conn: conn, announcement: announcement} do
      {:ok, index_live, _html} = live(conn, ~p"/announcements")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#announcements-#{announcement.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/announcements/#{announcement}/edit")

      assert render(form_live) =~ "Edit Announcement"

      assert form_live
             |> form("#announcement-form", announcement: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#announcement-form", announcement: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/announcements")

      html = render(index_live)
      assert html =~ "Announcement updated successfully"
      assert html =~ "some updated announcement"
    end

    test "deletes announcement in listing", %{conn: conn, announcement: announcement} do
      {:ok, index_live, _html} = live(conn, ~p"/announcements")

      assert index_live
             |> element("#announcements-#{announcement.id} a", "Delete")
             |> render_click()

      refute has_element?(index_live, "#announcements-#{announcement.id}")
    end
  end

  describe "Show" do
    setup [:create_announcement]

    test "displays announcement", %{conn: conn, announcement: announcement} do
      {:ok, _show_live, html} = live(conn, ~p"/announcements/#{announcement}")

      assert html =~ "Show Announcement"
      assert html =~ announcement.announcement
    end

    test "updates announcement and returns to show", %{conn: conn, announcement: announcement} do
      {:ok, show_live, _html} = live(conn, ~p"/announcements/#{announcement}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/announcements/#{announcement}/edit?return_to=show")

      assert render(form_live) =~ "Edit Announcement"

      assert form_live
             |> form("#announcement-form", announcement: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#announcement-form", announcement: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/announcements/#{announcement}")

      html = render(show_live)
      assert html =~ "Announcement updated successfully"
      assert html =~ "some updated announcement"
    end
  end
end
