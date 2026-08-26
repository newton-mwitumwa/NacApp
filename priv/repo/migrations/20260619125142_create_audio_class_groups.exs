defmodule NacApp.Repo.Migrations.CreateAudioClassGroups do
  use Ecto.Migration

  def change do
    create table(:audio_class_groups) do
      add :category_type, :string
      add :created_by, :integer
      add :updated_by, :integer
      add :status, :string

      timestamps(type: :utc_datetime)
    end

    create index(:audio_class_groups, [:status])
  end
end
