defmodule NacApp.HistoryServiceTest do
  use NacApp.DataCase

  alias NacApp.HistoryService

  test "active history entries are returned in display order" do
    {:ok, later} =
      HistoryService.create_history_entry(%{
        year_label: "Later",
        description: "Later milestone",
        display_order: 2,
        status: "A"
      })

    {:ok, earlier} =
      HistoryService.create_history_entry(%{
        year_label: "Earlier",
        description: "Earlier milestone",
        display_order: 1,
        status: "A"
      })

    {:ok, _inactive} =
      HistoryService.create_history_entry(%{
        year_label: "Hidden",
        description: "Hidden milestone",
        display_order: 0,
        status: "D"
      })

    created_entries =
      HistoryService.list_active_history_entries()
      |> Enum.filter(&(&1.id in [earlier.id, later.id]))

    assert created_entries == [earlier, later]
  end
end
