defmodule NacApp.UserTest do
  use NacApp.DataCase

  alias NacApp.LogsService
  alias NacApp.User

  describe "user" do
    alias NacApp.User.Users

    import NacApp.UserFixtures

    @invalid_attrs %{
      status: nil,
      password: nil,
      first_name: nil,
      second_name: nil,
      role_name: nil,
      login_attempts: nil,
      role_id: nil,
      phone_number: nil,
      email: nil,
      created_by: nil,
      updated_by: nil,
      ministerial_position: nil,
      church_district: nil,
      church_area: nil,
      church_sub_district: nil,
      congregation: nil
    }

    test "list_user/0 returns all user" do
      users = users_fixture()
      assert User.list_user() == [users]
    end

    test "get_users!/1 returns the users with given id" do
      users = users_fixture()
      assert User.get_users!(users.id) == users
    end

    test "create_users/1 with valid data creates a users" do
      valid_attrs = %{
        status: "D",
        password: "Some@123",
        first_name: "some first_name",
        second_name: "some second_name",
        role_name: "some role_name",
        login_attempts: 42,
        role_id: 42,
        phone_number: 42,
        email: "some email",
        created_by: 42,
        updated_by: 42,
        ministerial_position: 42,
        church_district: 42,
        church_area: 42,
        church_sub_district: 42,
        congregation: 42
      }

      assert {:ok, %Users{} = users} = User.create_users(valid_attrs)
      assert users.status == "D"
      assert users.password != "Some@123"
      assert Users.valid_password?(users, "Some@123")
      assert users.first_name == "some first_name"
      assert users.second_name == "some second_name"
      assert users.role_name == "some role_name"
      assert users.login_attempts == 42
      assert users.role_id == 42
      assert users.phone_number == 42
      assert users.email == "some email"
      assert users.created_by == 42
      assert users.updated_by == 42
      assert users.ministerial_position == 42
      assert users.church_district == 42
      assert users.church_area == 42
      assert users.church_sub_district == 42
      assert users.congregation == 42
    end

    test "create_users/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = User.create_users(@invalid_attrs)
    end

    test "create_users/1 validates password policy" do
      base_attrs = %{
        status: "D",
        password: "Valid@123",
        first_name: "some first_name",
        second_name: "some second_name",
        role_name: "some role_name",
        login_attempts: 42,
        role_id: 42,
        phone_number: 42,
        email: "policy@example.com",
        created_by: 42,
        updated_by: 42,
        ministerial_position: 42,
        church_district: 42,
        church_area: 42,
        church_sub_district: 42,
        congregation: 42
      }

      for password <- ["Short1!", "lowercase@123", "UPPERCASE@123", "NoSymbol123", "NoNumber@"] do
        attrs = %{base_attrs | password: password, email: "#{password}@example.com"}

        assert {:error, changeset} = User.create_users(attrs)
        assert Users.password_policy_message() in errors_on(changeset).password
      end
    end

    test "generate_temporary_password/0 returns a password that meets policy" do
      password = User.generate_temporary_password()

      assert String.length(password) == 12
      assert Users.password_policy_met?(password)
    end

    test "reset_user_password/2 stores a generated temporary password" do
      users = users_fixture(password: "Before@123")

      assert {:ok, %Users{} = updated_users, password} = User.reset_user_password(users.id, 42)
      assert Users.password_policy_met?(password)
      assert updated_users.password != "Before@123"
      assert updated_users.password != password
      assert Users.valid_password?(updated_users, password)
    end

    test "update_users/2 with valid data updates the users" do
      users = users_fixture()

      update_attrs = %{
        status: "D",
        password: "Updated@123",
        first_name: "some updated first_name",
        second_name: "some updated second_name",
        role_name: "some updated role_name",
        login_attempts: 43,
        role_id: 43,
        phone_number: 43,
        email: "some updated email",
        created_by: 43,
        updated_by: 43,
        ministerial_position: 43,
        church_district: 43,
        church_area: 43,
        church_sub_district: 43,
        congregation: 43
      }

      assert {:ok, %Users{} = users} = User.update_users(users, update_attrs)
      assert users.status == "D"
      assert users.password != "Updated@123"
      assert Users.valid_password?(users, "Updated@123")
      assert users.first_name == "some updated first_name"
      assert users.second_name == "some updated second_name"
      assert users.role_name == "some updated role_name"
      assert users.login_attempts == 43
      assert users.role_id == 43
      assert users.phone_number == 43
      assert users.email == "some updated email"
      assert users.created_by == 43
      assert users.updated_by == 43
      assert users.ministerial_position == 43
      assert users.church_district == 43
      assert users.church_area == 43
      assert users.church_sub_district == 43
      assert users.congregation == 43
    end

    test "update_users/2 logs changed user fields with before and after values" do
      users = users_fixture(first_name: "Before", second_name: "Person", status: "D")

      assert {:ok, %Users{}} =
               User.update_users(users, %{
                 "first_name" => "After",
                 "status" => "A",
                 "password" => "Changed@123",
                 "updated_by" => 7
               })

      [log | _] = LogsService.list_logs()

      assert log.activity == "update_users"
      assert log.description =~ "Users ##{users.id}"
      assert log.description =~ "(After Person)"
      assert log.description =~ "First name: Before -> After"
      assert log.description =~ "Status: D -> A"
      assert log.description =~ "Password: changed"
      refute log.description =~ "Changed@123"
    end

    test "update_users/2 with invalid data returns error changeset" do
      users = users_fixture()
      assert {:error, %Ecto.Changeset{}} = User.update_users(users, @invalid_attrs)
      assert users == User.get_users!(users.id)
    end

    test "delete_users/1 deletes the users" do
      users = users_fixture()
      assert {:ok, %Users{}} = User.delete_users(users)
      assert_raise Ecto.NoResultsError, fn -> User.get_users!(users.id) end
    end

    test "change_users/1 returns a users changeset" do
      users = users_fixture()
      assert %Ecto.Changeset{} = User.change_users(users)
    end
  end
end
