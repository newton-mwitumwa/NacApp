defmodule NacApp.HistoryService.HistoryEntry do
  use Ecto.Schema
  import Ecto.Changeset

  schema "history_entries" do
    field :year_label, :string
    field :description, :string
    field :display_order, :integer, default: 0
    field :status, :string, default: "A"
    field :created_by, :integer
    field :updated_by, :integer

    timestamps(type: :utc_datetime)
  end

  def changeset(history_entry, attrs) do
    history_entry
    |> cast(attrs, [
      :year_label,
      :description,
      :display_order,
      :status,
      :created_by,
      :updated_by
    ])
    |> validate_required([:year_label, :description, :display_order, :status])
    |> validate_number(:display_order, greater_than_or_equal_to: 0)
  end
end
