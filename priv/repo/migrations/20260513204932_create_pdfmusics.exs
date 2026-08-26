defmodule NacApp.Repo.Migrations.CreatePdfmusics do
  use Ecto.Migration

  def change do
    create table(:pdfmusics) do
      add :province, :string
      add :pdf_music_copy, :string
      add :hymn_title, :string
      add :rejection_reason, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end
  end
end
