defmodule NacApp.ThemeServiceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.ThemeService` context.
  """

  @doc """
  Generate a theme.
  """
  def theme_fixture(attrs \\ %{}) do
    {:ok, theme} =
      attrs
      |> Enum.into(%{
        bible_verse: "some bible_verse",
        bible_word: "some bible_word",
        created_by: 42,
        status: "some status",
        theme: "some theme",
        updated_by: 42
      })
      |> NacApp.ThemeService.create_theme()

    theme
  end
end
