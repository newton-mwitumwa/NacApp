defmodule NacApp.Repo.Migrations.CreateUser do
  use Ecto.Migration

  def change do
    create table(:user) do
      add :first_name, :string
      add :second_name, :string
      add :role_name, :string
      add :login_attempts, :integer
      add :password, :string
      add :role_id, :integer
      add :phone_number, :integer
      add :email, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :ministerial_position, :integer
      add :church_district, :integer
      add :church_area, :integer
      add :church_sub_district, :integer
      add :congregation, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:user, [:email])
  end
end
