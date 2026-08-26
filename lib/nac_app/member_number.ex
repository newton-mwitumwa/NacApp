defmodule NacApp.MemberNumber do
  alias NacApp.RandomNumber

  def next(schemas) do
    RandomNumber.next(schemas, :member_number)
  end
end
