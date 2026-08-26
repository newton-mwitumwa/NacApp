defmodule NacApp.ApostledistrictServiceTest do
  use NacApp.DataCase

  alias NacApp.ApostledistrictService

  describe "apostledistricts" do
    alias NacApp.ApostledistrictService.ApostleDistrict

    import NacApp.ApostledistrictServiceFixtures

    @invalid_attrs %{
      status: nil,
      apostlearea_id: nil,
      apostledistrict_name: nil,
      created_by: nil,
      updated_by: nil
    }

    test "list_apostledistricts/0 returns all apostledistricts" do
      apostle_district = apostle_district_fixture()
      assert ApostledistrictService.list_apostledistricts() == [apostle_district]
    end

    test "get_apostle_district!/1 returns the apostle_district with given id" do
      apostle_district = apostle_district_fixture()
      assert ApostledistrictService.get_apostle_district!(apostle_district.id) == apostle_district
    end

    test "create_apostle_district/1 with valid data creates a apostle_district" do
      valid_attrs = %{
        status: "D",
        apostlearea_id: 42,
        apostledistrict_name: "some apostledistrict_name",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %ApostleDistrict{} = apostle_district} =
               ApostledistrictService.create_apostle_district(valid_attrs)

      assert apostle_district.status == "some status"
      assert apostle_district.apostlearea_id == 42
      assert apostle_district.apostledistrict_name == "some apostledistrict_name"
      assert apostle_district.created_by == 42
      assert apostle_district.updated_by == 42
    end

    test "create_apostle_district/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} =
               ApostledistrictService.create_apostle_district(@invalid_attrs)
    end

    test "update_apostle_district/2 with valid data updates the apostle_district" do
      apostle_district = apostle_district_fixture()

      update_attrs = %{
        status: "D",
        apostlearea_id: 43,
        apostledistrict_name: "some updated apostledistrict_name",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %ApostleDistrict{} = apostle_district} =
               ApostledistrictService.update_apostle_district(apostle_district, update_attrs)

      assert apostle_district.status == "some updated status"
      assert apostle_district.apostlearea_id == 43
      assert apostle_district.apostledistrict_name == "some updated apostledistrict_name"
      assert apostle_district.created_by == 43
      assert apostle_district.updated_by == 43
    end

    test "update_apostle_district/2 with invalid data returns error changeset" do
      apostle_district = apostle_district_fixture()

      assert {:error, %Ecto.Changeset{}} =
               ApostledistrictService.update_apostle_district(apostle_district, @invalid_attrs)

      assert apostle_district == ApostledistrictService.get_apostle_district!(apostle_district.id)
    end

    test "delete_apostle_district/1 deletes the apostle_district" do
      apostle_district = apostle_district_fixture()

      assert {:ok, %ApostleDistrict{}} =
               ApostledistrictService.delete_apostle_district(apostle_district)

      assert_raise Ecto.NoResultsError, fn ->
        ApostledistrictService.get_apostle_district!(apostle_district.id)
      end
    end

    test "change_apostle_district/1 returns a apostle_district changeset" do
      apostle_district = apostle_district_fixture()
      assert %Ecto.Changeset{} = ApostledistrictService.change_apostle_district(apostle_district)
    end
  end
end
