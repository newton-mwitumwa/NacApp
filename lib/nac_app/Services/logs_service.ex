defmodule NacApp.LogsService do
  @moduledoc """
  The LogsService context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService.Log

  @doc """
  Returns the list of logs.

  ## Examples

      iex> list_logs()
      [%Log{}, ...]

  """
  def list_logs do
    Log
    |> order_by([l], desc: l.inserted_at, desc: l.id)
    |> Repo.all()
  end

  def list_logs(params) when is_map(params) do
    search = params |> Map.get("search", "") |> to_string() |> String.trim()

    Log
    |> maybe_search(search)
    |> order_by([l], desc: l.inserted_at, desc: l.id)
    |> Repo.all()
  end

  @doc """
  Gets a single log.

  Raises `Ecto.NoResultsError` if the Log does not exist.

  ## Examples

      iex> get_log!(123)
      %Log{}

      iex> get_log!(456)
      ** (Ecto.NoResultsError)

  """
  def get_log!(id), do: Repo.get!(Log, id)

  @doc """
  Creates a log.

  ## Examples

      iex> create_log(%{field: value})
      {:ok, %Log{}}

      iex> create_log(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_log(attrs) do
    %Log{}
    |> Log.changeset(attrs)
    |> Repo.insert()
  end

  def record_change(activity, record, attrs \\ %{}, opts \\ []) do
    record_activity(activity,
      description: Keyword.get(opts, :description) || describe_change(activity, record, attrs),
      user_id: Keyword.get(opts, :user_id) || actor_from(attrs) || actor_from(record) || "system",
      ip_address:
        Keyword.get(opts, :ip_address) || value_from(attrs, [:ip_address, "ip_address"]) ||
          "system",
      os_type: Keyword.get(opts, :os_type) || value_from(attrs, [:os_type, "os_type"]) || "web"
    )
  end

  def record_result(result, activity, source \\ %{}, opts \\ [])

  def record_result({:ok, record} = result, activity, source, opts) do
    record_change(activity, record, source, opts)
    result
  end

  def record_result(result, _activity, _source, _opts), do: result

  def record_activity(activity, opts \\ []) do
    attrs = %{
      activity: activity |> to_string() |> String.slice(0, 255),
      description: opts |> Keyword.get(:description, to_string(activity)) |> to_string(),
      user_id: opts |> Keyword.get(:user_id, "system") |> stringify_actor(),
      ip_address: opts |> Keyword.get(:ip_address, "system") |> to_string(),
      os_type: opts |> Keyword.get(:os_type, "web") |> to_string()
    }

    case create_log(attrs) do
      {:ok, _log} -> :ok
      {:error, _changeset} -> :ok
    end
  rescue
    _ -> :ok
  end

  @doc """
  Updates a log.

  ## Examples

      iex> update_log(log, %{field: new_value})
      {:ok, %Log{}}

      iex> update_log(log, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_log(%Log{} = log, attrs) do
    log
    |> Log.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a log.

  ## Examples

      iex> delete_log(log)
      {:ok, %Log{}}

      iex> delete_log(log)
      {:error, %Ecto.Changeset{}}

  """
  def delete_log(%Log{} = log) do
    Repo.delete(log)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking log changes.

  ## Examples

      iex> change_log(log)
      %Ecto.Changeset{data: %Log{}}

  """
  def change_log(%Log{} = log, attrs \\ %{}) do
    Log.changeset(log, attrs)
  end

  defp maybe_search(query, ""), do: query

  defp maybe_search(query, search) do
    term = "%#{search}%"

    where(
      query,
      [l],
      ilike(l.activity, ^term) or ilike(l.description, ^term) or ilike(l.user_id, ^term) or
        ilike(l.ip_address, ^term) or ilike(l.os_type, ^term)
    )
  end

  defp describe_change(activity, record, attrs) do
    details =
      [
        resource_name(record),
        resource_id(record),
        resource_label(record),
        status_detail(attrs)
      ]
      |> Enum.reject(&(&1 in [nil, ""]))
      |> Enum.join(" ")

    "#{humanize_activity(activity)} #{details}"
    |> String.trim()
  end

  defp humanize_activity(activity) do
    activity
    |> to_string()
    |> String.replace("_", " ")
    |> String.capitalize()
  end

  defp resource_name(%{__struct__: module}) do
    module
    |> Module.split()
    |> List.last()
  end

  defp resource_name(_record), do: nil

  defp resource_id(record) do
    case value_from(record, [:id, "id"]) do
      nil -> nil
      id -> "##{id}"
    end
  end

  defp resource_label(record) do
    label =
      [
        :name,
        :title,
        :announcement,
        :description,
        :key,
        :year_label,
        :reporter_email,
        :congrgation_name,
        :member_number,
        :receipt_number,
        :class_name,
        :category_type,
        :pdf_file,
        :audio_file,
        :video_file,
        :program_name,
        :choir_name,
        :choir_group_name,
        :choir_leader_name,
        :first_name
      ]
      |> Enum.find_value(&value_from(record, [&1, Atom.to_string(&1)]))

    case label do
      nil -> nil
      value -> "(#{value})"
    end
  end

  defp status_detail(attrs) do
    case value_from(attrs, [:status, "status"]) do
      nil -> nil
      status -> "status=#{status}"
    end
  end

  defp actor_from(source) do
    value_from(source, [
      :updated_by,
      "updated_by",
      :created_by,
      "created_by",
      :user_id,
      "user_id"
    ])
    |> stringify_actor()
  end

  defp stringify_actor(nil), do: nil
  defp stringify_actor(""), do: nil
  defp stringify_actor(value), do: to_string(value)

  defp value_from(nil, _keys), do: nil

  defp value_from(source, keys) when is_map(source) do
    Enum.find_value(keys, &Map.get(source, &1))
  end

  defp value_from(_source, _keys), do: nil
end
