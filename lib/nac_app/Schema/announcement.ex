defmodule NacApp.AnnouncementsService.Announcement do
  use Ecto.Schema
  import Ecto.Changeset

  schema "announcements" do
    field :announcement, :string
    field :announcement_type, :string
    field :duration, :string
    field :date_and_time, :naive_datetime
    field :venue, :string
    field :description, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(announcement, attrs) do
    announcement
    |> cast(attrs, [
      :announcement,
      :announcement_type,
      :duration,
      :date_and_time,
      :venue,
      :description,
      :created_by,
      :updated_by,
      :status
    ])
    |> validate_required([
      :announcement,
      :announcement_type,
      :duration,
      :date_and_time,
      :venue,
      :description,
      :created_by,
      :updated_by,
      :status
    ])
  end
end
