defmodule NacApp.ThemeService.Theme do
  use Ecto.Schema
  import Ecto.Changeset

  schema "themes" do
    field :bible_verse, :string
    field :bible_word, :string
    field :theme, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(theme, attrs) do
    theme
    |> cast(attrs, [:bible_verse, :bible_word, :theme, :created_by, :updated_by, :status])
    |> validate_required([:bible_verse, :bible_word, :theme, :created_by, :updated_by, :status])
  end
end
