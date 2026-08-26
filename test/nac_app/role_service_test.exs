defmodule NacApp.RoleServiceTest do
  use NacApp.DataCase

  alias NacApp.RoleService

  describe "roles" do
    alias NacApp.RoleService.Role

    import NacApp.RoleServiceFixtures

    @invalid_attrs %{
      status: nil,
      rights: nil,
      role: nil,
      is_stuff: nil,
      role_name: nil,
      created_by: nil,
      updated_by: nil
    }

    test "list_roles/0 returns all roles" do
      role = role_fixture()
      assert RoleService.list_roles() == [role]
    end

    test "get_role!/1 returns the role with given id" do
      role = role_fixture()
      assert RoleService.get_role!(role.id) == role
    end

    test "create_role/1 with valid data creates a role" do
      valid_attrs = %{
        status: "some status",
        rights: %{},
        role: "some role",
        is_stuff: "some is_stuff",
        role_name: "some role_name",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %Role{} = role} = RoleService.create_role(valid_attrs)
      assert role.status == "some status"
      assert role.rights == %{}
      assert role.role == "some role"
      assert role.is_stuff == "some is_stuff"
      assert role.role_name == "some role_name"
      assert role.created_by == 42
      assert role.updated_by == 42
    end

    test "create_role/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = RoleService.create_role(@invalid_attrs)
    end

    test "update_role/2 with valid data updates the role" do
      role = role_fixture()

      update_attrs = %{
        status: "some updated status",
        rights: %{},
        role: "some updated role",
        is_stuff: "some updated is_stuff",
        role_name: "some updated role_name",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %Role{} = role} = RoleService.update_role(role, update_attrs)
      assert role.status == "some updated status"
      assert role.rights == %{}
      assert role.role == "some updated role"
      assert role.is_stuff == "some updated is_stuff"
      assert role.role_name == "some updated role_name"
      assert role.created_by == 43
      assert role.updated_by == 43
    end

    test "update_role/2 with invalid data returns error changeset" do
      role = role_fixture()
      assert {:error, %Ecto.Changeset{}} = RoleService.update_role(role, @invalid_attrs)
      assert role == RoleService.get_role!(role.id)
    end

    test "delete_role/1 deletes the role" do
      role = role_fixture()
      assert {:ok, %Role{}} = RoleService.delete_role(role)
      assert_raise Ecto.NoResultsError, fn -> RoleService.get_role!(role.id) end
    end

    test "change_role/1 returns a role changeset" do
      role = role_fixture()
      assert %Ecto.Changeset{} = RoleService.change_role(role)
    end
  end

  describe "new managed permissions" do
    import NacApp.RoleServiceFixtures

    test "existing administrator roles receive missing new managed table rights" do
      role = role_fixture(role_name: "Administrator", is_stuff: "true", rights: %{})

      role = NacApp.RoleService.get_role!(role.id)

      for table <- ~w(program_event orchestra_member orchestra_instrument rehearsal_plan),
          action <- ~w(create update view delete) do
        assert role.rights["#{action}_#{table}"] == "true"
      end
    end

    test "existing staff roles remain unchanged until permissions are assigned" do
      role = role_fixture(is_stuff: "false", rights: %{})

      role = NacApp.RoleService.get_role!(role.id)

      refute Map.has_key?(role.rights, "view_program_event")
      refute Map.has_key?(role.rights, "view_orchestra_member")
      refute Map.has_key?(role.rights, "view_orchestra_instrument")
      refute Map.has_key?(role.rights, "view_rehearsal_plan")
    end

    test "explicit program event permissions remain unchanged" do
      role = role_fixture(is_stuff: "true", rights: %{"view_program_event" => "false"})

      role = NacApp.RoleService.get_role!(role.id)

      assert role.rights["view_program_event"] == "false"
    end
  end
end
