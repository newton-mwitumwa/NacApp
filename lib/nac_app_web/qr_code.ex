defmodule NacAppWeb.QRCode do
  @moduledoc false

  @version 4
  @size 17 + 4 * @version
  @data_codewords 80
  @ecc_codewords 20
  @format_mask 0x5412
  @format_generator 0x537
  @primitive 0x11D

  def data_uri(value) do
    value
    |> to_string()
    |> String.trim()
    |> svg()
    |> Base.encode64()
    |> then(&"data:image/svg+xml;base64,#{&1}")
  end

  def svg(value) do
    value
    |> to_string()
    |> String.trim()
    |> build_svg()
  end

  defp build_svg(""), do: build_svg("-")

  defp build_svg(value) do
    bytes = :binary.bin_to_list(value)

    if length(bytes) > 78 do
      raise ArgumentError, "QR code value is too long"
    end

    modules =
      bytes
      |> codewords()
      |> add_error_correction()
      |> place_data(base_matrix())
      |> place_format()

    quiet_zone = 4
    dimension = @size + quiet_zone * 2

    rects =
      modules
      |> Enum.filter(fn {_xy, {dark?, _reserved?}} -> dark? end)
      |> Enum.map(fn {{x, y}, {_dark?, _reserved?}} ->
        ~s(<rect x="#{x + quiet_zone}" y="#{y + quiet_zone}" width="1" height="1"/>)
      end)
      |> Enum.join("")

    """
    <svg xmlns="http://www.w3.org/2000/svg" width="#{dimension}" height="#{dimension}" viewBox="0 0 #{dimension} #{dimension}" shape-rendering="crispEdges">
      <rect width="100%" height="100%" fill="#ffffff"/>
      <g fill="#111111">#{rects}</g>
    </svg>
    """
  end

  defp codewords(bytes) do
    bits =
      [0, 1, 0, 0] ++
        byte_bits(length(bytes), 8) ++
        Enum.flat_map(bytes, &byte_bits(&1, 8))

    bits =
      bits
      |> add_terminator()
      |> pad_to_byte()

    codewords =
      bits
      |> Enum.chunk_every(8)
      |> Enum.map(&bits_to_integer/1)

    pad_codewords(codewords, @data_codewords, 0xEC)
  end

  defp add_terminator(bits) do
    bits ++ List.duplicate(0, min(4, @data_codewords * 8 - length(bits)))
  end

  defp pad_to_byte(bits) do
    bits ++ List.duplicate(0, rem(8 - rem(length(bits), 8), 8))
  end

  defp pad_codewords(codewords, target, _next) when length(codewords) >= target do
    Enum.take(codewords, target)
  end

  defp pad_codewords(codewords, target, next) do
    pad_codewords(codewords ++ [next], target, if(next == 0xEC, do: 0x11, else: 0xEC))
  end

  defp add_error_correction(data_codewords) do
    data_codewords ++ reed_solomon(data_codewords, @ecc_codewords)
  end

  defp reed_solomon(data_codewords, ecc_count) do
    generator = generator_polynomial(ecc_count)
    initial = List.duplicate(0, ecc_count)

    Enum.reduce(data_codewords, initial, fn codeword, ecc ->
      factor = Bitwise.bxor(codeword, hd(ecc))
      shifted = tl(ecc) ++ [0]

      generator
      |> tl()
      |> Enum.zip(shifted)
      |> Enum.map(fn {coefficient, value} ->
        Bitwise.bxor(value, gf_multiply(coefficient, factor))
      end)
    end)
  end

  defp generator_polynomial(ecc_count) do
    Enum.reduce(0..(ecc_count - 1), [1], fn index, polynomial ->
      multiply_polynomial(polynomial, [1, gf_power(index)])
    end)
  end

  defp multiply_polynomial(left, right) do
    result = List.duplicate(0, length(left) + length(right) - 1)

    left
    |> Enum.with_index()
    |> Enum.reduce(result, fn {left_value, left_index}, acc ->
      right
      |> Enum.with_index()
      |> Enum.reduce(acc, fn {right_value, right_index}, inner_acc ->
        index = left_index + right_index

        List.update_at(inner_acc, index, fn value ->
          Bitwise.bxor(value, gf_multiply(left_value, right_value))
        end)
      end)
    end)
  end

  defp gf_power(0), do: 1

  defp gf_power(power) do
    Enum.reduce(1..power, 1, fn _index, acc -> gf_multiply(acc, 2) end)
  end

  defp gf_multiply(0, _right), do: 0
  defp gf_multiply(_left, 0), do: 0

  defp gf_multiply(left, right) do
    Enum.reduce(0..7, {left, right, 0}, fn _index, {a, b, product} ->
      product = if Bitwise.band(b, 1) == 1, do: Bitwise.bxor(product, a), else: product
      a = Bitwise.bsl(a, 1)
      a = if Bitwise.band(a, 0x100) != 0, do: Bitwise.bxor(a, @primitive), else: a

      {Bitwise.band(a, 0xFF), Bitwise.bsr(b, 1), product}
    end)
    |> elem(2)
  end

  defp base_matrix do
    %{}
    |> draw_finder(0, 0)
    |> draw_finder(@size - 7, 0)
    |> draw_finder(0, @size - 7)
    |> draw_alignment(26, 26)
    |> draw_timing()
    |> put_reserved(8, @size - 8, true)
    |> reserve_format()
  end

  defp draw_finder(matrix, left, top) do
    Enum.reduce(-1..7, matrix, fn y_offset, matrix ->
      Enum.reduce(-1..7, matrix, fn x_offset, matrix ->
        x = left + x_offset
        y = top + y_offset

        if in_bounds?(x, y) do
          dark? =
            x_offset in [0, 6] or y_offset in [0, 6] or
              (x_offset in 2..4 and y_offset in 2..4)

          put_reserved(matrix, x, y, dark?)
        else
          matrix
        end
      end)
    end)
  end

  defp draw_alignment(matrix, center_x, center_y) do
    Enum.reduce(-2..2, matrix, fn y_offset, matrix ->
      Enum.reduce(-2..2, matrix, fn x_offset, matrix ->
        dark? = abs(x_offset) == 2 or abs(y_offset) == 2 or (x_offset == 0 and y_offset == 0)
        put_reserved(matrix, center_x + x_offset, center_y + y_offset, dark?)
      end)
    end)
  end

  defp draw_timing(matrix) do
    Enum.reduce(8..(@size - 9), matrix, fn index, matrix ->
      dark? = rem(index, 2) == 0

      matrix
      |> put_reserved(index, 6, dark?)
      |> put_reserved(6, index, dark?)
    end)
  end

  defp reserve_format(matrix) do
    format_coordinates()
    |> List.flatten()
    |> Enum.reduce(matrix, fn {x, y}, matrix -> Map.put_new(matrix, {x, y}, {false, true}) end)
  end

  defp place_data(codewords, matrix) do
    bits = Enum.flat_map(codewords, &byte_bits(&1, 8))
    {matrix, _bits} = place_data_bits(@size - 1, :up, matrix, bits)
    matrix
  end

  defp place_data_bits(x, _direction, matrix, bits) when x < 0 or bits == [], do: {matrix, bits}

  defp place_data_bits(6, direction, matrix, bits),
    do: place_data_bits(5, direction, matrix, bits)

  defp place_data_bits(x, direction, matrix, bits) do
    rows = if direction == :up, do: Enum.reverse(0..(@size - 1)), else: 0..(@size - 1)

    {matrix, bits} =
      Enum.reduce(rows, {matrix, bits}, fn y, {matrix, bits} ->
        Enum.reduce([x, x - 1], {matrix, bits}, fn column, {matrix, bits} ->
          cond do
            reserved?(matrix, column, y) ->
              {matrix, bits}

            bits == [] ->
              {matrix, bits}

            true ->
              [bit | rest] = bits
              dark? = bit == 1
              masked? = if rem(column + y, 2) == 0, do: !dark?, else: dark?
              {Map.put(matrix, {column, y}, {masked?, false}), rest}
          end
        end)
      end)

    place_data_bits(x - 2, flip_direction(direction), matrix, bits)
  end

  defp place_format(matrix) do
    bits = Enum.map(0..14, &Bitwise.band(Bitwise.bsr(format_bits(), &1), 1))

    [primary, secondary] = format_coordinates()

    [primary, secondary]
    |> Enum.flat_map(&Enum.zip(&1, bits))
    |> Enum.reduce(matrix, fn {{x, y}, bit}, matrix -> put_reserved(matrix, x, y, bit == 1) end)
  end

  defp format_bits do
    data = Bitwise.bsl(0b01, 3)
    remainder = Bitwise.bsl(data, 10)

    remainder =
      Enum.reduce(14..10//-1, remainder, fn bit, acc ->
        if Bitwise.band(acc, Bitwise.bsl(1, bit)) != 0 do
          Bitwise.bxor(acc, Bitwise.bsl(@format_generator, bit - 10))
        else
          acc
        end
      end)

    Bitwise.bxor(Bitwise.bor(Bitwise.bsl(data, 10), remainder), @format_mask)
  end

  defp format_coordinates do
    primary =
      Enum.map(0..5, &{8, &1}) ++
        [{8, 7}, {8, 8}, {7, 8}] ++
        Enum.map(9..14, &{14 - &1, 8})

    secondary =
      Enum.map(0..7, &{@size - 1 - &1, 8}) ++
        Enum.map(8..14, &{8, @size - 15 + &1})

    [primary, secondary]
  end

  defp reserved?(matrix, x, y), do: match?({_dark?, true}, Map.get(matrix, {x, y}))

  defp put_reserved(matrix, x, y, dark?) do
    if in_bounds?(x, y), do: Map.put(matrix, {x, y}, {dark?, true}), else: matrix
  end

  defp in_bounds?(x, y), do: x >= 0 and y >= 0 and x < @size and y < @size

  defp byte_bits(value, count) do
    (count - 1)..0//-1
    |> Enum.map(fn index -> Bitwise.band(Bitwise.bsr(value, index), 1) end)
  end

  defp bits_to_integer(bits) do
    Enum.reduce(bits, 0, fn bit, acc -> Bitwise.bsl(acc, 1) + bit end)
  end

  defp flip_direction(:up), do: :down
  defp flip_direction(:down), do: :up
end
