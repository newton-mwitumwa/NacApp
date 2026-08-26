defmodule NacApp.MinisterServiceTest do
  use NacApp.DataCase

  alias NacApp.MinisterService

  describe "ministers" do
    alias NacApp.MinisterService.Minister

    import NacApp.MinisterServiceFixtures

    @invalid_attrs %{status: nil, ministry_name: nil, created_by: nil, updated_by: nil}

    test "list_ministers/0 returns all ministers" do
      minister = minister_fixture()
      assert MinisterService.list_ministers() == [minister]
    end

    test "get_minister!/1 returns the minister with given id" do
      minister = minister_fixture()
      assert MinisterService.get_minister!(minister.id) == minister
    end

    test "create_minister/1 with valid data creates a minister" do
      valid_attrs = %{
        status: "some status",
        ministry_name: "some ministry_name",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %Minister{} = minister} = MinisterService.create_minister(valid_attrs)
      assert minister.status == "some status"
      assert minister.ministry_name == "some ministry_name"
      assert minister.created_by == 42
      assert minister.updated_by == 42
    end

    test "create_minister/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = MinisterService.create_minister(@invalid_attrs)
    end

    test "update_minister/2 with valid data updates the minister" do
      minister = minister_fixture()

      update_attrs = %{
        status: "some updated status",
        ministry_name: "some updated ministry_name",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %Minister{} = minister} =
               MinisterService.update_minister(minister, update_attrs)

      assert minister.status == "some updated status"
      assert minister.ministry_name == "some updated ministry_name"
      assert minister.created_by == 43
      assert minister.updated_by == 43
    end

    test "update_minister/2 with invalid data returns error changeset" do
      minister = minister_fixture()

      assert {:error, %Ecto.Changeset{}} =
               MinisterService.update_minister(minister, @invalid_attrs)

      assert minister == MinisterService.get_minister!(minister.id)
    end

    test "delete_minister/1 deletes the minister" do
      minister = minister_fixture()
      assert {:ok, %Minister{}} = MinisterService.delete_minister(minister)
      assert_raise Ecto.NoResultsError, fn -> MinisterService.get_minister!(minister.id) end
    end

    test "change_minister/1 returns a minister changeset" do
      minister = minister_fixture()
      assert %Ecto.Changeset{} = MinisterService.change_minister(minister)
    end
  end
end
