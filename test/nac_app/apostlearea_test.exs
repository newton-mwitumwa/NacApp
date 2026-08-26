defmodule NacApp.ApostleareaTest do
  use NacApp.DataCase

  alias NacApp.Apostlearea

  describe "apostlearea" do
    alias NacApp.Apostlearea.Apostleareas

    import NacApp.ApostleareaFixtures

    @invalid_attrs %{
      status: nil,
      apostlearea_name: nil,
      apostlearea_code: nil,
      apostle_name: nil,
      created_by: nil,
      updated_by: nil
    }

    test "list_apostlearea/0 returns all apostlearea" do
      apostleareas = apostleareas_fixture()
      assert Apostlearea.list_apostlearea() == [apostleareas]
    end

    test "get_apostleareas!/1 returns the apostleareas with given id" do
      apostleareas = apostleareas_fixture()
      assert Apostlearea.get_apostleareas!(apostleareas.id) == apostleareas
    end

    test "create_apostleareas/1 with valid data creates a apostleareas" do
      valid_attrs = %{
        status: "D",
        apostlearea_name: "some apostlearea_name",
        apostlearea_code: "some apostlearea_code",
        apostle_name: 42,
        created_by: 42,
        updated_by: 42
      }

      assert {:ok, %Apostleareas{} = apostleareas} = Apostlearea.create_apostleareas(valid_attrs)
      assert apostleareas.status == "some status"
      assert apostleareas.apostlearea_name == "some apostlearea_name"
      assert apostleareas.apostlearea_code == "some apostlearea_code"
      assert apostleareas.apostle_name == 42
      assert apostleareas.created_by == 42
      assert apostleareas.updated_by == 42
    end

    test "create_apostleareas/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Apostlearea.create_apostleareas(@invalid_attrs)
    end

    test "update_apostleareas/2 with valid data updates the apostleareas" do
      apostleareas = apostleareas_fixture()

      update_attrs = %{
        status: "D",
        apostlearea_name: "some updated apostlearea_name",
        apostlearea_code: "some updated apostlearea_code",
        apostle_name: 43,
        created_by: 43,
        updated_by: 43
      }

      assert {:ok, %Apostleareas{} = apostleareas} =
               Apostlearea.update_apostleareas(apostleareas, update_attrs)

      assert apostleareas.status == "some updated status"
      assert apostleareas.apostlearea_name == "some updated apostlearea_name"
      assert apostleareas.apostlearea_code == "some updated apostlearea_code"
      assert apostleareas.apostle_name == 43
      assert apostleareas.created_by == 43
      assert apostleareas.updated_by == 43
    end

    test "update_apostleareas/2 with invalid data returns error changeset" do
      apostleareas = apostleareas_fixture()

      assert {:error, %Ecto.Changeset{}} =
               Apostlearea.update_apostleareas(apostleareas, @invalid_attrs)

      assert apostleareas == Apostlearea.get_apostleareas!(apostleareas.id)
    end

    test "delete_apostleareas/1 deletes the apostleareas" do
      apostleareas = apostleareas_fixture()
      assert {:ok, %Apostleareas{}} = Apostlearea.delete_apostleareas(apostleareas)
      assert_raise Ecto.NoResultsError, fn -> Apostlearea.get_apostleareas!(apostleareas.id) end
    end

    test "change_apostleareas/1 returns a apostleareas changeset" do
      apostleareas = apostleareas_fixture()
      assert %Ecto.Changeset{} = Apostlearea.change_apostleareas(apostleareas)
    end
  end
end
