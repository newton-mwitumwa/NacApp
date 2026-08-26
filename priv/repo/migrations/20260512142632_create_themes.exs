defmodule NacApp.Repo.Migrations.CreateThemes do
  use Ecto.Migration

  def change do
    create table(:themes) do
      add :bible_verse, :string
      add :bible_word, :string
      add :theme, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
