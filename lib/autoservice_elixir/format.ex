defmodule Lib.Format do

  def format(num) do
    "#{num}"
    |> String.split(~r/(?=(?:\d{3})+$)/)
    |> Enum.join(" ")
  end

  def marketing(number) when is_float(number) do
    number
    |> round
    |> marketing
  end

  def marketing(number) do
    input = "#{number}" |> String.replace(~r/\D/, "")
    num = if String.length(input) > 0, do: input |> String.to_integer(), else: 0
    percision = round(:math.pow(10, String.length(input) - 2))

    cond do
      num < 1000 ->
        input

      num < 10_000 ->
        format(round(Float.floor(num / percision) * percision)) <> "+"

      num > 100_000 && num < 1_000_000 ->
        format(round(Float.floor(num / percision / 5) * percision * 5)) <> "+"

      true ->
        format(round(Float.floor(num / percision * 2) * percision / 2)) <> "+"
    end
  end

  @doc """
    Форматування телефону
    ## Examples
      iex> Lib.Format.phone_normalizer("+067-123-44-55", 1)
      "(067) 123-44-55"
  """
  def phone_normalizer(phones, city_id) do
    mobile_operators = [
      "098",
      "093",
      "099",
      "096",
      "095",
      "094",
      "092",
      "091",
      "068",
      "066",
      "063",
      "039",
      "067",
      "050",
      "097",
      "978",
      "926",
      "916",
      "988",
      "918",
      "917",
      "073"
    ]

    regions = 1..25

    p_1 = String.replace(phones, ~r/[^0-9]/, "")
    p_2 = String.slice(p_1, abs(10 - String.length(p_1))..String.length(p_1))
    code1 = String.slice(p_2, 0..4)
    code2 = String.slice(p_2, 0..3)
    code3 = String.slice(p_2, 0..2)

    cond do
      Enum.member?(mobile_operators, code3) ->
        "(#{code3}) #{String.slice(p_2, 3..5)}-#{String.slice(p_2, 6..7)}-#{String.slice(p_2, 8..9)}"

      city_id == 10 || city_id == 12 ->
        "(#{code3}) #{String.slice(p_2, 3..5)}-#{String.slice(p_2, 6..7)}-#{String.slice(p_2, 8..9)}"

      Enum.member?(regions, city_id) ->
        "(#{code2}) #{String.slice(p_2, 4..6)}-#{String.slice(p_2, 7..10)}"

      true ->
        "(#{code1}) #{String.slice(p_2, 5..5)}-#{String.slice(p_2, 6..7)}-#{String.slice(p_2, 8..9)}"
    end
  end

  def phone(phone) do
    phone
    |> String.trim()
    |> String.replace(~r/([^(]*)[ (]*(0\d{2})[-) ]*(\d{2,3})[- ]*(\d{2})[- ]*(\d{2,3})$/, "\\1 (\\2) \\3-\\4-\\5")
    |> String.trim()
  end

  def date2termLight(date_string, time_string \\ "00:00:00", delimiter \\ "<br>"), do: date2term(date_string, time_string, delimiter, true)

  def date2term(date_string, time_string \\ "00:00:00", delimiter \\ " в ", light \\ false) do
    case Date.from_iso8601(date_string) do
      {:ok, _} ->
        time_string = String.slice(time_string, 0..4)
        date = Date.from_iso8601!(date_string)
        days = Timex.diff(Timex.today(), date, :days)

        cond do
          light ->
            cond do
              days < 1 ->
                Gettext.gettext(AutoserviceElixir.Gettext, "сегодня") <> delimiter <> "#{time_string}"

              days < 2 ->
                Gettext.gettext(AutoserviceElixir.Gettext, "вчера") <> delimiter <> "#{time_string}"

              true ->
                "#{String.pad_leading("#{date.day}", 2, "0")}-#{String.pad_leading("#{date.month}", 2, "0")}-#{date.year}#{delimiter}#{time_string}"
            end

          days < 1 ->
            Gettext.gettext(AutoserviceElixir.Gettext, "сегодня") <> delimiter <> "#{time_string}"

          days < 2 ->
            Gettext.gettext(AutoserviceElixir.Gettext, "вчера") <> delimiter <> "#{time_string}"

          days < 7 ->
            case Timex.weekday(date) do
              1 ->
                Gettext.gettext(AutoserviceElixir.Gettext, "в понедельник") <> delimiter <> "#{time_string}"

              2 ->
                Gettext.gettext(AutoserviceElixir.Gettext, "во вторник") <> delimiter <> "#{time_string}"

              3 ->
                Gettext.gettext(AutoserviceElixir.Gettext, "в среду") <> delimiter <> "#{time_string}"

              4 ->
                Gettext.gettext(AutoserviceElixir.Gettext, "в четверг") <> delimiter <> "#{time_string}"

              5 ->
                Gettext.gettext(AutoserviceElixir.Gettext, "в пятницу") <> delimiter <> "#{time_string}"

              6 ->
                Gettext.gettext(AutoserviceElixir.Gettext, "в субботу") <> delimiter <> "#{time_string}"

              7 ->
                Gettext.gettext(AutoserviceElixir.Gettext, "в воскресенье") <> delimiter <> "#{time_string}"
            end

          days < 30 ->
            "#{String.pad_leading("#{date.day}", 2, "0")}-#{String.pad_leading("#{date.month}", 2, "0")}-#{date.year}"

          days < 365 ->
            month_cnt = round(days / 30)

            case month_cnt do
              1 -> "#{month_cnt}" <> " " <> Gettext.gettext(AutoserviceElixir.Gettext, "месяц")
              2 -> "#{month_cnt}" <> " " <> Gettext.gettext(AutoserviceElixir.Gettext, "месяца")
              3 -> "#{month_cnt}" <> " " <> Gettext.gettext(AutoserviceElixir.Gettext, "месяца")
              4 -> "#{month_cnt}" <> " " <> Gettext.gettext(AutoserviceElixir.Gettext, "месяца")
              12 -> Gettext.gettext(AutoserviceElixir.Gettext, "год")
              _ -> "#{month_cnt}" <> " " <> Gettext.gettext(AutoserviceElixir.Gettext, "месяцев")
            end

          true ->
            years_cnt = Integer.floor_div(days, 365)
            month_cnt = Integer.floor_div(days - 365 * years_cnt, 30)

            if years_cnt < 5 do
              cond do
                years_cnt < 2 ->
                  "#{years_cnt}" <> " " <> Gettext.gettext(AutoserviceElixir.Gettext, "год")

                years_cnt < 5 ->
                  "#{years_cnt}" <> " " <> Gettext.gettext(AutoserviceElixir.Gettext, "года")

                true ->
                  "#{years_cnt}" <> " " <> Gettext.gettext(AutoserviceElixir.Gettext, "лет")
              end <>
                case month_cnt do
                  0 ->
                    ""

                  1 ->
                    " " <>
                      Gettext.gettext(AutoserviceElixir.Gettext, "и") <>
                      " " <> "#{month_cnt}" <> " " <> Gettext.gettext(AutoserviceElixir.Gettext, "месяц")

                  2 ->
                    " " <>
                      Gettext.gettext(AutoserviceElixir.Gettext, "и") <>
                      " " <> "#{month_cnt}" <> " " <> Gettext.gettext(AutoserviceElixir.Gettext, "месяца")

                  3 ->
                    " " <>
                      Gettext.gettext(AutoserviceElixir.Gettext, "и") <>
                      " " <> "#{month_cnt}" <> " " <> Gettext.gettext(AutoserviceElixir.Gettext, "месяца")

                  4 ->
                    " " <>
                      Gettext.gettext(AutoserviceElixir.Gettext, "и") <>
                      " " <> "#{month_cnt}" <> " " <> Gettext.gettext(AutoserviceElixir.Gettext, "месяца")

                  _ ->
                    " " <>
                      Gettext.gettext(AutoserviceElixir.Gettext, "и") <>
                      " " <> "#{month_cnt}" <> " " <> Gettext.gettext(AutoserviceElixir.Gettext, "месяцев")
                end
            else
              " " <>
                Gettext.gettext(AutoserviceElixir.Gettext, "больше") <> " 5 " <> Gettext.gettext(AutoserviceElixir.Gettext, "лет")
            end
        end

      {:error, _} ->
        "0000-00-00"
    end
  end

  def getMonthName(month, lang_id \\ 2) do
    m =
      if lang_id == 4 || lang_id == "4" do
        %{
          1 => "Січня",
          2 => "Лютого",
          3 => "Березня",
          4 => "Квітня",
          5 => "Травня",
          6 => "Червня",
          7 => "Липня",
          8 => "Серпня",
          9 => "Вересня",
          10 => "Жовтня",
          11 => "Листопада",
          12 => "Грудня"
        }
      else
        %{
          1 => "Января",
          2 => "Февраля",
          3 => "Марта",
          4 => "Апреля",
          5 => "Мая",
          6 => "Июня",
          7 => "Июля",
          8 => "Августа",
          9 => "Сентября",
          10 => "Октября",
          11 => "Ноября",
          12 => "Декабря"
        }
      end

    m[month]
  end

  def datext(num, one, two, many) do
    numeric = abs(num)

    cond do
      rem(numeric, 100) == 1 || (rem(numeric, 100) > 20 && rem(numeric, 10) == 1) -> one
      rem(numeric, 100) == 2 || (rem(numeric, 100) > 20 && rem(numeric, 10) == 2) -> two
      rem(numeric, 100) == 3 || (rem(numeric, 100) > 20 && rem(numeric, 10) == 3) -> two
      rem(numeric, 100) == 4 || (rem(numeric, 100) > 20 && rem(numeric, 10) == 4) -> two
      true -> many
    end
  end

  def to_bool(0), do: false
  def to_bool(""), do: false
  def to_bool("0"), do: false
  def to_bool([]), do: false
  def to_bool(any) when is_integer(any), do: any !== 0
  def to_bool(any) when is_float(any), do: any != 0
  def to_bool(any), do: !!any

  def to_boolean_int("0"), do: to_boolean_int(0)
  def to_boolean_int(any, :value), do: to_boolean_int(any, any)
  def to_boolean_int(any, default_true \\ 1, default_false \\ 0), do: (to_bool(any) && to_int(default_true)) || to_int(default_false)

  def datedot(date_string) do
    date_string
    |> String.slice(0..9)
    |> String.split("-")
    |> Enum.reverse()
    |> Enum.join(".")
  end

  def to_int(true), do: 1
  def to_int(any) when is_integer(any), do: any
  def to_int(any) when is_float(any), do: round(any)

  def to_int(any) when is_binary(any) do
    case Float.parse(any) do
      {val, _} -> to_int(val)
      other -> to_int(other)
    end
  end

  def to_int([any | _]), do: to_int(any)
  def to_int(%{"0" => any}), do: to_int(any)
  def to_int(any) when is_map(any), do: (Decimal.decimal?(any) && Decimal.to_integer(any)) || 0
  def to_int(_), do: 0

  def date2format(date_string, lang_id) do
    case Date.from_iso8601(date_string) do
      {:ok, date} ->
        "#{date.day} #{getMonthName(date.month, lang_id)} #{
          if date.year < DateTime.utc_now().year do
            date.year
          else
          end
        }"
        |> String.trim()

      {:error, _} ->
        ""
    end
  end

  def shrot_phone_format(shrot) do
    case shrot["substitute_phones"] && length(shrot["substitute_phones"]) > 0 do
      true ->
        shrot["substitute_phones"] |> Enum.map(&%{"phone" => &1})

      _ ->
        phone_format(shrot)
    end
  end

  def phone_format(shrot) do
    "#{shrot["phones"]}"
    |> String.split(",")
    |> Enum.map(fn phone ->
      if String.length(phone) > 8 do
        case String.split(phone, ":") do
          [number, name] ->
            %{"phone" => phone_normalizer(number, shrot["state_id"]), "name" => name}

          x ->
            %{
              "phone" =>
                x
                |> List.wrap()
                |> List.first()
                |> phone_normalizer(shrot["state_id"])
            }
        end
      end
    end)
    |> Enum.filter(& &1)
    |> Enum.map(fn el ->
      case el["name"] do
        "" -> %{"phone" => el["phone"]}
        _ -> %{"name" => el["name"], "phone" => el["phone"]}
      end
    end)
  end

  @spec ip2string(ip :: {integer, integer, integer, integer}) :: String.t()
  def ip2string(ip) do
    ip
    |> Tuple.to_list()
    |> Enum.join(".")
  end

  @doc """
  ## Examples
      iex> Lib.Format.string2ip "213.95.148.61"
      {213,95,148,61}
  """
  def string2ip(str) do
    str
    |> String.split(".")
    |> Enum.map(fn el -> String.to_integer(el) end)
    |> List.to_tuple()
  end

  @doc """
  ## Examples
      iex> Lib.Format.ip2long {213,95,148,61}
      3579810877
  """
  def ip2long({p1, p2, p3, p4}) do
    p4 + p3 * 256 + p2 * 256 * 256 + p1 * 256 * 256 * 256
  end

  @doc """
  ## Examples
      iex> Lib.Format.long2ip 3579810877
      {213, 95, 148, 61}
  """
  @spec long2ip(number :: integer | float) :: {integer, integer, integer, integer}
  def long2ip(number) do
    {
      rem(div(number, 256 * 256 * 256), 256),
      rem(div(number, 256 * 256), 256),
      rem(div(number, 256), 256),
      rem(number, 256)
    }
  end

  @doc """
  ## Examples
      iex> Lib.Format.to_integer_list [1,"2","t",[4]]
      [1,2,4]
  """
  @spec to_integer_list(list :: list) :: list
  def to_integer_list(list) do
    list
    |> List.wrap()
    |> List.flatten()
    |> Enum.map(
      &case Integer.parse("#{&1}") do
        {i, _} -> i
        _ -> nil
      end
    )
    |> Enum.filter(& &1)
  end

  def time_offset() do
    time_offset("#{Date.utc_today()}")
  end

  @doc """
  ## Examples
      iex> "2019-03-31" |>  Lib.Format.time_offset
      10800
  """
  def time_offset(date) do
    time_str =
      if "#{date}" |> String.length() == 10 do
        "#{date} 00:00:00"
      else
        date
      end

    case "#{time_str}Z" |> DateTime.from_iso8601() do
      {:ok, time, _} ->
        next_month =
          case time |> DateTime.to_unix() |> Kernel.+((7 - (time |> Date.day_of_week())) * 24 * 3600) |> DateTime.from_unix() do
            {:ok, time2} -> time2.month
            _ -> time.month
          end

        near_sun_in_month =
          case time |> DateTime.to_unix() |> Kernel.+((14 - (time |> Date.day_of_week())) * 24 * 3600) |> DateTime.from_unix() do
            {:ok, time2} -> time2.month
            _ -> time.month
          end

        cond do
          time.month > 10 || (time.month == 10 && time |> Date.day_of_week() |> Kernel.<(7) && next_month == 11) ||
              (time.month == 10 && time |> Date.day_of_week() |> Kernel.==(7) && next_month == 10 && near_sun_in_month == 11) ->
            2

          time.month > 3 || (time.month == 3 && time |> Date.day_of_week() |> Kernel.<(7) && next_month == 4) ||
              (time.month == 3 && time |> Date.day_of_week() |> Kernel.==(7) && next_month == 3 && near_sun_in_month == 4) ->
            3

          true ->
            2
        end
        |> Kernel.*(3600)

      _ ->
        2 * 3600
    end
  end

  @spec generateCode(length :: integer, base :: :numbers | :upper | :lower | :all) :: String.t()
  def generateCode(length \\ 6, base \\ :numbers) do
    case base do
      :numbers ->
        1..length
        |> Enum.map(fn _ ->
          Enum.random(1..9)
        end)
        |> Enum.join()

      :upper ->
        length
        |> :crypto.strong_rand_bytes()
        |> Base.encode32(case: :upper)
        |> binary_part(0, length)

      :lower ->
        length
        |> :crypto.strong_rand_bytes()
        |> Base.encode32(case: :lower)
        |> binary_part(0, length)

      _ ->
        chars = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"

        1..length
        |> Enum.map_join(fn _ ->
          String.at(
            chars,
            :rand.uniform(String.length(chars)) - 1
          )
        end)
    end
  end

  def md5(str) do
    secure_key =
      :crypto.hash(:md5, "#{str}")
      |> Base.encode16()
      |> String.downcase()
  end
end
