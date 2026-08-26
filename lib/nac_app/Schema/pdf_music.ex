defmodule NacApp.PdfMusicService.PdfMusic do
  use Ecto.Schema
  import Ecto.Changeset

  schema "pdfmusics" do
    field :province, :string
    field :pdf_music_copy, :string
    field :hymn_title, :string
    field :rejection_reason, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string, default: "pending"

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(pdf_music, attrs) do
    pdf_music
    |> cast(attrs, [
      :province,
      :pdf_music_copy,
      :hymn_title,
      :rejection_reason,
      :created_by,
      :updated_by,
      :status
    ])
    |> validate_required([:province, :pdf_music_copy, :hymn_title, :created_by, :status])
    |> validate_inclusion(:status, ["pending", "approved", "referred"])
  end
end
