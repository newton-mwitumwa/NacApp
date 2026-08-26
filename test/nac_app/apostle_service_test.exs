defmodule NacApp.ApostleServiceTest do
  use NacApp.DataCase

  alias NacApp.ApostleService

  describe "apostles" do
    alias NacApp.ApostleService.Apostle

    import NacApp.ApostleServiceFixtures

    @invalid_attrs %{
      status: nil,
      apostle_area_id: nil,
      apostle_first_name: nil,
      apostle_last_name: nil,
      apostle_man_number: nil,
      mobile_number: nil,
      created_by: nil,
      updated_by: nil,
      islead: nil
    }

    test "list_apostles/0 returns all apostles" do
      apostle = apostle_fixture()
      assert ApostleService.list_apostles() == [apostle]
    end

    test "get_apostle!/1 returns the apostle with given id" do
      apostle = apostle_fixture()
      assert ApostleService.get_apostle!(apostle.id) == apostle
    end

    test "create_apostle/1 with valid data creates a apostle" do
      valid_attrs = %{
        status: "some status",
        apostle_area_id: 42,
        apostle_first_name: "some apostle_first_name",
        apostle_last_name: "some apostle_last_name",
        apostle_man_number: "some apostle_man_number",
        mobile_number: "some mobile_number",
        created_by: 42,
        updated_by: 42,
        islead: true
      }

      assert {:ok, %Apostle{} = apostle} = ApostleService.create_apostle(valid_attrs)
      assert apostle.status == "some status"
      assert apostle.apostle_area_id == 42
      assert apostle.apostle_first_name == "some apostle_first_name"
      assert apostle.apostle_last_name == "some apostle_last_name"
      assert apostle.apostle_man_number =~ ~r/^\d{6}$/
      assert apostle.mobile_number == "some mobile_number"
      assert apostle.created_by == 42
      assert apostle.updated_by == 42
      assert apostle.islead == true
    end

    test "create_apostle/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = ApostleService.create_apostle(@invalid_attrs)
    end

    test "update_apostle/2 with valid data updates the apostle" do
      apostle = apostle_fixture()
      man_number = apostle.apostle_man_number

      update_attrs = %{
        status: "some updated status",
        apostle_area_id: 43,
        apostle_first_name: "some updated apostle_first_name",
        apostle_last_name: "some updated apostle_last_name",
        apostle_man_number: "some updated apostle_man_number",
        mobile_number: "some updated mobile_number",
        created_by: 43,
        updated_by: 43,
        islead: false
      }

      assert {:ok, %Apostle{} = apostle} = ApostleService.update_apostle(apostle, update_attrs)
      assert apostle.status == "some updated status"
      assert apostle.apostle_area_id == 43
      assert apostle.apostle_first_name == "some updated apostle_first_name"
      assert apostle.apostle_last_name == "some updated apostle_last_name"
      assert apostle.apostle_man_number == man_number
      assert apostle.mobile_number == "some updated mobile_number"
      assert apostle.created_by == 43
      assert apostle.updated_by == 43
      assert apostle.islead == false
    end

    test "update_apostle/2 with invalid data returns error changeset" do
      apostle = apostle_fixture()
      assert {:error, %Ecto.Changeset{}} = ApostleService.update_apostle(apostle, @invalid_attrs)
      assert apostle == ApostleService.get_apostle!(apostle.id)
    end

    test "delete_apostle/1 deletes the apostle" do
      apostle = apostle_fixture()
      assert {:ok, %Apostle{}} = ApostleService.delete_apostle(apostle)
      assert_raise Ecto.NoResultsError, fn -> ApostleService.get_apostle!(apostle.id) end
    end

    test "change_apostle/1 returns a apostle changeset" do
      apostle = apostle_fixture()
      assert %Ecto.Changeset{} = ApostleService.change_apostle(apostle)
    end
  end
end
