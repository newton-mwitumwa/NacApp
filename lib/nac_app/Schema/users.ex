defmodule NacApp.User.Users do
  use Ecto.Schema
  import Ecto.Changeset

  @password_hash_prefix "pbkdf2_sha256"
  @password_hash_iterations 120_000
  @password_salt_bytes 16
  @password_hash_bytes 32
  @password_policy_message "must be at least 8 characters and include uppercase letters, lowercase letters, numbers, and symbols"

  schema "user" do
    field :first_name, :string
    field :second_name, :string
    field :role_name, :string
    field :login_attempts, :integer
    field :password, :string
    field :role_id, :integer
    field :phone_number, :integer
    field :email, :string
    field :created_by, :integer
    field :updated_by, :integer
    field :ministerial_position, :integer
    field :church_district, :integer
    field :church_area, :integer
    field :church_sub_district, :integer
    field :congregation, :integer
    field :status, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(users, attrs) do
    users
    |> cast(attrs, [
      :first_name,
      :second_name,
      :role_name,
      :login_attempts,
      :password,
      :role_id,
      :phone_number,
      :email,
      :created_by,
      :updated_by,
      :ministerial_position,
      :church_district,
      :church_area,
      :church_sub_district,
      :congregation,
      :status
    ])
    |> validate_required([
      :first_name,
      :second_name,
      :role_name,
      :login_attempts,
      :password,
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
    ])
    |> validate_length(:password, min: 8, max: 128)
    |> validate_password_policy()
    |> hash_password()
    |> unique_constraint(:email)
  end

  def profile_changeset(users, attrs) do
    users
    |> cast(attrs, [:first_name, :second_name, :phone_number, :email, :updated_by])
    |> validate_required([:first_name, :second_name, :phone_number, :email])
    |> unique_constraint(:email)
  end

  def password_changeset(users, attrs) do
    users
    |> cast(attrs, [:password, :updated_by])
    |> validate_required([:password])
    |> validate_length(:password, min: 8, max: 128)
    |> validate_password_policy()
    |> hash_password()
  end

  def password_policy_message, do: @password_policy_message

  def password_policy_met?(password) when is_binary(password) do
    String.length(password) >= 8 and
      password =~ ~r/[A-Z]/ and
      password =~ ~r/[a-z]/ and
      password =~ ~r/[0-9]/ and
      password =~ ~r/[^A-Za-z0-9]/
  end

  def password_policy_met?(_password), do: false

  def valid_password?(%__MODULE__{password: password_hash}, password)
      when is_binary(password_hash) and is_binary(password) do
    verify_password(password, password_hash)
  end

  def valid_password?(_, _password), do: false

  defp validate_password_policy(changeset) do
    validate_change(changeset, :password, fn :password, password ->
      if password_policy_met?(password) do
        []
      else
        [password: @password_policy_message]
      end
    end)
  end

  defp hash_password(%Ecto.Changeset{valid?: true} = changeset) do
    case get_change(changeset, :password) do
      nil -> changeset
      password -> put_change(changeset, :password, hash_password_value(password))
    end
  end

  defp hash_password(changeset), do: changeset

  defp hash_password_value(password) do
    salt = :crypto.strong_rand_bytes(@password_salt_bytes)
    hash = pbkdf2(password, salt, @password_hash_iterations)

    Enum.join(
      [
        @password_hash_prefix,
        @password_hash_iterations,
        Base.url_encode64(salt, padding: false),
        Base.url_encode64(hash, padding: false)
      ],
      "$"
    )
  end

  defp verify_password(password, stored_hash) do
    with [@password_hash_prefix, iterations, salt, expected_hash] <-
           String.split(stored_hash, "$"),
         {iterations, ""} <- Integer.parse(iterations),
         {:ok, salt} <- Base.url_decode64(salt, padding: false),
         {:ok, expected_hash} <- Base.url_decode64(expected_hash, padding: false) do
      hash = pbkdf2(password, salt, iterations)
      Plug.Crypto.secure_compare(hash, expected_hash)
    else
      _ -> false
    end
  end

  defp pbkdf2(password, salt, iterations) do
    :crypto.pbkdf2_hmac(:sha256, password, salt, iterations, @password_hash_bytes)
  end
end
