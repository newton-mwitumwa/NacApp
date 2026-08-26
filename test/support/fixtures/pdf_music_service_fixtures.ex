defmodule NacApp.PdfMusicServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.PdfMusicService` context.
  """

  @doc """
  Generate a pdf_music.
  """
  def pdf_music_fixture(attrs \\ %{}) do
    {:ok, pdf_music} =
      attrs
      |> Enum.into(%{
        created_by: 42,
        hymn_title: "some hymn_title",
        pdf_music_copy: "some pdf_music_copy",
        province: "some province",
        rejection_reason: "some rejection_reason",
        status: "pending",
        updated_by: 42
      })
      |> NacApp.PdfMusicService.create_pdf_music()

    pdf_music
  end
end
