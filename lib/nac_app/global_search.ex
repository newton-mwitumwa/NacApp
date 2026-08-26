defmodule NacApp.GlobalSearch do
  @moduledoc """
  Permission-aware search across the main application records.
  """

  alias NacApp.Repo
  alias NacAppWeb.RoleAccess

  alias NacApp.AnnouncementsService.Announcement
  alias NacApp.ApostleService.Apostle
  alias NacApp.ApostleSubdistrictService.ApostleSubDistrict
  alias NacApp.Apostlearea.Apostleareas
  alias NacApp.ApostledistrictService.ApostleDistrict
  alias NacApp.AudioClassGroupService.AudioClassGroup
  alias NacApp.AudioMusicService.AudioMusic
  alias NacApp.ChoirGroupService.ChoirGroup
  alias NacApp.ChoirLeaderService.ChoirLeader
  alias NacApp.ChoirLevelRegisterService.ChoirLevel
  alias NacApp.ChurchRegisterService.ChurchRegister
  alias NacApp.CongregationService.Congregation
  alias NacApp.CongrgationRegisterService.CongrgationRegister
  alias NacApp.FeedBackService.FeedBack
  alias NacApp.MinisterService.Minister
  alias NacApp.PdfMusicService.PdfMusic
  alias NacApp.ProgramEventService.ProgramEvent
  alias NacApp.RoleService.Role
  alias NacApp.ThemeService.Theme
  alias NacApp.TicketAllocationService.TicketAllocation
  alias NacApp.TicketClassService.TicketClass
  alias NacApp.User.Users

  @max_results 30
  @max_results_per_section 5

  defp sources do
    [
      %{
        type: "Members",
        permission: "view_church_register",
        schema: ChurchRegister,
        fields: [:first_name, :last_name, :member_number, :baptised_by, :sealed_by],
        title: {:full_name, [:first_name, :last_name], "Church member"},
        subtitle: "Church Register",
        path: {:path, "/church_register", "/view"}
      },
      %{
        type: "Choir Members",
        permission: "view_congregation_register",
        schema: CongrgationRegister,
        fields: [
          :first_name,
          :last_name,
          :member_number,
          :mobile_number,
          :choir_group,
          :choir_category
        ],
        title: {:full_name, [:first_name, :last_name], "Choir member"},
        subtitle: "Congregation Register",
        path: {:path, "/apostle_congregation_register", "/view"}
      },
      source(
        "Tickets",
        "view_ticket_allocation",
        TicketAllocation,
        [
          :receipt_number,
          :first_name,
          :last_name
        ],
        :ticket_title,
        "Ticket Allocation",
        {:path, "/ticket_allocation", "/view"}
      ),
      source(
        "Programs",
        "view_program_event",
        ProgramEvent,
        [:program_code, :program_name],
        {:field, :program_name, "Program event"},
        {:field, :program_code, "Program Event"},
        {:path, "/program_events", "/view"}
      ),
      source(
        "Announcements",
        "view_announcement",
        Announcement,
        [:announcement, :announcement_type, :venue, :description],
        {:field, :announcement, "Announcement"},
        {:field, :venue, "Announcements"},
        {:path, "/announcements", "/view"}
      ),
      source(
        "Users",
        "view_user",
        Users,
        [:first_name, :second_name, :email, :role_name, :phone_number],
        {:full_name, [:first_name, :second_name], "User"},
        {:field, :email, "User Management"},
        {:path, "/user", "/view"}
      ),
      source(
        "Ticket Classes",
        "view_ticket_class",
        TicketClass,
        [:class_name],
        {:field, :class_name, "Ticket class"},
        "Ticket Class",
        {:path, "/ticket_class", "/view"}
      ),
      source(
        "Church Areas",
        "view_apostle_area",
        Apostleareas,
        [:apostlearea_name, :apostlearea_code],
        {:field, :apostlearea_name, "Apostle area"},
        {:field, :apostlearea_code, "Apostle Area"},
        {:path, "/apostlearea", "/view"}
      ),
      source(
        "Districts",
        "view_apostle_district",
        ApostleDistrict,
        [:apostledistrict_name],
        {:field, :apostledistrict_name, "Apostle district"},
        "Apostle District",
        {:path, "/apostledistricts", "/view"}
      ),
      source(
        "Sub Districts",
        "view_apostle_sub_district",
        ApostleSubDistrict,
        [:subdistrict_name],
        {:field, :subdistrict_name, "Apostle sub district"},
        "Apostle Sub District",
        {:path, "/apostlesubdistricts", "/view"}
      ),
      source(
        "Congregations",
        "view_congregation",
        Congregation,
        [:congrgation_name],
        {:field, :congrgation_name, "Congregation"},
        "Congregation",
        {:path, "/congregations", "/view"}
      ),
      source(
        "Ministers",
        "view_minister",
        Apostle,
        [:apostle_first_name, :apostle_last_name, :apostle_man_number, :mobile_number],
        {:full_name, [:apostle_first_name, :apostle_last_name], "Minister"},
        {:field, :apostle_man_number, "Minister"},
        {:path, "/apostles", "/view"}
      ),
      source(
        "Ministerial Positions",
        "view_minister",
        Minister,
        [:ministry_name],
        {:field, :ministry_name, "Ministerial position"},
        "Minister Management",
        {:path, "/ministers", "/view"}
      ),
      source(
        "Roles",
        "view_user_role",
        Role,
        [:role_name, :role],
        {:field, :role_name, "Role"},
        "User Roles",
        {:path, "/roles", "/view"}
      ),
      source(
        "Choir",
        "view_choir_level",
        ChoirLevel,
        [:level_name],
        {:field, :level_name, "Choir level"},
        "Choir Level",
        {:path, "/choirlevels", "/view"}
      ),
      source(
        "Choir",
        "view_choir_group",
        ChoirGroup,
        [:group_name],
        {:field, :group_name, "Choir group"},
        "Choir Group",
        {:path, "/choir_group_management", "/view"}
      ),
      source(
        "Choir Leaders",
        "view_choir_leader",
        ChoirLeader,
        [:first_name, :last_name, :position],
        {:full_name, [:first_name, :last_name], "Choir leader"},
        {:field, :position, "Choir Leader"},
        {:path, "/choir_leader_management", "/view"}
      ),
      source(
        "Music",
        "view_pdf_music",
        PdfMusic,
        [:hymn_title, :province, :pdf_music_copy],
        {:field, :hymn_title, "PDF music"},
        "PDF Music",
        {:path, "/pdf_music_management", "/view"}
      ),
      source(
        "Audio",
        "view_audio_class_group",
        AudioClassGroup,
        [:category_type],
        {:field, :category_type, "Audio class group"},
        "Audio Class Group",
        {:path, "/audio_class_group", "/view"}
      ),
      source(
        "Audio",
        "view_audio_music",
        AudioMusic,
        [:audio_file, :pdf_file, :video_file],
        {:field, :audio_file, "Audio music"},
        "Audio Music",
        {:path, "/audio_music_management", "/view"}
      ),
      source(
        "Themes",
        "view_theme",
        Theme,
        [:theme, :bible_verse, :bible_word],
        {:field, :theme, "Theme"},
        {:field, :bible_verse, "Theme"},
        {:path, "/themes", "/view"}
      ),
      source(
        "Feedback",
        "view_feedback",
        FeedBack,
        [:reporter_name, :reporter_email, :message],
        {:field, :reporter_name, "Feedback"},
        {:field, :reporter_email, "Feedback"},
        {:path, "/feedback", ""}
      )
    ]
  end

  def search(current_user, query) do
    query = normalize(query)

    if String.length(query) < 2 do
      []
    else
      sources()
      |> Enum.flat_map(&search_source(&1, current_user, query))
      |> Enum.take(@max_results)
    end
  end

  defp search_source(source, current_user, query) do
    if RoleAccess.can?(current_user, source.permission) do
      source.schema
      |> Repo.all()
      |> Enum.reject(&deleted?/1)
      |> Enum.filter(&record_matches?(&1, source.fields, query))
      |> Enum.take(@max_results_per_section)
      |> Enum.map(&result(source, &1))
    else
      []
    end
  end

  defp result(source, record) do
    %{
      title: value_from(source.title, record),
      subtitle: value_from(source.subtitle, record),
      type: source.type,
      path: value_from(source.path, record)
    }
  end

  defp record_matches?(record, fields, query) do
    fields
    |> Enum.map(&field_value(record, &1))
    |> Enum.map(&normalize/1)
    |> Enum.any?(&String.contains?(&1, query))
  end

  defp source(type, permission, schema, fields, title, subtitle, path) do
    %{
      type: type,
      permission: permission,
      schema: schema,
      fields: fields,
      title: title,
      subtitle: subtitle,
      path: path
    }
  end

  defp full_name(record, fields, fallback) do
    fields
    |> Enum.map(&field_value(record, &1))
    |> Enum.map(&clean_value/1)
    |> Enum.reject(&(&1 == ""))
    |> Enum.join(" ")
    |> case do
      "" -> "#{fallback} #{record.id}"
      value -> value
    end
  end

  defp ticket_title(record) do
    name = full_name(record, [:first_name, :last_name], "Ticket")
    receipt = clean_value(field_value(record, :receipt_number))

    if receipt == "", do: name, else: "#{name} - #{receipt}"
  end

  defp field_or_fallback(record, field, fallback) do
    case clean_value(field_value(record, field)) do
      "" -> "#{fallback} #{record.id}"
      value -> value
    end
  end

  defp field_value(record, field), do: Map.get(record, field)

  defp value_from({:full_name, fields, fallback}, record), do: full_name(record, fields, fallback)

  defp value_from({:field, field, fallback}, record),
    do: field_or_fallback(record, field, fallback)

  defp value_from(:ticket_title, record), do: ticket_title(record)
  defp value_from({:path, prefix, suffix}, record), do: "#{prefix}/#{record.id}#{suffix}"
  defp value_from(value, _record), do: value

  defp deleted?(record) do
    record
    |> field_value(:status)
    |> clean_value()
    |> String.downcase()
    |> Kernel.in(["d", "deleted"])
  end

  defp normalize(value), do: value |> clean_value() |> String.downcase()

  defp clean_value(nil), do: ""
  defp clean_value(value), do: value |> to_string() |> String.trim()
end
