defmodule NacApp.LogsServiceTest do
  use NacApp.DataCase

  alias NacApp.LogsService

  describe "logs" do
    alias NacApp.LogsService.Log

    import NacApp.LogsServiceFixtures

    @invalid_attrs %{os_type: nil, description: nil, user_id: nil, activity: nil, ip_address: nil}

    test "list_logs/0 returns all logs" do
      log = log_fixture()
      assert LogsService.list_logs() == [log]
    end

    test "get_log!/1 returns the log with given id" do
      log = log_fixture()
      assert LogsService.get_log!(log.id) == log
    end

    test "create_log/1 with valid data creates a log" do
      valid_attrs = %{
        os_type: "some os_type",
        description: "some description",
        user_id: "some user_id",
        activity: "some activity",
        ip_address: "some ip_address"
      }

      assert {:ok, %Log{} = log} = LogsService.create_log(valid_attrs)
      assert log.os_type == "some os_type"
      assert log.description == "some description"
      assert log.user_id == "some user_id"
      assert log.activity == "some activity"
      assert log.ip_address == "some ip_address"
    end

    test "create_log/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = LogsService.create_log(@invalid_attrs)
    end

    test "update_log/2 with valid data updates the log" do
      log = log_fixture()

      update_attrs = %{
        os_type: "some updated os_type",
        description: "some updated description",
        user_id: "some updated user_id",
        activity: "some updated activity",
        ip_address: "some updated ip_address"
      }

      assert {:ok, %Log{} = log} = LogsService.update_log(log, update_attrs)
      assert log.os_type == "some updated os_type"
      assert log.description == "some updated description"
      assert log.user_id == "some updated user_id"
      assert log.activity == "some updated activity"
      assert log.ip_address == "some updated ip_address"
    end

    test "update_log/2 with invalid data returns error changeset" do
      log = log_fixture()
      assert {:error, %Ecto.Changeset{}} = LogsService.update_log(log, @invalid_attrs)
      assert log == LogsService.get_log!(log.id)
    end

    test "delete_log/1 deletes the log" do
      log = log_fixture()
      assert {:ok, %Log{}} = LogsService.delete_log(log)
      assert_raise Ecto.NoResultsError, fn -> LogsService.get_log!(log.id) end
    end

    test "change_log/1 returns a log changeset" do
      log = log_fixture()
      assert %Ecto.Changeset{} = LogsService.change_log(log)
    end

    test "record_result/4 records successful system actions" do
      record = %{id: 12, program_name: "Sunday Service", updated_by: 42}

      assert {:ok, ^record} =
               LogsService.record_result({:ok, record}, "activate_program_event", %{status: "A"})

      [log] = LogsService.list_logs()
      assert log.activity == "activate_program_event"
      assert log.description =~ "Sunday Service"
      assert log.description =~ "status=A"
      assert log.user_id == "42"
    end

    test "record_result/4 does not record failed actions" do
      assert {:error, :failed} =
               LogsService.record_result({:error, :failed}, "update_system_setting", %{})

      assert LogsService.list_logs() == []
    end
  end
end
