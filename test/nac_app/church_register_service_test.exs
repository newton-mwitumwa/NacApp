defmodule NacApp.ChurchRegisterServiceTest do
  use NacApp.DataCase

  alias NacApp.ChurchRegisterService

  describe "churchregisters" do
    alias NacApp.ChurchRegisterService.ChurchRegister

    import NacApp.ChurchRegisterServiceFixtures

    @invalid_attrs %{
      status: nil,
      apostle_area_id: nil,
      apostle_district_id: nil,
      congregation_id: nil,
      first_name: nil,
      last_name: nil,
      date_of_baptism: nil,
      baptised_by: nil,
      holy_sealing_date: nil,
      sealed_by: nil,
      date_of_birth: nil,
      member_number: nil,
      created_by: nil,
      updated_by: nil
    }

    test "list_churchregisters/0 returns all churchregisters" do
      church_register = church_register_fixture()
      assert ChurchRegisterService.list_churchregisters() == [church_register]
    end

    test "get_church_register!/1 returns the church_register with given id" do
      church_register = church_register_fixture()
      assert ChurchRegisterService.get_church_register!(church_register.id) == church_register
    end

    test "create_church_register/1 with valid data creates a church_register" do
      valid_attrs = %{
        status: "some status",
        apostle_area_id: 42,
        apostle_district_id: 42,
        congregation_id: 42,
        first_name: "some first_name",
        last_name: "some last_name",
        date_of_baptism: ~D[2026-05-06],
        baptised_by: "some baptised_by",
        holy_sealing_date: ~D[2026-05-06],
        sealed_by: "some sealed_by",
        date_of_birth: ~D[2026-05-06],
        member_number: "some member_number",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %ChurchRegister{} = church_register} =
               ChurchRegisterService.create_church_register(valid_attrs)

      assert church_register.status == "some status"
      assert church_register.apostle_area_id == 42
      assert church_register.apostle_district_id == 42
      assert church_register.congregation_id == 42
      assert church_register.first_name == "some first_name"
      assert church_register.last_name == "some last_name"
      assert church_register.date_of_baptism == ~D[2026-05-06]
      assert church_register.baptised_by == "some baptised_by"
      assert church_register.holy_sealing_date == ~D[2026-05-06]
      assert church_register.sealed_by == "some sealed_by"
      assert church_register.date_of_birth == ~D[2026-05-06]
      assert church_register.member_number =~ ~r/^\d{6}$/
      assert church_register.created_by == 42
      assert church_register.updated_by == 42
      assert church_register.transfer_status == "available"
    end

    test "create_church_register/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} =
               ChurchRegisterService.create_church_register(@invalid_attrs)
    end

    test "member number requires exactly six digits" do
      valid_changeset = ChurchRegister.changeset(%ChurchRegister{}, %{member_number: "123456"})
      short_changeset = ChurchRegister.changeset(%ChurchRegister{}, %{member_number: "12345"})
      long_changeset = ChurchRegister.changeset(%ChurchRegister{}, %{member_number: "1234567"})

      refute Keyword.has_key?(valid_changeset.errors, :member_number)

      assert {"should be %{count} character(s)", _} = short_changeset.errors[:member_number]
      assert {"should be %{count} character(s)", _} = long_changeset.errors[:member_number]
    end

    test "update_church_register/2 with valid data updates the church_register" do
      church_register = church_register_fixture()
      member_number = church_register.member_number

      update_attrs = %{
        status: "some updated status",
        apostle_area_id: 43,
        apostle_district_id: 43,
        congregation_id: 43,
        first_name: "some updated first_name",
        last_name: "some updated last_name",
        date_of_baptism: ~D[2026-05-07],
        baptised_by: "some updated baptised_by",
        holy_sealing_date: ~D[2026-05-07],
        sealed_by: "some updated sealed_by",
        date_of_birth: ~D[2026-05-07],
        member_number: "some updated member_number",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %ChurchRegister{} = church_register} =
               ChurchRegisterService.update_church_register(church_register, update_attrs)

      assert church_register.status == "some updated status"
      assert church_register.apostle_area_id == 43
      assert church_register.apostle_district_id == 43
      assert church_register.congregation_id == 43
      assert church_register.first_name == "some updated first_name"
      assert church_register.last_name == "some updated last_name"
      assert church_register.date_of_baptism == ~D[2026-05-07]
      assert church_register.baptised_by == "some updated baptised_by"
      assert church_register.holy_sealing_date == ~D[2026-05-07]
      assert church_register.sealed_by == "some updated sealed_by"
      assert church_register.date_of_birth == ~D[2026-05-07]
      assert church_register.member_number == member_number
      assert church_register.created_by == 43
      assert church_register.updated_by == 43
    end

    test "update_church_register/2 with invalid data returns error changeset" do
      church_register = church_register_fixture()

      assert {:error, %Ecto.Changeset{}} =
               ChurchRegisterService.update_church_register(church_register, @invalid_attrs)

      assert church_register == ChurchRegisterService.get_church_register!(church_register.id)
    end

    test "delete_church_register/1 deletes the church_register" do
      church_register = church_register_fixture()

      assert {:ok, %ChurchRegister{}} =
               ChurchRegisterService.delete_church_register(church_register)

      assert_raise Ecto.NoResultsError, fn ->
        ChurchRegisterService.get_church_register!(church_register.id)
      end
    end

    test "change_church_register/1 returns a church_register changeset" do
      church_register = church_register_fixture()
      assert %Ecto.Changeset{} = ChurchRegisterService.change_church_register(church_register)
    end
  end
end
