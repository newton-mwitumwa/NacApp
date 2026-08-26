defmodule NacApp.ThemeServiceTest do
  use NacApp.DataCase

  alias NacApp.ThemeService

  describe "themes" do
    alias NacApp.ThemeService.Theme

    import NacApp.ThemeServiceFixtures

    @invalid_attrs %{
      status: nil,
      bible_verse: nil,
      bible_word: nil,
      theme: nil,
      created_by: nil,
      updated_by: nil
    }

    test "list_themes/0 returns all themes" do
      theme = theme_fixture()
      assert ThemeService.list_themes() == [theme]
    end

    test "get_theme!/1 returns the theme with given id" do
      theme = theme_fixture()
      assert ThemeService.get_theme!(theme.id) == theme
    end

    test "create_theme/1 with valid data creates a theme" do
      valid_attrs = %{
        status: "some status",
        bible_verse: "some bible_verse",
        bible_word: "some bible_word",
        theme: "some theme",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %Theme{} = theme} = ThemeService.create_theme(valid_attrs)
      assert theme.status == "some status"
      assert theme.bible_verse == "some bible_verse"
      assert theme.bible_word == "some bible_word"
      assert theme.theme == "some theme"
      assert theme.created_by == 42
      assert theme.updated_by == 42
    end

    test "create_theme/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = ThemeService.create_theme(@invalid_attrs)
    end

    test "update_theme/2 with valid data updates the theme" do
      theme = theme_fixture()

      update_attrs = %{
        status: "some updated status",
        bible_verse: "some updated bible_verse",
        bible_word: "some updated bible_word",
        theme: "some updated theme",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %Theme{} = theme} = ThemeService.update_theme(theme, update_attrs)
      assert theme.status == "some updated status"
      assert theme.bible_verse == "some updated bible_verse"
      assert theme.bible_word == "some updated bible_word"
      assert theme.theme == "some updated theme"
      assert theme.created_by == 43
      assert theme.updated_by == 43
    end

    test "update_theme/2 with invalid data returns error changeset" do
      theme = theme_fixture()
      assert {:error, %Ecto.Changeset{}} = ThemeService.update_theme(theme, @invalid_attrs)
      assert theme == ThemeService.get_theme!(theme.id)
    end

    test "delete_theme/1 deletes the theme" do
      theme = theme_fixture()
      assert {:ok, %Theme{}} = ThemeService.delete_theme(theme)
      assert_raise Ecto.NoResultsError, fn -> ThemeService.get_theme!(theme.id) end
    end

    test "change_theme/1 returns a theme changeset" do
      theme = theme_fixture()
      assert %Ecto.Changeset{} = ThemeService.change_theme(theme)
    end
  end
end
