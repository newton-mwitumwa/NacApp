defmodule NacApp.ChoirLevelRegisterServiceTest do
  use NacApp.DataCase

  alias NacApp.ChoirLevelRegisterService

  describe "choirlevels" do
    alias NacApp.ChoirLevelRegisterService.ChoirLevel

    import NacApp.ChoirLevelRegisterServiceFixtures

    @invalid_attrs %{status: nil, level_name: nil, created_by: nil, updated_by: nil}

    test "list_choirlevels/0 returns all choirlevels" do
      choir_level = choir_level_fixture()
      assert ChoirLevelRegisterService.list_choirlevels() == [choir_level]
    end

    test "get_choir_level!/1 returns the choir_level with given id" do
      choir_level = choir_level_fixture()
      assert ChoirLevelRegisterService.get_choir_level!(choir_level.id) == choir_level
    end

    test "create_choir_level/1 with valid data creates a choir_level" do
      valid_attrs = %{
        status: "some status",
        level_name: "some level_name",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %ChoirLevel{} = choir_level} =
               ChoirLevelRegisterService.create_choir_level(valid_attrs)

      assert choir_level.status == "some status"
      assert choir_level.level_name == "some level_name"
      assert choir_level.created_by == 42
      assert choir_level.updated_by == 42
    end

    test "create_choir_level/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} =
               ChoirLevelRegisterService.create_choir_level(@invalid_attrs)
    end

    test "update_choir_level/2 with valid data updates the choir_level" do
      choir_level = choir_level_fixture()

      update_attrs = %{
        status: "some updated status",
        level_name: "some updated level_name",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %ChoirLevel{} = choir_level} =
               ChoirLevelRegisterService.update_choir_level(choir_level, update_attrs)

      assert choir_level.status == "some updated status"
      assert choir_level.level_name == "some updated level_name"
      assert choir_level.created_by == 43
      assert choir_level.updated_by == 43
    end

    test "update_choir_level/2 with invalid data returns error changeset" do
      choir_level = choir_level_fixture()

      assert {:error, %Ecto.Changeset{}} =
               ChoirLevelRegisterService.update_choir_level(choir_level, @invalid_attrs)

      assert choir_level == ChoirLevelRegisterService.get_choir_level!(choir_level.id)
    end

    test "delete_choir_level/1 deletes the choir_level" do
      choir_level = choir_level_fixture()
      assert {:ok, %ChoirLevel{}} = ChoirLevelRegisterService.delete_choir_level(choir_level)

      assert_raise Ecto.NoResultsError, fn ->
        ChoirLevelRegisterService.get_choir_level!(choir_level.id)
      end
    end

    test "change_choir_level/1 returns a choir_level changeset" do
      choir_level = choir_level_fixture()
      assert %Ecto.Changeset{} = ChoirLevelRegisterService.change_choir_level(choir_level)
    end
  end
end
