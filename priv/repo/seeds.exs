# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     NacApp.Repo.insert!(%NacApp.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

alias NacApp.Repo
alias NacApp.RoleService.Role
alias NacApp.User.Users

managed_table_keys = ~w(
  apostle_area apostle_district apostle_sub_district congregation minister region
  attendance_register apostle_area_register apostle_district_register congregation_register
  choir_level church_register choir_group choir_leader ticket_class ticket_allocation
  announcement theme program_event log pdf_music feedback
)

managed_table_permissions =
  for table <- managed_table_keys, action <- ~w(create update view delete) do
    "#{action}_#{table}"
  end

dashboard_visibility_permissions = ~w(
  view_dashboard_totals
  view_dashboard_choir_analytics
  view_dashboard_ministers_table
  view_dashboard_search
  view_dashboard_notifications
)

permission_keys =
  [
    "is_stuff",
    "create_user_role",
    "update_user_role",
    "view_user_role",
    "delete_user_role",
    "create_user",
    "update_user",
    "view_user",
    "delete_user",
    "create_any_utility",
    "update_any_utility",
    "view_any_utility",
    "delete_any_utility",
    "reports",
    "dashboard",
    "transactions",
    "ticket_sells"
  ] ++ managed_table_permissions ++ dashboard_visibility_permissions

all_permissions = Map.new(permission_keys, &{&1, "true"})
no_permissions = Map.new(permission_keys, &{&1, "false"})

rights = fn enabled_permissions ->
  enabled_permissions = Enum.map(enabled_permissions, &to_string/1)

  Enum.reduce(enabled_permissions, no_permissions, fn permission, acc ->
    Map.put(acc, permission, "true")
  end)
end

roles = [
  %{
    is_stuff: "true",
    role_name: "Administrator",
    rights: all_permissions,
    role: "System administrator with full access",
    created_by: 1,
    updated_by: 1,
    status: "A"
  },
  %{
    is_stuff: "false",
    role_name: "Role Manager",
    rights:
      rights.([
        "dashboard",
        "view_user_role",
        "create_user_role",
        "update_user_role",
        "delete_user_role"
      ]),
    role: "Creates and maintains user roles",
    created_by: 1,
    updated_by: 1,
    status: "A"
  },
  %{
    is_stuff: "false",
    role_name: "User Manager",
    rights: rights.(["dashboard", "view_user", "create_user", "update_user", "delete_user"]),
    role: "Creates and maintains application users",
    created_by: 1,
    updated_by: 1,
    status: "A"
  },
  %{
    is_stuff: "false",
    role_name: "Utility Manager",
    rights:
      rights.([
        "dashboard",
        "view_any_utility",
        "create_any_utility",
        "update_any_utility",
        "delete_any_utility"
      ]),
    role: "Maintains utility setup records",
    created_by: 1,
    updated_by: 1,
    status: "A"
  },
  %{
    is_stuff: "false",
    role_name: "Reports Officer",
    rights: rights.(["dashboard", "reports", "transactions", "ticket_sells"]),
    role: "Reviews reports, transactions, and ticket sales",
    created_by: 1,
    updated_by: 1,
    status: "A"
  },
  %{
    is_stuff: "false",
    role_name: "Read Only",
    rights: rights.(["dashboard", "view_user_role", "view_user", "view_any_utility", "reports"]),
    role: "Views records and reports without making changes",
    created_by: 1,
    updated_by: 1,
    status: "A"
  },
  %{
    is_stuff: "false",
    role_name: "Staff",
    rights: rights.(["dashboard"]),
    role: "Basic staff access",
    created_by: 1,
    updated_by: 1,
    status: "A"
  }
]

seed_role = fn role_attrs ->
  case Repo.get_by(Role, role_name: role_attrs.role_name) do
    nil ->
      role =
        %Role{}
        |> Role.changeset(role_attrs)
        |> Repo.insert!()

      IO.puts("Seeded role: #{role.role_name}")
      role

    %Role{} = role ->
      role =
        role
        |> Role.changeset(role_attrs)
        |> Repo.update!()

      IO.puts("Updated role: #{role.role_name}")
      role
  end
end

seeded_roles = Map.new(roles, fn role_attrs -> {role_attrs.role_name, seed_role.(role_attrs)} end)
admin_role = Map.fetch!(seeded_roles, "Administrator")

admin_attrs = %{
  first_name: "Admin",
  second_name: "User",
  role_name: "Administrator",
  login_attempts: 0,
  password: "Admin@123",
  role_id: admin_role.id,
  phone_number: 970_000_000,
  email: "admin@nac.local",
  created_by: 1,
  updated_by: 1,
  ministerial_position: 1,
  church_district: 1,
  church_area: 1,
  church_sub_district: 1,
  congregation: 1,
  status: "active"
}

case Repo.get_by(Users, email: admin_attrs.email) do
  nil ->
    %Users{}
    |> Users.changeset(admin_attrs)
    |> Repo.insert!()

    IO.puts("Seeded admin user: #{admin_attrs.email}")

  %Users{} = admin ->
    admin
    |> Users.changeset(admin_attrs)
    |> Repo.update!()

    IO.puts("Updated admin user: #{admin_attrs.email}")
end

# Email: admin@nac.local
# Password: Admin@123
# Role: Administrator
# Status: active
