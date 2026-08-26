defmodule NacApp.AnnouncementsServiceTest do
  use NacApp.DataCase

  alias NacApp.AnnouncementsService

  describe "announcements" do
    alias NacApp.AnnouncementsService.Announcement

    import NacApp.AnnouncementsServiceFixtures

    @invalid_attrs %{
      status: nil,
      description: nil,
      announcement: nil,
      announcement_type: nil,
      duration: nil,
      date_and_time: nil,
      venue: nil,
      created_by: nil,
      updated_by: nil
    }

    test "list_announcements/0 returns all announcements" do
      announcement = announcement_fixture()
      assert AnnouncementsService.list_announcements() == [announcement]
    end

    test "get_announcement!/1 returns the announcement with given id" do
      announcement = announcement_fixture()
      assert AnnouncementsService.get_announcement!(announcement.id) == announcement
    end

    test "create_announcement/1 with valid data creates a announcement" do
      valid_attrs = %{
        status: "some status",
        description: "some description",
        announcement: "some announcement",
        announcement_type: "some announcement_type",
        duration: "some duration",
        date_and_time: ~N[2026-05-07 14:47:00],
        venue: "some venue",
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %Announcement{} = announcement} =
               AnnouncementsService.create_announcement(valid_attrs)

      assert announcement.status == "some status"
      assert announcement.description == "some description"
      assert announcement.announcement == "some announcement"
      assert announcement.announcement_type == "some announcement_type"
      assert announcement.duration == "some duration"
      assert announcement.date_and_time == ~N[2026-05-07 14:47:00]
      assert announcement.venue == "some venue"
      assert announcement.created_by == 42
      assert announcement.updated_by == 42
    end

    test "create_announcement/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} =
               AnnouncementsService.create_announcement(@invalid_attrs)
    end

    test "update_announcement/2 with valid data updates the announcement" do
      announcement = announcement_fixture()

      update_attrs = %{
        status: "some updated status",
        description: "some updated description",
        announcement: "some updated announcement",
        announcement_type: "some updated announcement_type",
        duration: "some updated duration",
        date_and_time: ~N[2026-05-08 14:47:00],
        venue: "some updated venue",
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %Announcement{} = announcement} =
               AnnouncementsService.update_announcement(announcement, update_attrs)

      assert announcement.status == "some updated status"
      assert announcement.description == "some updated description"
      assert announcement.announcement == "some updated announcement"
      assert announcement.announcement_type == "some updated announcement_type"
      assert announcement.duration == "some updated duration"
      assert announcement.date_and_time == ~N[2026-05-08 14:47:00]
      assert announcement.venue == "some updated venue"
      assert announcement.created_by == 43
      assert announcement.updated_by == 43
    end

    test "update_announcement/2 with invalid data returns error changeset" do
      announcement = announcement_fixture()

      assert {:error, %Ecto.Changeset{}} =
               AnnouncementsService.update_announcement(announcement, @invalid_attrs)

      assert announcement == AnnouncementsService.get_announcement!(announcement.id)
    end

    test "delete_announcement/1 deletes the announcement" do
      announcement = announcement_fixture()
      assert {:ok, %Announcement{}} = AnnouncementsService.delete_announcement(announcement)

      assert_raise Ecto.NoResultsError, fn ->
        AnnouncementsService.get_announcement!(announcement.id)
      end
    end

    test "change_announcement/1 returns a announcement changeset" do
      announcement = announcement_fixture()
      assert %Ecto.Changeset{} = AnnouncementsService.change_announcement(announcement)
    end
  end
end
