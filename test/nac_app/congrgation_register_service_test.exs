defmodule NacApp.CongrgationRegisterServiceTest do
  use NacApp.DataCase

  alias NacApp.CongrgationRegisterService

  describe "congrgationregisters" do
    alias NacApp.CongrgationRegisterService.CongrgationRegister

    import NacApp.ApostleSubdistrictServiceFixtures
    import NacApp.ApostleareaFixtures
    import NacApp.ApostledistrictServiceFixtures
    import NacApp.CongregationServiceFixtures
    import NacApp.CongrgationRegisterServiceFixtures

    @invalid_attrs %{
      status: nil,
      congregation_id: nil,
      first_name: nil,
      last_name: nil,
      mobile_number: nil,
      choir_category: nil,
      choir_group: nil,
      choir_level_id: nil,
      member_number: nil,
      created_by: nil,
      updated_by: nil
    }

    test "list_congrgationregisters/0 returns all congrgationregisters" do
      congrgation_register = congrgation_register_fixture()
      assert CongrgationRegisterService.list_congrgationregisters() == [congrgation_register]
    end

    test "membership_counts_by_location/1 groups members by the selected hierarchy level" do
      area = apostleareas_fixture(apostlearea_name: "Copperbelt Area", status: "A")

      district =
        apostle_district_fixture(
          apostlearea_id: area.id,
          apostledistrict_name: "Ndola District",
          status: "A"
        )

      subdistrict =
        apostle_sub_district_fixture(
          district_id: district.id,
          subdistrict_name: "Ndola",
          status: "A"
        )

      congregation =
        congregation_fixture(
          subdistrict_id: subdistrict.id,
          congrgation_name: "Central Congregation",
          status: "A"
        )

      congrgation_register_fixture(congregation_id: congregation.id, status: "A")
      congrgation_register_fixture(congregation_id: congregation.id, status: "DEL")

      assert CongrgationRegisterService.membership_counts_by_location("area") == [
               %{id: area.id, name: "Copperbelt Area", count: 1}
             ]

      assert CongrgationRegisterService.membership_counts_by_location("district") == [
               %{id: district.id, name: "Ndola District", count: 1}
             ]

      assert CongrgationRegisterService.membership_counts_by_location("congregation") == [
               %{id: congregation.id, name: "Central Congregation", count: 1}
             ]
    end

    test "get_congrgation_register!/1 returns the congrgation_register with given id" do
      congrgation_register = congrgation_register_fixture()

      assert CongrgationRegisterService.get_congrgation_register!(congrgation_register.id) ==
               congrgation_register
    end

    test "create_congrgation_register/1 with valid data creates a congrgation_register" do
      valid_attrs = %{
        status: "some status",
        congregation_id: 42,
        first_name: "some first_name",
        last_name: "some last_name",
        mobile_number: "some mobile_number",
        choir_category: "some choir_category",
        choir_group: "some choir_group",
        choir_level_id: 42,
        member_number: "some member_number",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %CongrgationRegister{} = congrgation_register} =
               CongrgationRegisterService.create_congrgation_register(valid_attrs)

      assert congrgation_register.status == "some status"
      assert congrgation_register.congregation_id == 42
      assert congrgation_register.first_name == "some first_name"
      assert congrgation_register.last_name == "some last_name"
      assert congrgation_register.mobile_number == "some mobile_number"
      assert congrgation_register.choir_category == "some choir_category"
      assert congrgation_register.choir_group == "some choir_group"
      assert congrgation_register.choir_level_id == 42
      assert congrgation_register.member_number =~ ~r/^\d{6}$/
      assert congrgation_register.transfer_status == "available"
      assert congrgation_register.created_by == 42
      assert congrgation_register.updated_by == 42
    end

    test "create_congrgation_register/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} =
               CongrgationRegisterService.create_congrgation_register(@invalid_attrs)
    end

    test "member number requires exactly six digits" do
      valid_changeset =
        CongrgationRegister.changeset(%CongrgationRegister{}, %{member_number: "123456"})

      short_changeset =
        CongrgationRegister.changeset(%CongrgationRegister{}, %{member_number: "12345"})

      long_changeset =
        CongrgationRegister.changeset(%CongrgationRegister{}, %{member_number: "1234567"})

      refute Keyword.has_key?(valid_changeset.errors, :member_number)

      assert {"should be %{count} character(s)", _} = short_changeset.errors[:member_number]
      assert {"should be %{count} character(s)", _} = long_changeset.errors[:member_number]
    end

    test "update_congrgation_register/2 with valid data updates the congrgation_register" do
      congrgation_register = congrgation_register_fixture()
      member_number = congrgation_register.member_number

      update_attrs = %{
        status: "some updated status",
        congregation_id: 43,
        first_name: "some updated first_name",
        last_name: "some updated last_name",
        mobile_number: "some updated mobile_number",
        choir_category: "some updated choir_category",
        choir_group: "some updated choir_group",
        choir_level_id: 43,
        member_number: "some updated member_number",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %CongrgationRegister{} = congrgation_register} =
               CongrgationRegisterService.update_congrgation_register(
                 congrgation_register,
                 update_attrs
               )

      assert congrgation_register.status == "some updated status"
      assert congrgation_register.congregation_id == 43
      assert congrgation_register.first_name == "some updated first_name"
      assert congrgation_register.last_name == "some updated last_name"
      assert congrgation_register.mobile_number == "some updated mobile_number"
      assert congrgation_register.choir_category == "some updated choir_category"
      assert congrgation_register.choir_group == "some updated choir_group"
      assert congrgation_register.choir_level_id == 43
      assert congrgation_register.member_number == member_number
      assert congrgation_register.created_by == 43
      assert congrgation_register.updated_by == 43
    end

    test "update_congrgation_register/2 with invalid data returns error changeset" do
      congrgation_register = congrgation_register_fixture()

      assert {:error, %Ecto.Changeset{}} =
               CongrgationRegisterService.update_congrgation_register(
                 congrgation_register,
                 @invalid_attrs
               )

      assert congrgation_register ==
               CongrgationRegisterService.get_congrgation_register!(congrgation_register.id)
    end

    test "delete_congrgation_register/1 deletes the congrgation_register" do
      congrgation_register = congrgation_register_fixture()

      assert {:ok, %CongrgationRegister{}} =
               CongrgationRegisterService.delete_congrgation_register(congrgation_register)

      assert_raise Ecto.NoResultsError, fn ->
        CongrgationRegisterService.get_congrgation_register!(congrgation_register.id)
      end
    end

    test "change_congrgation_register/1 returns a congrgation_register changeset" do
      congrgation_register = congrgation_register_fixture()

      assert %Ecto.Changeset{} =
               CongrgationRegisterService.change_congrgation_register(congrgation_register)
    end
  end
end
