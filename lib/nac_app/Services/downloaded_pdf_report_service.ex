defmodule NacApp.DownloadedPdfReportService do
  @moduledoc """
  The DownloadedPdfReportService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.DownloadedPdfReportService.DownloadedPdfReport

  def list_downloaded_pdf_reports do
    DownloadedPdfReport
    |> order_by([report], desc: report.date_downloaded, desc: report.id)
    |> Repo.all()
  end

  def create_downloaded_pdf_report(attrs) do
    %DownloadedPdfReport{}
    |> DownloadedPdfReport.changeset(attrs)
    |> Repo.insert()
  end
end
