defmodule NacApp.Repo.Migrations.CreateAudioMusic do
  use Ecto.Migration

  def change do
    create table(:audio_musics) do
      add :category_type_id, :integer
      add :pdf_file, :string
      add :audio_file, :string
      add :video_file, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end

    create index(:audio_musics, [:category_type_id])
    create index(:audio_musics, [:status])
  end
end
