defmodule NacApp.AudioMusicService.AudioMusic do
  use Ecto.Schema
  import Ecto.Changeset

  schema "audio_musics" do
    field :category_type_id, :integer
    field :pdf_file, :string
    field :audio_file, :string
    field :video_file, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(audio_music, attrs) do
    audio_music
    |> cast(attrs, [
      :category_type_id,
      :pdf_file,
      :audio_file,
      :video_file,
      :created_by,
      :updated_by,
      :status
    ])
    |> validate_required([
      :category_type_id,
      :audio_file,
      :created_by,
      :updated_by,
      :status
    ])
  end
end
