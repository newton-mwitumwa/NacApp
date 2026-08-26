defmodule NacApp.TicketAllocationService.TicketAllocation do
  use Ecto.Schema
  import Ecto.Changeset

  schema "ticketallocation" do
    field :class_id, :integer
    field :receipt_number, :string
    field :first_name, :string
    field :last_name, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(ticket_allocation, attrs) do
    ticket_allocation
    |> cast(attrs, [
      :class_id,
      :receipt_number,
      :first_name,
      :last_name,
      :created_by,
      :updated_by,
      :status
    ])
    |> validate_required([
      :class_id,
      :receipt_number,
      :first_name,
      :last_name,
      :created_by,
      :updated_by,
      :status
    ])
  end
end
