defmodule NacApp.Repo.Migrations.CreateHistoryEntries do
  use Ecto.Migration

  def up do
    create table(:history_entries) do
      add :year_label, :string, null: false
      add :description, :text, null: false
      add :display_order, :integer, null: false, default: 0
      add :status, :string, null: false, default: "A"
      add :created_by, :integer
      add :updated_by, :integer

      timestamps(type: :utc_datetime)
    end

    create index(:history_entries, [:status, :display_order])

    execute """
    INSERT INTO history_entries
      (year_label, description, display_order, status, inserted_at, updated_at)
    VALUES
      ('1830s', 'At international level, believers prayed for the restoration of apostolic ministry, spiritual gifts, and the full activity of the Holy Spirit.', 1, 'A', SYSUTCDATETIME(), SYSUTCDATETIME()),
      ('1901-1929', 'George Henwood Mkandawire was born in Nyasaland, later moved from South Africa to Livingstone, and helped establish the first congregation at Maramba. The church was officially recognized in Northern Rhodesia in 1929.', 2, 'A', SYSUTCDATETIME(), SYSUTCDATETIME()),
      ('1932-1957', 'Apostle services, sealing work, congregation building, and early leadership appointments strengthened the work in Northern Rhodesia, Nyasaland, and Rhodesia.', 3, 'A', SYSUTCDATETIME(), SYSUTCDATETIME()),
      ('1965-1989', 'Chief Apostle visits, the development of youth and choir work, new apostle ordinations, and major growth marked the church''s expansion in Zambia and Malawi.', 4, 'A', SYSUTCDATETIME(), SYSUTCDATETIME()),
      ('1990-2007', 'The church crossed one million members in Zambia, dedicated central churches, ordained further apostles and bishops, and launched the Zambia administration website.', 5, 'A', SYSUTCDATETIME(), SYSUTCDATETIME()),
      ('2008-2026', 'Recent years include Chief Apostle visits, retirements and ordinations, the 90th anniversary in Zambia, youth festivals, and continued pastoral development across Zambia, Malawi, and Zimbabwe.', 6, 'A', SYSUTCDATETIME(), SYSUTCDATETIME())
    """
  end

  def down do
    drop table(:history_entries)
  end
end
