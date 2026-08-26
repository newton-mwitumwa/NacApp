defmodule NacApp.AudioClassGroupService.AudioClassGroup do
  use Ecto.Schema
  import Ecto.Changeset

  schema "audio_class_groups" do
    field :category_type, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(audio_class_group, attrs) do
    audio_class_group
    |> cast(attrs, [:category_type, :created_by, :updated_by, :status])
    |> validate_required([:category_type, :created_by, :updated_by, :status])
  end
end
