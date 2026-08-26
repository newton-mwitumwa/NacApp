defmodule NacApp.PdfMusicServiceTest do
  use NacApp.DataCase

  alias NacApp.PdfMusicService

  describe "pdfmusics" do
    alias NacApp.PdfMusicService.PdfMusic

    import NacApp.PdfMusicServiceFixtures

    @invalid_attrs %{
      status: nil,
      province: nil,
      pdf_music_copy: nil,
      hymn_title: nil,
      rejection_reason: nil,
      created_by: nil,
      updated_by: nil
    }

    test "list_pdfmusics/0 returns all pdfmusics" do
      pdf_music = pdf_music_fixture()
      assert PdfMusicService.list_pdfmusics() == [pdf_music]
    end

    test "get_pdf_music!/1 returns the pdf_music with given id" do
      pdf_music = pdf_music_fixture()
      assert PdfMusicService.get_pdf_music!(pdf_music.id) == pdf_music
    end

    test "create_pdf_music/1 with valid data creates a pdf_music" do
      valid_attrs = %{
        status: "pending",
        province: "some province",
        pdf_music_copy: "some pdf_music_copy",
        hymn_title: "some hymn_title",
        rejection_reason: "some rejection_reason",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %PdfMusic{} = pdf_music} = PdfMusicService.create_pdf_music(valid_attrs)
      assert pdf_music.status == "pending"
      assert pdf_music.province == "some province"
      assert pdf_music.pdf_music_copy == "some pdf_music_copy"
      assert pdf_music.hymn_title == "some hymn_title"
      assert pdf_music.rejection_reason == "some rejection_reason"
      assert pdf_music.created_by == 42
      assert pdf_music.updated_by == 42
    end

    test "create_pdf_music/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = PdfMusicService.create_pdf_music(@invalid_attrs)
    end

    test "update_pdf_music/2 with valid data updates the pdf_music" do
      pdf_music = pdf_music_fixture()

      update_attrs = %{
        status: "approved",
        province: "some updated province",
        pdf_music_copy: "some updated pdf_music_copy",
        hymn_title: "some updated hymn_title",
        rejection_reason: "some updated rejection_reason",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %PdfMusic{} = pdf_music} =
               PdfMusicService.update_pdf_music(pdf_music, update_attrs)

      assert pdf_music.status == "approved"
      assert pdf_music.province == "some updated province"
      assert pdf_music.pdf_music_copy == "some updated pdf_music_copy"
      assert pdf_music.hymn_title == "some updated hymn_title"
      assert pdf_music.rejection_reason == "some updated rejection_reason"
      assert pdf_music.created_by == 43
      assert pdf_music.updated_by == 43
    end

    test "update_pdf_music/2 with invalid data returns error changeset" do
      pdf_music = pdf_music_fixture()

      assert {:error, %Ecto.Changeset{}} =
               PdfMusicService.update_pdf_music(pdf_music, @invalid_attrs)

      assert pdf_music == PdfMusicService.get_pdf_music!(pdf_music.id)
    end

    test "reject_pdf_music/3 refers a pdf_music" do
      pdf_music = pdf_music_fixture()

      assert {:ok, %PdfMusic{} = pdf_music} =
               PdfMusicService.reject_pdf_music(pdf_music.id, 43, "Needs another review")

      assert pdf_music.status == "referred"
      assert pdf_music.updated_by == 43
      assert pdf_music.rejection_reason == "Needs another review"
    end

    test "delete_pdf_music/1 deletes the pdf_music" do
      pdf_music = pdf_music_fixture()
      assert {:ok, %PdfMusic{}} = PdfMusicService.delete_pdf_music(pdf_music)
      assert_raise Ecto.NoResultsError, fn -> PdfMusicService.get_pdf_music!(pdf_music.id) end
    end

    test "change_pdf_music/1 returns a pdf_music changeset" do
      pdf_music = pdf_music_fixture()
      assert %Ecto.Changeset{} = PdfMusicService.change_pdf_music(pdf_music)
    end
  end
end
