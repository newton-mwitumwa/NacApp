defmodule NacApp.DownloadedPdfReportService.DownloadedPdfReport do
  use Ecto.Schema
  import Ecto.Changeset

  schema "downloaded_pdf_reports" do
    field :downloaded_by_id, :integer
    field :downloaded_by_name, :string
    field :pdf_report, :string
    field :report_path, :string
    field :date_downloaded, :utc_datetime

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(downloaded_pdf_report, attrs) do
    downloaded_pdf_report
    |> cast(attrs, [
      :downloaded_by_id,
      :downloaded_by_name,
      :pdf_report,
      :report_path,
      :date_downloaded
    ])
    |> validate_required([
      :downloaded_by_id,
      :downloaded_by_name,
      :pdf_report,
      :report_path,
      :date_downloaded
    ])
  end
end
