defmodule NacApp.ChoirGroupServiceTest do
  use NacApp.DataCase

  alias NacApp.ChoirGroupService

  describe "choirgroups" do
    alias NacApp.ChoirGroupService.ChoirGroup

    import NacApp.ChoirGroupServiceFixtures

    @invalid_attrs %{status: nil, group_name: nil, created_by: nil, updated_by: nil}

    test "list_choirgroups/0 returns all choirgroups" do
      choir_group = choir_group_fixture()
      assert ChoirGroupService.list_choirgroups() == [choir_group]
    end

    test "get_choir_group!/1 returns the choir_group with given id" do
      choir_group = choir_group_fixture()
      assert ChoirGroupService.get_choir_group!(choir_group.id) == choir_group
    end

    test "create_choir_group/1 with valid data creates a choir_group" do
      valid_attrs = %{
        status: "some status",
        group_name: "some group_name",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %ChoirGroup{} = choir_group} =
               ChoirGroupService.create_choir_group(valid_attrs)

      assert choir_group.status == "some status"
      assert choir_group.group_name == "some group_name"
      assert choir_group.created_by == 42
      assert choir_group.updated_by == 42
    end

    test "create_choir_group/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = ChoirGroupService.create_choir_group(@invalid_attrs)
    end

    test "update_choir_group/2 with valid data updates the choir_group" do
      choir_group = choir_group_fixture()

      update_attrs = %{
        status: "some updated status",
        group_name: "some updated group_name",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %ChoirGroup{} = choir_group} =
               ChoirGroupService.update_choir_group(choir_group, update_attrs)

      assert choir_group.status == "some updated status"
      assert choir_group.group_name == "some updated group_name"
      assert choir_group.created_by == 43
      assert choir_group.updated_by == 43
    end

    test "update_choir_group/2 with invalid data returns error changeset" do
      choir_group = choir_group_fixture()

      assert {:error, %Ecto.Changeset{}} =
               ChoirGroupService.update_choir_group(choir_group, @invalid_attrs)

      assert choir_group == ChoirGroupService.get_choir_group!(choir_group.id)
    end

    test "delete_choir_group/1 deletes the choir_group" do
      choir_group = choir_group_fixture()
      assert {:ok, %ChoirGroup{}} = ChoirGroupService.delete_choir_group(choir_group)

      assert_raise Ecto.NoResultsError, fn ->
        ChoirGroupService.get_choir_group!(choir_group.id)
      end
    end

    test "change_choir_group/1 returns a choir_group changeset" do
      choir_group = choir_group_fixture()
      assert %Ecto.Changeset{} = ChoirGroupService.change_choir_group(choir_group)
    end
  end
end
