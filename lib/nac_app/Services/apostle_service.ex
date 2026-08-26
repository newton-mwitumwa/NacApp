defmodule NacApp.ApostleService do
  @moduledoc """
  The ApostleService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.ApostleService.Apostle
  alias NacApp.MinisterService.Minister
  alias NacApp.RandomNumber

  @doc """
  Returns the list of apostles.

  ## Examples

      iex> list_apostles()
      [%Apostle{}, ...]

  """
  def list_apostles do
    Repo.all(Apostle)
  end

  def count_visible_apostles do
    Apostle
    |> where([a], a.status not in ["DEL", "deleted", "Deleted"])
    |> Repo.aggregate(:count, :id)
  end

  def list_dashboard_apostles(limit \\ 3) do
    query = dashboard_apostles_query()

    case limit do
      :all -> query
      limit when is_integer(limit) -> limit(query, ^limit)
      _limit -> query
    end
    |> Repo.all()
  end

  def district_apostle_name do
    apostle_name_by_ministry("%district%apostle%")
  end

  def chief_apostle_name do
    apostle_name_by_ministry("%chief%apostle%")
  end

  defp apostle_name_by_ministry(ministry_pattern) do
    Apostle
    |> join(:inner, [a], m in Minister, on: m.id == a.ministery_id)
    |> where(
      [a, m],
      a.status in ["A", "active", "Active"] and
        m.status in ["A", "active", "Active"] and
        ilike(m.ministry_name, ^ministry_pattern)
    )
    |> order_by([a, _m], desc: a.islead, asc: a.apostle_last_name, asc: a.apostle_first_name)
    |> select([a, _m], {a.apostle_first_name, a.apostle_last_name})
    |> limit(1)
    |> Repo.one()
    |> format_apostle_name()
  end

  defp dashboard_apostles_query do
    Apostle
    |> join(:inner, [a], m in Minister, on: m.id == a.ministery_id)
    |> where(
      [a, m],
      a.status not in ["DEL", "deleted", "Deleted"] and
        m.status not in ["DEL", "deleted", "Deleted"] and
        ilike(m.ministry_name, "%apostle%")
    )
    |> order_by([a, _m], desc: a.inserted_at)
  end

  defp format_apostle_name(nil), do: nil

  defp format_apostle_name({first_name, last_name}) do
    [first_name, last_name]
    |> Enum.map(&to_string/1)
    |> Enum.map(&String.trim/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.join(" ")
    |> case do
      "" -> nil
      name -> name
    end
  end

  @doc """
  Gets a single apostle.

  Raises `Ecto.NoResultsError` if the Apostle does not exist.

  ## Examples

      iex> get_apostle!(123)
      %Apostle{}

      iex> get_apostle!(456)
      ** (Ecto.NoResultsError)

  """
  def get_apostle!(id), do: Repo.get!(Apostle, id)

  @doc """
  Creates a apostle.

  ## Examples

      iex> create_apostle(%{field: value})
      {:ok, %Apostle{}}

      iex> create_apostle(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_apostle(attrs) do
    %Apostle{}
    |> Apostle.changeset(put_generated_man_number(attrs))
    |> Repo.insert()
    |> log_result("create_apostle", attrs)
  end

  @doc """
  Updates a apostle.

  ## Examples

      iex> update_apostle(apostle, %{field: new_value})
      {:ok, %Apostle{}}

      iex> update_apostle(apostle, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_apostle(%Apostle{} = apostle, attrs) do
    apostle
    |> Apostle.changeset(ignore_man_number(attrs))
    |> Repo.update()
    |> log_result("update_apostle", attrs)
  end

  def activate_apostle(id, user_id) do
    id
    |> get_apostle!()
    |> update_apostle(%{"status" => "A", "updated_by" => user_id})
  end

  def deactivate_apostle(id, user_id) do
    id
    |> get_apostle!()
    |> update_apostle(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_apostle(id, user_id) do
    id
    |> get_apostle!()
    |> update_apostle(%{"status" => "DEL", "updated_by" => user_id})
  end

  @doc """
  Deletes a apostle.

  ## Examples

      iex> delete_apostle(apostle)
      {:ok, %Apostle{}}

      iex> delete_apostle(apostle)
      {:error, %Ecto.Changeset{}}

  """
  def delete_apostle(%Apostle{} = apostle) do
    Repo.delete(apostle)
    |> log_result("delete_apostle", apostle)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking apostle changes.

  ## Examples

      iex> change_apostle(apostle)
      %Ecto.Changeset{data: %Apostle{}}

  """
  def change_apostle(%Apostle{} = apostle, attrs \\ %{}) do
    Apostle.changeset(apostle, attrs)
  end

  defp put_generated_man_number(attrs) do
    attrs
    |> ignore_man_number()
    |> put_man_number(RandomNumber.next(Apostle, :apostle_man_number))
  end

  defp ignore_man_number(attrs) do
    attrs
    |> Map.delete(:apostle_man_number)
    |> Map.delete("apostle_man_number")
  end

  defp put_man_number(attrs, man_number) do
    if Enum.all?(Map.keys(attrs), &is_binary/1) do
      Map.put(attrs, "apostle_man_number", man_number)
    else
      Map.put(attrs, :apostle_man_number, man_number)
    end
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result
end
