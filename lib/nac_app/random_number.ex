defmodule NacApp.RandomNumber do
  import Ecto.Query, warn: false

  alias NacApp.Repo

  @max_attempts 25

  def next(schemas, field, digits \\ 6) do
    existing_numbers =
      schemas
      |> List.wrap()
      |> Enum.flat_map(&numbers(&1, field))
      |> MapSet.new()

    Enum.find_value(1..@max_attempts, fn _attempt ->
      number = random_number(digits)

      if MapSet.member?(existing_numbers, number) do
        nil
      else
        number
      end
    end) || raise "unable to generate a unique random #{digits}-digit number"
  end

  defp numbers(schema, field) do
    schema
    |> select([record], field(record, ^field))
    |> Repo.all()
  end

  defp random_number(digits) do
    max = trunc(:math.pow(10, digits)) - 1

    0..max
    |> Enum.random()
    |> Integer.to_string()
    |> String.pad_leading(digits, "0")
  end
end
