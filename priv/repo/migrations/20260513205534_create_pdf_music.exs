defmodule NacApp.Repo.Migrations.CreatePdfMusic do
  use Ecto.Migration

  def change do
    alter table(:pdfmusics) do
      modify :province, :string, null: false
      modify :pdf_music_copy, :string, null: false
      modify :hymn_title, :string, null: false
      modify :rejection_reason, :string
      modify :created_by, :integer, null: false
      modify :updated_by, :integer
      modify :status, :string, null: false, default: "rejected"
    end

    create index(:pdfmusics, [:status])
    create index(:pdfmusics, [:hymn_title])

    create constraint(:pdfmusics, :pdfmusics_status_check,
             check: "status IN ('approved', 'rejected')"
           )
  end
end
