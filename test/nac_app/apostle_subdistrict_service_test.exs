defmodule NacApp.ApostleSubdistrictServiceTest do
  use NacApp.DataCase

  alias NacApp.ApostleSubdistrictService

  describe "apostlesubdistricts" do
    alias NacApp.ApostleSubdistrictService.ApostleSubDistrict

    import NacApp.ApostleSubdistrictServiceFixtures

    @invalid_attrs %{
      status: nil,
      district_id: nil,
      subdistrict_name: nil,
      created_by: nil,
      updated_by: nil
    }

    test "list_apostlesubdistricts/0 returns all apostlesubdistricts" do
      apostle_sub_district = apostle_sub_district_fixture()
      assert ApostleSubdistrictService.list_apostlesubdistricts() == [apostle_sub_district]
    end

    test "get_apostle_sub_district!/1 returns the apostle_sub_district with given id" do
      apostle_sub_district = apostle_sub_district_fixture()

      assert ApostleSubdistrictService.get_apostle_sub_district!(apostle_sub_district.id) ==
               apostle_sub_district
    end

    test "create_apostle_sub_district/1 with valid data creates a apostle_sub_district" do
      valid_attrs = %{
        status: "some status",
        district_id: 42,
        subdistrict_name: "some subdistrict_name",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %ApostleSubDistrict{} = apostle_sub_district} =
               ApostleSubdistrictService.create_apostle_sub_district(valid_attrs)

      assert apostle_sub_district.status == "some status"
      assert apostle_sub_district.district_id == 42
      assert apostle_sub_district.subdistrict_name == "some subdistrict_name"
      assert apostle_sub_district.created_by == 42
      assert apostle_sub_district.updated_by == 42
    end

    test "create_apostle_sub_district/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} =
               ApostleSubdistrictService.create_apostle_sub_district(@invalid_attrs)
    end

    test "update_apostle_sub_district/2 with valid data updates the apostle_sub_district" do
      apostle_sub_district = apostle_sub_district_fixture()

      update_attrs = %{
        status: "some updated status",
        district_id: 43,
        subdistrict_name: "some updated subdistrict_name",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %ApostleSubDistrict{} = apostle_sub_district} =
               ApostleSubdistrictService.update_apostle_sub_district(
                 apostle_sub_district,
                 update_attrs
               )

      assert apostle_sub_district.status == "some updated status"
      assert apostle_sub_district.district_id == 43
      assert apostle_sub_district.subdistrict_name == "some updated subdistrict_name"
      assert apostle_sub_district.created_by == 43
      assert apostle_sub_district.updated_by == 43
    end

    test "update_apostle_sub_district/2 with invalid data returns error changeset" do
      apostle_sub_district = apostle_sub_district_fixture()

      assert {:error, %Ecto.Changeset{}} =
               ApostleSubdistrictService.update_apostle_sub_district(
                 apostle_sub_district,
                 @invalid_attrs
               )

      assert apostle_sub_district ==
               ApostleSubdistrictService.get_apostle_sub_district!(apostle_sub_district.id)
    end

    test "delete_apostle_sub_district/1 deletes the apostle_sub_district" do
      apostle_sub_district = apostle_sub_district_fixture()

      assert {:ok, %ApostleSubDistrict{}} =
               ApostleSubdistrictService.delete_apostle_sub_district(apostle_sub_district)

      assert_raise Ecto.NoResultsError, fn ->
        ApostleSubdistrictService.get_apostle_sub_district!(apostle_sub_district.id)
      end
    end

    test "change_apostle_sub_district/1 returns a apostle_sub_district changeset" do
      apostle_sub_district = apostle_sub_district_fixture()

      assert %Ecto.Changeset{} =
               ApostleSubdistrictService.change_apostle_sub_district(apostle_sub_district)
    end
  end
end
