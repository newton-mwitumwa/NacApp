defmodule NacApp.Repo.Migrations.CreateDownloadedPdfReports do
  use Ecto.Migration

  def change do
    create table(:downloaded_pdf_reports) do
      add :downloaded_by_id, :integer, null: false
      add :downloaded_by_name, :string, null: false
      add :pdf_report, :string, null: false
      add :report_path, :string, null: false
      add :date_downloaded, :utc_datetime, null: false

      timestamps(type: :utc_datetime)
    end

    create index(:downloaded_pdf_reports, [:downloaded_by_id])
    create index(:downloaded_pdf_reports, [:date_downloaded])
  end
end
