defmodule NacApp.ChurchRegisterService.ChurchRegister do
  use Ecto.Schema
  import Ecto.Changeset

  schema "churchregisters" do
    field :apostle_area_id, :integer
    field :apostle_district_id, :integer
    field :congregation_id, :integer
    field :first_name, :string
    field :last_name, :string
    field :date_of_baptism, :date
    field :baptised_by, :string
    field :holy_sealing_date, :date
    field :sealed_by, :string
    field :date_of_birth, :date
    field :member_number, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :status, :string
    field :transfer_status, :string, default: "available"

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(church_register, attrs) do
    church_register
    |> cast(attrs, [
      :apostle_area_id,
      :apostle_district_id,
      :congregation_id,
      :first_name,
      :last_name,
      :date_of_baptism,
      :baptised_by,
      :holy_sealing_date,
      :sealed_by,
      :date_of_birth,
      :member_number,
      :created_by,
      :updated_by,
      :status,
      :transfer_status
    ])
    |> validate_required([
      :apostle_area_id,
      :apostle_district_id,
      :congregation_id,
      :first_name,
      :last_name,
      :date_of_baptism,
      :baptised_by,
      :holy_sealing_date,
      :sealed_by,
      :date_of_birth,
      :created_by,
      :updated_by,
      :status
    ])
    |> validate_format(:member_number, ~r/^\d+$/, message: "must contain digits only")
    |> validate_length(:member_number, is: 6)
  end
end
