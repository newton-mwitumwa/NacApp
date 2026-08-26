defmodule NacApp.TicketClassService.TicketClass do
  use Ecto.Schema
  import Ecto.Changeset

  schema "ticketclasses" do
    field :class_name, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(ticket_class, attrs) do
    ticket_class
    |> cast(attrs, [:class_name, :created_by, :updated_by, :status])
    |> validate_required([:class_name, :created_by, :updated_by, :status])
  end
end
