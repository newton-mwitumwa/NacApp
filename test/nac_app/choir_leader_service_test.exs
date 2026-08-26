defmodule NacApp.ChoirLeaderServiceTest do
  use NacApp.DataCase

  alias NacApp.ChoirLeaderService

  describe "choirleaders" do
    alias NacApp.ChoirLeaderService.ChoirLeader

    import NacApp.ChoirLeaderServiceFixtures

    @invalid_attrs %{
      position: nil,
      status: nil,
      choir_group_id: nil,
      apostle_area_id: nil,
      apostle_district_id: nil,
      congrgation_id: nil,
      first_name: nil,
      last_name: nil,
      created_by: nil,
      updated_by: nil
    }

    test "list_choirleaders/0 returns all choirleaders" do
      choir_leader = choir_leader_fixture()
      assert ChoirLeaderService.list_choirleaders() == [choir_leader]
    end

    test "get_choir_leader!/1 returns the choir_leader with given id" do
      choir_leader = choir_leader_fixture()
      assert ChoirLeaderService.get_choir_leader!(choir_leader.id) == choir_leader
    end

    test "create_choir_leader/1 with valid data creates a choir_leader" do
      valid_attrs = %{
        position: "some position",
        status: "some status",
        choir_group_id: 42,
        apostle_area_id: 42,
        apostle_district_id: 42,
        congrgation_id: 42,
        first_name: "some first_name",
        last_name: "some last_name",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %ChoirLeader{} = choir_leader} =
               ChoirLeaderService.create_choir_leader(valid_attrs)

      assert choir_leader.position == "some position"
      assert choir_leader.status == "some status"
      assert choir_leader.choir_group_id == 42
      assert choir_leader.apostle_area_id == 42
      assert choir_leader.apostle_district_id == 42
      assert choir_leader.congrgation_id == 42
      assert choir_leader.first_name == "some first_name"
      assert choir_leader.last_name == "some last_name"
      assert choir_leader.created_by == 42
      assert choir_leader.updated_by == 42
    end

    test "create_choir_leader/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = ChoirLeaderService.create_choir_leader(@invalid_attrs)
    end

    test "update_choir_leader/2 with valid data updates the choir_leader" do
      choir_leader = choir_leader_fixture()

      update_attrs = %{
        position: "some updated position",
        status: "some updated status",
        choir_group_id: 43,
        apostle_area_id: 43,
        apostle_district_id: 43,
        congrgation_id: 43,
        first_name: "some updated first_name",
        last_name: "some updated last_name",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %ChoirLeader{} = choir_leader} =
               ChoirLeaderService.update_choir_leader(choir_leader, update_attrs)

      assert choir_leader.position == "some updated position"
      assert choir_leader.status == "some updated status"
      assert choir_leader.choir_group_id == 43
      assert choir_leader.apostle_area_id == 43
      assert choir_leader.apostle_district_id == 43
      assert choir_leader.congrgation_id == 43
      assert choir_leader.first_name == "some updated first_name"
      assert choir_leader.last_name == "some updated last_name"
      assert choir_leader.created_by == 43
      assert choir_leader.updated_by == 43
    end

    test "update_choir_leader/2 with invalid data returns error changeset" do
      choir_leader = choir_leader_fixture()

      assert {:error, %Ecto.Changeset{}} =
               ChoirLeaderService.update_choir_leader(choir_leader, @invalid_attrs)

      assert choir_leader == ChoirLeaderService.get_choir_leader!(choir_leader.id)
    end

    test "delete_choir_leader/1 deletes the choir_leader" do
      choir_leader = choir_leader_fixture()
      assert {:ok, %ChoirLeader{}} = ChoirLeaderService.delete_choir_leader(choir_leader)

      assert_raise Ecto.NoResultsError, fn ->
        ChoirLeaderService.get_choir_leader!(choir_leader.id)
      end
    end

    test "change_choir_leader/1 returns a choir_leader changeset" do
      choir_leader = choir_leader_fixture()
      assert %Ecto.Changeset{} = ChoirLeaderService.change_choir_leader(choir_leader)
    end
  end
end
