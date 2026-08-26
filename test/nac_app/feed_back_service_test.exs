defmodule NacApp.FeedBackServiceTest do
  use NacApp.DataCase

  alias NacApp.FeedBackService

  describe "feedback" do
    alias NacApp.FeedBackService.FeedBack

    import NacApp.FeedBackServiceFixtures

    @invalid_attrs %{
      message: nil,
      status: nil,
      reporter_name: nil,
      reporter_email: nil,
      protection_value: nil,
      isagree: nil,
      created_by: nil,
      updated_by: nil
    }

    test "list_feedback/0 returns all feedback" do
      feed_back = feed_back_fixture()
      assert FeedBackService.list_feedback() == [feed_back]
    end

    test "get_feed_back!/1 returns the feed_back with given id" do
      feed_back = feed_back_fixture()
      assert FeedBackService.get_feed_back!(feed_back.id) == feed_back
    end

    test "create_feed_back/1 with valid data creates a feed_back" do
      valid_attrs = %{
        message: "some message",
        status: "some status",
        reporter_name: "some reporter_name",
        reporter_email: "some reporter_email",
        protection_value: "some protection_value",
        isagree: true,
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %FeedBack{} = feed_back} = FeedBackService.create_feed_back(valid_attrs)
      assert feed_back.message == "some message"
      assert feed_back.status == "some status"
      assert feed_back.reporter_name == "some reporter_name"
      assert feed_back.reporter_email == "some reporter_email"
      assert feed_back.protection_value == "some protection_value"
      assert feed_back.isagree == true
      assert feed_back.created_by == 42
      assert feed_back.updated_by == 42
    end

    test "create_feed_back/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = FeedBackService.create_feed_back(@invalid_attrs)
    end

    test "update_feed_back/2 with valid data updates the feed_back" do
      feed_back = feed_back_fixture()

      update_attrs = %{
        message: "some updated message",
        status: "some updated status",
        reporter_name: "some updated reporter_name",
        reporter_email: "some updated reporter_email",
        protection_value: "some updated protection_value",
        isagree: false,
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %FeedBack{} = feed_back} =
               FeedBackService.update_feed_back(feed_back, update_attrs)

      assert feed_back.message == "some updated message"
      assert feed_back.status == "some updated status"
      assert feed_back.reporter_name == "some updated reporter_name"
      assert feed_back.reporter_email == "some updated reporter_email"
      assert feed_back.protection_value == "some updated protection_value"
      assert feed_back.isagree == false
      assert feed_back.created_by == 43
      assert feed_back.updated_by == 43
    end

    test "update_feed_back/2 with invalid data returns error changeset" do
      feed_back = feed_back_fixture()

      assert {:error, %Ecto.Changeset{}} =
               FeedBackService.update_feed_back(feed_back, @invalid_attrs)

      assert feed_back == FeedBackService.get_feed_back!(feed_back.id)
    end

    test "delete_feed_back/1 deletes the feed_back" do
      feed_back = feed_back_fixture()
      assert {:ok, %FeedBack{}} = FeedBackService.delete_feed_back(feed_back)
      assert_raise Ecto.NoResultsError, fn -> FeedBackService.get_feed_back!(feed_back.id) end
    end

    test "change_feed_back/1 returns a feed_back changeset" do
      feed_back = feed_back_fixture()
      assert %Ecto.Changeset{} = FeedBackService.change_feed_back(feed_back)
    end
  end
end
