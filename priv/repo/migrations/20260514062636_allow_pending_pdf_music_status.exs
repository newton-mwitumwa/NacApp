defmodule NacApp.Repo.Migrations.AllowPendingPdfMusicStatus do
  use Ecto.Migration

  def up do
    drop constraint(:pdfmusics, :pdfmusics_status_check)

    execute "UPDATE pdfmusics SET status = 'pending' WHERE status IS NULL"

    alter table(:pdfmusics) do
      modify :status, :string, null: false, default: "pending"
    end

    create constraint(:pdfmusics, :pdfmusics_status_check,
             check: "status IN ('pending', 'approved', 'rejected')"
           )
  end

  def down do
    execute "UPDATE pdfmusics SET status = 'rejected' WHERE status = 'pending'"

    drop constraint(:pdfmusics, :pdfmusics_status_check)

    alter table(:pdfmusics) do
      modify :status, :string, null: false, default: "rejected"
    end

    create constraint(:pdfmusics, :pdfmusics_status_check,
             check: "status IN ('approved', 'rejected')"
           )
  end
end
