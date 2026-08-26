defmodule NacApp.ApostleareaFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `NacApp.Apostlearea` context.
  """

  @doc """
  Generate a apostleareas.
  """
  def apostleareas_fixture(attrs \\ %{}) do
    {:ok, apostleareas} =
      attrs
      |> Enum.into(%{
        apostle_name: 42,
        apostlearea_code: "some apostlearea_code",
        apostlearea_name: "some apostlearea_name",
        created_by: 42,
        status: "D",
        updated_by: 42
      })
      |> NacApp.Apostlearea.create_apostleareas()

    apostleareas
  end
end
