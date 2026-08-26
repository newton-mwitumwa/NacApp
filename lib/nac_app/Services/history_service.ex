defmodule NacApp.HistoryService do
  import Ecto.Query, warn: false

  alias NacApp.HistoryService.HistoryEntry
  alias NacApp.LogsService
  alias NacApp.Repo

  def list_history_entries do
    HistoryEntry
    |> order_by([entry], asc: entry.display_order, asc: entry.id)
    |> Repo.all()
  end

  def list_active_history_entries do
    HistoryEntry
    |> where([entry], entry.status == "A")
    |> order_by([entry], asc: entry.display_order, asc: entry.id)
    |> Repo.all()
  end

  def get_history_entry!(id), do: Repo.get!(HistoryEntry, id)

  def create_history_entry(attrs) do
    %HistoryEntry{}
    |> HistoryEntry.changeset(attrs)
    |> Repo.insert()
    |> LogsService.record_result("create_history_entry", attrs)
  end

  def update_history_entry(%HistoryEntry{} = entry, attrs) do
    entry
    |> HistoryEntry.changeset(attrs)
    |> Repo.update()
    |> LogsService.record_result("update_history_entry", attrs)
  end

  def delete_history_entry(%HistoryEntry{} = entry) do
    entry
    |> Repo.delete()
    |> LogsService.record_result("delete_history_entry", entry)
  end

  def change_history_entry(%HistoryEntry{} = entry, attrs \\ %{}) do
    HistoryEntry.changeset(entry, attrs)
  end
end
