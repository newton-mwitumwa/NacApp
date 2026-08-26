defmodule NacAppWeb.PdfMusicLiveTest do
  use NacAppWeb.ConnCase

  import NacApp.PdfMusicServiceFixtures
  import NacApp.UserFixtures
  import Phoenix.LiveViewTest

  @create_attrs %{
    status: "pending",
    province: "some province",
    pdf_music_copy: "some pdf_music_copy",
    hymn_title: "some hymn_title",
    created_by: 42,
    updated_by: 42
  }
  @update_attrs %{
    status: "approved",
    province: "some updated province",
    pdf_music_copy: "some updated pdf_music_copy",
    hymn_title: "some updated hymn_title",
    created_by: 43,
    updated_by: 43
  }
  @invalid_attrs %{
    status: nil,
    province: nil,
    pdf_music_copy: nil,
    hymn_title: nil,
    created_by: nil,
    updated_by: nil
  }

  defp create_pdf_music(_) do
    pdf_music = pdf_music_fixture()

    %{pdf_music: pdf_music}
  end

  defp log_in(%{conn: conn}) do
    user = users_fixture()

    conn =
      conn
      |> Plug.Test.init_test_session(%{})
      |> Plug.Conn.put_session(:user_id, user.id)

    %{conn: conn, current_user: user}
  end

  describe "Index" do
    setup [:log_in, :create_pdf_music]

    test "lists all pdf music", %{conn: conn, pdf_music: pdf_music} do
      {:ok, _index_live, html} = live(conn, ~p"/pdf_music_management")

      assert html =~ "Listing PDF Music"
      assert html =~ pdf_music.province
    end

    test "saves new pdf_music", %{conn: conn} do
      {:ok, index_live, _html} = live(conn, ~p"/pdf_music_management")

      index_live
      |> element("a", "New PDF Music")
      |> render_click()

      assert_patch(index_live, ~p"/pdf_music_management/new")
      assert render(index_live) =~ "Create PDF Music"

      assert index_live
             |> form("#pdf-music-form", pdf_music: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      index_live
      |> form("#pdf-music-form", pdf_music: @create_attrs)
      |> render_submit()

      assert_patch(index_live, ~p"/pdf_music_management")

      html = render(index_live)
      assert html =~ "PDF music created successfully"
      assert html =~ "some province"
    end

    test "updates pdf_music in listing", %{conn: conn, pdf_music: pdf_music} do
      {:ok, index_live, _html} = live(conn, ~p"/pdf_music_management")

      index_live
      |> element("#pdf_music-#{pdf_music.id} a", "Edit")
      |> render_click()

      assert_patch(index_live, ~p"/pdf_music_management/#{pdf_music}/edit")
      assert render(index_live) =~ "Edit PDF Music"

      assert index_live
             |> form("#pdf-music-form", pdf_music: @invalid_attrs)
             |> render_change() =~ "can&#39;t be blank"

      index_live
      |> form("#pdf-music-form", pdf_music: @update_attrs)
      |> render_submit()

      assert_patch(index_live, ~p"/pdf_music_management")

      html = render(index_live)
      assert html =~ "PDF music updated successfully"
      assert html =~ "some updated province"
    end

    test "approves and refers pdf_music in listing", %{conn: conn, pdf_music: pdf_music} do
      {:ok, index_live, _html} = live(conn, ~p"/pdf_music_management")

      assert render(index_live) =~ "Pending"

      assert index_live
             |> element("#pdf_music-#{pdf_music.id} a", "Approve")
             |> render_click()

      html = render(index_live)
      assert html =~ "PDF music approved successfully"
      assert html =~ "Refer"

      index_live
      |> element("#pdf_music-#{pdf_music.id} a", "Refer")
      |> render_click()

      assert_patch(index_live, ~p"/pdf_music_management/#{pdf_music}/reject")
      assert render(index_live) =~ "Refer PDF Music"

      assert index_live
             |> form("#pdf-music-reject-form", reject: %{rejection_reason: ""})
             |> render_change() =~ "can&#39;t be blank"

      index_live
      |> form("#pdf-music-reject-form", reject: %{rejection_reason: "Wrong file"})
      |> render_submit()

      assert_patch(index_live, ~p"/pdf_music_management")

      html = render(index_live)
      assert html =~ "PDF music referred successfully"
      assert html =~ "Approve"
    end

    test "views pdf_music in listing", %{conn: conn, pdf_music: pdf_music} do
      {:ok, index_live, _html} = live(conn, ~p"/pdf_music_management")

      index_live
      |> element("#pdf_music-#{pdf_music.id} a", "View")
      |> render_click()

      assert_patch(index_live, ~p"/pdf_music_management/#{pdf_music}/view")
      assert render(index_live) =~ "View PDF Music"
      assert render(index_live) =~ pdf_music.province
    end
  end
end
