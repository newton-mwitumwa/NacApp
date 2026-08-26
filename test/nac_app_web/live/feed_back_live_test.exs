defmodule NacAppWeb.FeedBackLiveTest do
  use NacAppWeb.ConnCase

  import Phoenix.LiveViewTest
  import NacApp.FeedBackServiceFixtures

  @create_attrs %{
    message: "some message",
    status: "some status",
    reporter_name: "some reporter_name",
    reporter_email: "some reporter_email",
    protection_value: "some protection_value",
    isagree: true,
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    message: "some updated message",
    status: "some updated status",
    reporter_name: "some updated reporter_name",
    reporter_email: "some updated reporter_email",
    protection_value: "some updated protection_value",
    isagree: false,
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{
    message: nil,
    status: nil,
    reporter_name: nil,
    reporter_email: nil,
    protection_value: nil,
    isagree: false,
    created_by: nil,
    updated_by: nil
  }
  defp create_feed_back(_) do
    feed_back = feed_back_fixture()

    %{feed_back: feed_back}
  end

  describe "Index" do
    setup [:create_feed_back]

    test "lists all feedback", %{conn: conn, feed_back: feed_back} do
      {:ok, _index_live, html} = live(conn, ~p"/feedback")

      assert html =~ "Listing Feedback"
      assert html =~ feed_back.reporter_name
    end

    test "saves new feed_back", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/feedback")

      assert {:ok, form_live, _} =
               index_live
               |> element("a", "New Feed back")
               |> render_click()
               |> follow_redirect(conn, ~p"/feedback/new")

      assert render(form_live) =~ "New Feed back"

      assert form_live
             |> form("#feed_back-form", feed_back: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#feed_back-form", feed_back: @create_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/feedback")

      html = render(index_live)
      assert html =~ "Feed back created successfully"
      assert html =~ "some reporter_name"
    end

    test "updates feed_back in listing", %{conn: conn, feed_back: feed_back} do
      {:ok, index_live, _html} = live(conn, ~p"/feedback")

      assert {:ok, form_live, _html} =
               index_live
               |> element("#feedback-#{feed_back.id} a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/feedback/#{feed_back}/edit")

      assert render(form_live) =~ "Edit Feed back"

      assert form_live
             |> form("#feed_back-form", feed_back: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, index_live, _html} =
               form_live
               |> form("#feed_back-form", feed_back: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/feedback")

      html = render(index_live)
      assert html =~ "Feed back updated successfully"
      assert html =~ "some updated reporter_name"
    end

    test "deletes feed_back in listing", %{conn: conn, feed_back: feed_back} do
      {:ok, index_live, _html} = live(conn, ~p"/feedback")

      assert index_live |> element("#feedback-#{feed_back.id} a", "Delete") |> render_click()
      refute has_element?(index_live, "#feedback-#{feed_back.id}")
    end
  end

  describe "Show" do
    setup [:create_feed_back]

    test "displays feed_back", %{conn: conn, feed_back: feed_back} do
      {:ok, _show_live, html} = live(conn, ~p"/feedback/#{feed_back}")

      assert html =~ "Show Feed back"
      assert html =~ feed_back.reporter_name
    end

    test "updates feed_back and returns to show", %{conn: conn, feed_back: feed_back} do
      {:ok, show_live, _html} = live(conn, ~p"/feedback/#{feed_back}")

      assert {:ok, form_live, _} =
               show_live
               |> element("a", "Edit")
               |> render_click()
               |> follow_redirect(conn, ~p"/feedback/#{feed_back}/edit?return_to=show")

      assert render(form_live) =~ "Edit Feed back"

      assert form_live
             |> form("#feed_back-form", feed_back: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      assert {:ok, show_live, _html} =
               form_live
               |> form("#feed_back-form", feed_back: @update_attrs)
               |> render_submit()
               |> follow_redirect(conn, ~p"/feedback/#{feed_back}")

      html = render(show_live)
      assert html =~ "Feed back updated successfully"
      assert html =~ "some updated reporter_name"
    end
  end
end
