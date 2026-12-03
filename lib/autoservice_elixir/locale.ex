defmodule Lib.Locale do

  def init(_), do: nil

  def call(conn, _) do
    conn = Map.put(conn, :headers, Enum.into(conn.req_headers, %{}))

    {locale, lang_id, lang_prefix} =
      if String.slice(conn.request_path, 0..3) == "/uk/" do
        {"uk", "4", "/uk"}
      else
        if conn.query_params["lang_id"] do
          case conn.query_params["lang_id"] do
            "4" -> {"uk", "4", "/uk"}
            _ -> {"ru", "2", ""}
          end
        else
          if conn.headers["accept-language"] do
            case conn.headers["accept-language"] do
              "uk" -> {"uk", "4", "/uk"}
              _ -> {"ru", "2", ""}
            end
          else
            {"ru", "2", ""}
          end
        end
      end

    Gettext.put_locale(AutoserviceElixir.Gettext, locale)

    conn
    |> Map.put(:i18n, %{
      locale: locale,
      lang_id: lang_id,
      lang_prefix: lang_prefix
    })
  end
end
