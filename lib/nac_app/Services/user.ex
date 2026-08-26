defmodule NacApp.User do
  @moduledoc """
  The User context.
  """

  import Ecto.Query, warn: false
  alias NacApp.Repo

  alias NacApp.LogsService
  alias NacApp.User.Users

  @max_login_attempts 3
  @password_uppercase ~c"ABCDEFGHJKLMNPQRSTUVWXYZ"
  @password_lowercase ~c"abcdefghijkmnopqrstuvwxyz"
  @password_numbers ~c"23456789"
  @password_symbols ~c"!@#$%^&*?"
  @password_length 12
  @audit_user_fields [
    :first_name,
    :second_name,
    :role_name,
    :login_attempts,
    :role_id,
    :phone_number,
    :email,
    :created_by,
    :ministerial_position,
    :church_district,
    :church_area,
    :church_sub_district,
    :congregation,
    :status
  ]

  @doc """
  Gets a user by email.
  """
  def get_user_by_email(email) when is_binary(email) do
    Repo.get_by(Users, email: email)
  end

  @doc """
  Gets a user by email and password.
  """
  def get_user_by_email_and_password(email, password)
      when is_binary(email) and is_binary(password) do
    user = get_user_by_email(email)

    if not blocked?(user) and valid_password?(user, password), do: user
  end

  def valid_password?(%Users{} = user, password) when is_binary(password) do
    Users.valid_password?(user, password)
  end

  def valid_password?(_user, _password), do: false

  def generate_temporary_password do
    required_chars = [
      random_char(@password_uppercase),
      random_char(@password_lowercase),
      random_char(@password_numbers),
      random_char(@password_symbols)
    ]

    random_chars =
      for _ <- 1..(@password_length - length(required_chars)) do
        random_char(
          @password_uppercase ++ @password_lowercase ++ @password_numbers ++ @password_symbols
        )
      end

    (required_chars ++ random_chars)
    |> Enum.sort_by(fn _char -> :crypto.strong_rand_bytes(8) end)
    |> List.to_string()
  end

  def blocked?(%Users{status: status}) when is_binary(status) do
    status in ["B", "L"] or String.downcase(status) in ["blocked", "locked"]
  end

  def blocked?(_user), do: false

  def record_failed_login(%Users{} = user) do
    attempts = (user.login_attempts || 0) + 1

    attrs =
      if attempts >= @max_login_attempts do
        %{"login_attempts" => attempts, "status" => "B", "updated_by" => user.id}
      else
        %{"login_attempts" => attempts, "updated_by" => user.id}
      end

    update_users(user, attrs)
  end

  def reset_login_attempts(%Users{} = user) do
    update_users(user, %{"login_attempts" => 0, "updated_by" => user.id})
  end

  @doc """
  Returns the list of user.

  ## Examples

      iex> list_user()
      [%Users{}, ...]

  """
  def list_user do
    Repo.all(Users)
  end

  def user_name_map(ids) do
    ids =
      ids
      |> List.wrap()
      |> Enum.reject(&is_nil/1)
      |> Enum.uniq()

    Users
    |> where([u], u.id in ^ids)
    |> select([u], {u.id, u.first_name, u.second_name, u.email})
    |> Repo.all()
    |> Map.new(fn {id, first_name, second_name, email} ->
      name =
        [first_name, second_name]
        |> Enum.reject(&is_nil/1)
        |> Enum.map(&String.trim/1)
        |> Enum.reject(&(&1 == ""))
        |> Enum.join(" ")

      {id, if(name == "", do: email || "User #{id}", else: name)}
    end)
  end

  @doc """
  Gets a single users.

  Raises `Ecto.NoResultsError` if the Users does not exist.

  ## Examples

      iex> get_users!(123)
      %Users{}

      iex> get_users!(456)
      ** (Ecto.NoResultsError)

  """
  def get_users!(id), do: Repo.get!(Users, id)

  def get_users(id), do: Repo.get(Users, id)

  @doc """
  Creates a users.

  ## Examples

      iex> create_users(%{field: value})
      {:ok, %Users{}}

      iex> create_users(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_users(attrs) do
    %Users{}
    |> Users.changeset(attrs)
    |> Repo.insert()
    |> log_result("create_users", attrs)
  end

  @doc """
  Updates a users.

  ## Examples

      iex> update_users(users, %{field: new_value})
      {:ok, %Users{}}

      iex> update_users(users, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_users(%Users{} = users, attrs) do
    result =
      users
      |> Users.changeset(attrs)
      |> Repo.update()

    case result do
      {:ok, updated_users} ->
        LogsService.record_change("update_users", updated_users, attrs,
          description: user_update_description(users, updated_users, attrs)
        )

        result

      {:error, _changeset} ->
        result
    end
  end

  def update_user_profile(%Users{} = users, attrs) do
    users
    |> Users.profile_changeset(attrs)
    |> Repo.update()
    |> log_result("update_user_profile", attrs)
  end

  def update_user_password(%Users{} = users, attrs) do
    users
    |> Users.password_changeset(attrs)
    |> Repo.update()
    |> log_result("update_user_password", attrs)
  end

  def activate_users(id, user_id) do
    id
    |> get_users!()
    |> update_users(%{"status" => "A", "updated_by" => user_id})
  end

  def unblock_users(id, user_id) do
    id
    |> get_users!()
    |> update_users(%{"status" => "A", "login_attempts" => 0, "updated_by" => user_id})
  end

  def deactivate_users(id, user_id) do
    id
    |> get_users!()
    |> update_users(%{"status" => "D", "updated_by" => user_id})
  end

  def soft_delete_users(id, user_id) do
    id
    |> get_users!()
    |> update_users(%{"status" => "DEL", "updated_by" => user_id})
  end

  def reset_user_password(id, user_id) do
    password = generate_temporary_password()

    case id
         |> get_users!()
         |> update_user_password(%{"password" => password, "updated_by" => user_id}) do
      {:ok, users} -> {:ok, users, password}
      {:error, changeset} -> {:error, changeset}
    end
  end

  defp random_char(chars) do
    chars
    |> Enum.at(random_index(length(chars)))
  end

  defp random_index(limit) do
    :crypto.strong_rand_bytes(4)
    |> :binary.decode_unsigned()
    |> rem(limit)
  end

  @doc """
  Deletes a users.

  ## Examples

      iex> delete_users(users)
      {:ok, %Users{}}

      iex> delete_users(users)
      {:error, %Ecto.Changeset{}}

  """
  def delete_users(%Users{} = users) do
    Repo.delete(users)
    |> log_result("delete_users", users)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking users changes.

  ## Examples

      iex> change_users(users)
      %Ecto.Changeset{data: %Users{}}

  """
  def change_users(%Users{} = users, attrs \\ %{}) do
    Users.changeset(users, attrs)
  end

  def change_user_profile(%Users{} = users, attrs \\ %{}) do
    Users.profile_changeset(users, attrs)
  end

  defp log_result({:ok, record} = result, activity, source) do
    LogsService.record_change(activity, record, source)
    result
  end

  defp log_result(result, _activity, _source), do: result

  defp user_update_description(%Users{} = before_users, %Users{} = after_users, attrs) do
    changes =
      @audit_user_fields
      |> Enum.filter(&field_submitted?(attrs, &1))
      |> Enum.reduce([], fn field, acc ->
        before_value = Map.get(before_users, field)
        after_value = Map.get(after_users, field)

        if before_value == after_value do
          acc
        else
          [
            "#{audit_field_label(field)}: #{audit_value(before_value)} -> #{audit_value(after_value)}"
            | acc
          ]
        end
      end)
      |> maybe_add_password_change(attrs)
      |> Enum.reverse()

    [
      "Update users",
      "Users ##{after_users.id}",
      user_label(after_users),
      audit_changes(changes)
    ]
    |> Enum.reject(&(&1 in [nil, ""]))
    |> Enum.join(" ")
  end

  defp field_submitted?(attrs, field) do
    Map.has_key?(attrs, field) or Map.has_key?(attrs, Atom.to_string(field))
  end

  defp maybe_add_password_change(changes, attrs) do
    if field_submitted?(attrs, :password) do
      ["Password: changed" | changes]
    else
      changes
    end
  end

  defp audit_field_label(field) do
    field
    |> Atom.to_string()
    |> String.replace("_", " ")
    |> String.capitalize()
  end

  defp audit_value(nil), do: "blank"
  defp audit_value(""), do: "blank"
  defp audit_value(value), do: to_string(value)

  defp user_label(%Users{} = users) do
    label =
      [users.first_name, users.second_name]
      |> Enum.reject(&is_nil/1)
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))
      |> Enum.join(" ")

    cond do
      label != "" -> "(#{label})"
      users.email not in [nil, ""] -> "(#{users.email})"
      true -> nil
    end
  end

  defp audit_changes([]), do: "changes: no user details changed"
  defp audit_changes(changes), do: "changes: #{Enum.join(changes, "; ")}"
end
