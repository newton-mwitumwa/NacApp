defmodule NacApp.CongregationServiceTest do
  use NacApp.DataCase

  alias NacApp.CongregationService

  describe "congregations" do
    alias NacApp.CongregationService.Congregation

    import NacApp.CongregationServiceFixtures

    @invalid_attrs %{
      status: nil,
      subdistrict_id: nil,
      congrgation_name: nil,
      created_by: nil,
      updated_by: nil
    }

    test "list_congregations/0 returns all congregations" do
      congregation = congregation_fixture()
      assert CongregationService.list_congregations() == [congregation]
    end

    test "get_congregation!/1 returns the congregation with given id" do
      congregation = congregation_fixture()
      assert CongregationService.get_congregation!(congregation.id) == congregation
    end

    test "create_congregation/1 with valid data creates a congregation" do
      valid_attrs = %{
        status: "some status",
        subdistrict_id: 42,
        congrgation_name: "some congrgation_name",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %Congregation{} = congregation} =
               CongregationService.create_congregation(valid_attrs)

      assert congregation.status == "some status"
      assert congregation.subdistrict_id == 42
      assert congregation.congrgation_name == "some congrgation_name"
      assert congregation.created_by == 42
      assert congregation.updated_by == 42
    end

    test "create_congregation/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = CongregationService.create_congregation(@invalid_attrs)
    end

    test "update_congregation/2 with valid data updates the congregation" do
      congregation = congregation_fixture()

      update_attrs = %{
        status: "some updated status",
        subdistrict_id: 43,
        congrgation_name: "some updated congrgation_name",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %Congregation{} = congregation} =
               CongregationService.update_congregation(congregation, update_attrs)

      assert congregation.status == "some updated status"
      assert congregation.subdistrict_id == 43
      assert congregation.congrgation_name == "some updated congrgation_name"
      assert congregation.created_by == 43
      assert congregation.updated_by == 43
    end

    test "update_congregation/2 with invalid data returns error changeset" do
      congregation = congregation_fixture()

      assert {:error, %Ecto.Changeset{}} =
               CongregationService.update_congregation(congregation, @invalid_attrs)

      assert congregation == CongregationService.get_congregation!(congregation.id)
    end

    test "delete_congregation/1 deletes the congregation" do
      congregation = congregation_fixture()
      assert {:ok, %Congregation{}} = CongregationService.delete_congregation(congregation)

      assert_raise Ecto.NoResultsError, fn ->
        CongregationService.get_congregation!(congregation.id)
      end
    end

    test "change_congregation/1 returns a congregation changeset" do
      congregation = congregation_fixture()
      assert %Ecto.Changeset{} = CongregationService.change_congregation(congregation)
    end
  end
end
