defmodule NacApp.FeedBackService.FeedBack do
  use Ecto.Schema
  import Ecto.Changeset

  schema "feedback" do
    field :reporter_name, :string
    field :reporter_email, :string
    field :protection_value, :string
    field :message, :string
    field :isagree, :boolean, default: false
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(feed_back, attrs) do
    feed_back
    |> cast(attrs, [
      :reporter_name,
      :reporter_email,
      :protection_value,
      :message,
      :isagree,
      :created_by,
      :updated_by,
      :status
    ])
    |> validate_required([
      :reporter_name,
      :reporter_email,
      :protection_value,
      :message,
      :isagree,
      :created_by,
      :updated_by,
      :status
    ])
  end
end
