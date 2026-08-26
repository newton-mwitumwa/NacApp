defmodule NacApp.OrchestraInstrumentService do
  @moduledoc """
  The OrchestraInstrumentService context.
  """

  import Ecto.Query, warn: false

  alias NacApp.Apostlearea
  alias NacApp.ApostledistrictService
  alias NacApp.ApostledistrictService.ApostleDistrict
  alias NacApp.ApostleSubdistrictService.ApostleSubDistrict
  alias NacApp.CongregationService.Congregation
  alias NacApp.LogsService
  alias NacApp.OrchestraInstrumentService.OrchestraInstrument
  alias NacApp.Repo

  def list_orchestra_instruments do
    Repo.all(OrchestraInstrument)
  end

  def instrument_counts_by_location("region") do
    [%{id: "region", name: "Region", count: count_visible_orchestra_instruments()}]
  end

  def instrument_counts_by_location("area") do
    counts =
      OrchestraInstrument
      |> join(:inner, [instrument], congregation in Congregation,
        on: congregation.id == instrument.congregation_id
      )
      |> join(:inner, [_instrument, congregation], subdistrict in ApostleSubDistrict,
        on: subdistrict.id == congregation.subdistrict_id
      )
      |> join(:inner, [_instrument, _congregation, subdistrict], district in ApostleDistrict,
        on: district.id == subdistrict.district_id
      )
      |> visible_instrument_location_counts(:apostlearea_id)

    area_names =
      counts
      |> Enum.map(& &1.id)
      |> Apostlearea.apostlearea_name_map()

    put_location_names(counts, area_names, "Area")
  end

  def instrument_counts_by_location("district") do
    counts =
      OrchestraInstrument
      |> join(:inner, [instrument], congregation in Congregation,
        on: congregation.id == instrument.congregation_id
      )
      |> join(:inner, [_instrument, congregation], subdistrict in ApostleSubDistrict,
        on: subdistrict.id == congregation.subdistrict_id
      )
      |> visible_instrument_location_counts(:district_id)

    district_names =
      counts
      |> Enum.map(& &1.id)
      |> ApostledistrictService.apostledistrict_name_map()

    put_location_names(counts, district_names, "District")
  end

  def instrument_counts_by_location(_level), do: instrument_counts_by_location("area")

  def count_visible_orchestra_instruments do
    OrchestraInstrument
    |> where([instrument], instrument.status not in ["DEL", "deleted", "Deleted"])
    |> Repo.aggregate(:count, :id)
  end

  def get_orchestra_instrument!(id), do: Repo.get!(OrchestraInstrument, id)

  def create_orchestra_instrument(attrs) do
    %OrchestraInstrument{}
    |> OrchestraInstrument.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_orchestra_instrument", attrs)
  end

  def update_orchestra_instrument(%OrchestraInstrument{} = orchestra_instrument, attrs) do
    orchestra_instrument
    |> OrchestraInstrument.changeset(attrs)
    |> Repo.update()
    |> log_result("update_orchestra_instrument", attrs)
  end

  def activate_orchestra_instrument(id, user_id) do
    id
    |> get_orchestra_instrument!()
    |> update_orchestra_instrument(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_orchestra_instrument(id, user_id) do
    id
    |> get_orchestra_instrument!()
    |> update_orchestra_instrument(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_orchestra_instrument(id, user_id) do
    id
    |> get_orchestra_instrument!()
    |> update_orchestra_instrument(%{"status" => "DEL", "updated_by" => user_id})
  end

  def return_orchestra_instrument(id, user_id) do
    id
    |> get_orchestra_instrument!()
    |> update_orchestra_instrument(%{"given_to" => "Available", "updated_by" => user_id})
  end

  def assign_instrument_to_member(instrument_name, man_number, user_id) do
    normalized_name = instrument_name |> to_string() |> String.trim()
    normalized_man_number = man_number |> to_string() |> String.trim()

    if normalized_name == "" or normalized_man_number == "" do
      :ok
    else
      OrchestraInstrument
      |> where([instrument], instrument.status != "DEL")
      |> Repo.all()
      |> Enum.find(&instrument_matches?(&1, normalized_name))
      |> case do
        nil ->
          :ok

        instrument ->
          update_orchestra_instrument(instrument, %{
            "given_to" => normalized_man_number,
            "updated_by" => user_id
          })

          :ok
      end
    end
  end

  def instrument_available_for_member?(instrument_name, man_number) do
    normalized_name = instrument_name |> to_string() |> String.trim()
    normalized_man_number = man_number |> to_string() |> String.trim()

    if normalized_name == "" or normalize(normalized_name) == "returned" do
      true
    else
      OrchestraInstrument
      |> where([instrument], instrument.status != "DEL")
      |> Repo.all()
      |> Enum.find(&instrument_matches?(&1, normalized_name))
      |> case do
        nil ->
          true

        instrument ->
          instrument_available?(instrument.given_to, normalized_man_number)
      end
    end
  end

  def change_orchestra_instrument(%OrchestraInstrument{} = orchestra_instrument, attrs \\ %{}) do
    OrchestraInstrument.changeset(orchestra_instrument, attrs)
  end

  defp visible_instrument_location_counts(query, location_field) do
    query
    |> where(
      [instrument, ..., location],
      instrument.status not in ["DEL", "deleted", "Deleted"] and
        location.status not in ["DEL", "deleted", "Deleted"] and
        not is_nil(field(location, ^location_field))
    )
    |> group_by([_instrument, ..., location], field(location, ^location_field))
    |> order_by([instrument, ..., location],
      desc: count(instrument.id),
      asc: field(location, ^location_field)
    )
    |> select([instrument, ..., location], %{
      id: field(location, ^location_field),
      count: count(instrument.id)
    })
    |> Repo.all()
  end

  defp put_location_names(counts, names, fallback_prefix) do
    Enum.map(counts, fn count ->
      Map.put(count, :name, Map.get(names, count.id, "#{fallback_prefix} #{count.id}"))
    end)
  end

  defp normalize(value), do: value |> to_string() |> String.trim() |> String.downcase()

  defp instrument_matches?(instrument, value) do
    normalized_value = normalize(value)

    normalize(instrument.instrument_name) == normalized_value or
      normalize(instrument_label(instrument)) == normalized_value
  end

  defp instrument_label(instrument) do
    [instrument.instrument_name, instrument.asset_tag]
    |> Enum.reject(&(to_string(&1) |> String.trim() == ""))
    |> Enum.join(" - ")
  end

  defp instrument_available?(given_to, man_number) do
    normalized_given_to = normalize(given_to)
    normalized_man_number = normalize(man_number)

    normalized_given_to in ["", "available", "returned"] or
      normalized_given_to == normalized_man_number
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
