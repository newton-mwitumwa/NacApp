defmodule NacAppWeb.TicketBarcode do
  @moduledoc false

  @patterns [
    "212222",
    "222122",
    "222221",
    "121223",
    "121322",
    "131222",
    "122213",
    "122312",
    "132212",
    "221213",
    "221312",
    "231212",
    "112232",
    "122132",
    "122231",
    "113222",
    "123122",
    "123221",
    "223211",
    "221132",
    "221231",
    "213212",
    "223112",
    "312131",
    "311222",
    "321122",
    "321221",
    "312212",
    "322112",
    "322211",
    "212123",
    "212321",
    "232121",
    "111323",
    "131123",
    "131321",
    "112313",
    "132113",
    "132311",
    "211313",
    "231113",
    "231311",
    "112133",
    "112331",
    "132131",
    "113123",
    "113321",
    "133121",
    "313121",
    "211331",
    "231131",
    "213113",
    "213311",
    "213131",
    "311123",
    "311321",
    "331121",
    "312113",
    "312311",
    "332111",
    "314111",
    "221411",
    "431111",
    "111224",
    "111422",
    "121124",
    "121421",
    "141122",
    "141221",
    "112214",
    "112412",
    "122114",
    "122411",
    "142112",
    "142211",
    "241211",
    "221114",
    "413111",
    "241112",
    "134111",
    "111242",
    "121142",
    "121241",
    "114212",
    "124112",
    "124211",
    "411212",
    "421112",
    "421211",
    "212141",
    "214121",
    "412121",
    "111143",
    "111341",
    "131141",
    "114113",
    "114311",
    "411113",
    "411311",
    "113141",
    "114131",
    "311141",
    "411131",
    "211412",
    "211214",
    "211232",
    "2331112"
  ]

  @start_code_b 104
  @stop 106

  def code128_data_uri(value) do
    value
    |> to_string()
    |> String.trim()
    |> code128_svg()
    |> Base.encode64()
    |> then(&"data:image/svg+xml;base64,#{&1}")
  end

  defp code128_svg(""), do: code128_svg("-")

  defp code128_svg(value) do
    codes = code_values(value)
    checksum = checksum(codes)
    patterns = Enum.map([@start_code_b | codes] ++ [checksum, @stop], &Enum.at(@patterns, &1))
    module_width = 2
    quiet_zone = 12
    height = 88

    barcode_width =
      patterns
      |> Enum.join()
      |> String.graphemes()
      |> Enum.map(&String.to_integer/1)
      |> Enum.sum()

    width = barcode_width * module_width + quiet_zone * 2

    bars =
      patterns
      |> Enum.join()
      |> bars(quiet_zone, module_width, height, true, [])
      |> Enum.reverse()
      |> Enum.join("")

    """
    <svg xmlns="http://www.w3.org/2000/svg" width="#{width}" height="#{height}" viewBox="0 0 #{width} #{height}" shape-rendering="crispEdges">
      <rect width="100%" height="100%" fill="#fff4e8"/>
      #{bars}
    </svg>
    """
  end

  defp code_values(value) do
    value
    |> String.to_charlist()
    |> Enum.map(fn char ->
      cond do
        char >= 32 and char <= 127 -> char - 32
        true -> ?- - 32
      end
    end)
  end

  defp checksum(codes) do
    codes
    |> Enum.with_index(1)
    |> Enum.reduce(@start_code_b, fn {code, index}, acc -> acc + code * index end)
    |> rem(103)
  end

  defp bars("", _x, _module_width, _height, _black?, acc), do: acc

  defp bars(widths, x, module_width, height, black?, acc) do
    <<width_char::binary-size(1), rest::binary>> = widths
    width = String.to_integer(width_char) * module_width

    acc =
      if black? do
        [
          ~s(<rect x="#{x}" y="0" width="#{width}" height="#{height}" fill="#10143b"/>)
          | acc
        ]
      else
        acc
      end

    bars(rest, x + width, module_width, height, !black?, acc)
  end
end
