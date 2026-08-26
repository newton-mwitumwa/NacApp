defmodule NacApp.Repo.Migrations.ReplaceRejectedPdfMusicStatusWithReferred do
  use Ecto.Migration

  def up do
    drop constraint(:pdfmusics, :pdfmusics_status_check)

    execute "UPDATE pdfmusics SET status = 'referred' WHERE status = 'rejected'"

    create constraint(:pdfmusics, :pdfmusics_status_check,
             check: "status IN ('pending', 'approved', 'referred')"
           )
  end

  def down do
    drop constraint(:pdfmusics, :pdfmusics_status_check)

    execute "UPDATE pdfmusics SET status = 'rejected' WHERE status = 'referred'"

    create constraint(:pdfmusics, :pdfmusics_status_check,
             check: "status IN ('pending', 'approved', 'rejected')"
           )
  end
end
