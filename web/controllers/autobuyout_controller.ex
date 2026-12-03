defmodule AutoserviceElixir.AutobuyoutController do
  use AutoserviceElixir.Web, :controller

  require Lib.Cache

  alias AutoserviceElixir.LocationModel
  alias AutoserviceElixir.AutobuyoutModel
  alias AutoserviceElixir.SeoModel
  alias AutoserviceElixir.UserModel
  alias Lib.Cache
  alias Lib.Format

  def final_amp(conn, params) do
    user = get_session(conn, :user)
    lang_id = conn.i18n.lang_id
    lang_prefix = conn.i18n.lang_prefix

    autobuyout_id = params["rewrite"]

    autobuyout =
      case autobuyout_id |> AutobuyoutModel.getAutobuyout() |> Cache.wrap(:timer.hours(1)) do
        nil -> nil
        [] -> nil
        data -> data
      end

    if autobuyout do
      seo_task = Task.async(fn -> 330 |> SeoModel.getSeo(lang_id) |> Cache.wrap() end)
      state_links = Task.async(fn -> lang_id |> AutobuyoutModel.getStatesLinks() |> Cache.wrap() end)
      marks_task = Task.async(fn -> autobuyout["autovikup_id"] |> AutobuyoutModel.getMarks() |> Cache.wrap() end)

      autobuyout =
        case autobuyout["phones"] do
          phones when phones == nil or phones == "" ->
            Map.merge(autobuyout, %{
              "phones" =>
                case autobuyout["user_id"] |> UserModel.getUserPhones() |> Cache.wrap(:timer.hours(1)) do
                  nil ->
                    nil

                  [] ->
                    nil

                  data ->
                    data
                    |> Enum.map(fn el -> %{"phone" => el["phone"] |> Format.phone()} end)
                end
            })

          _ ->
            autobuyout
            |> Map.merge(%{
              "phones" =>
                autobuyout["phones"]
                |> String.split(",")
                |> Enum.map(fn el -> %{"phone" => el |> String.split(";") |> List.last()} end)
            })
        end

      city_locative =
        case autobuyout["state_id"] |> LocationModel.getStatesDeclantions(lang_id) |> Cache.wrap(:timer.hours(1)) do
          nil -> if lang_id == "4", do: "Україні", else: "Украине"
          [] -> if lang_id == "4", do: "Україні", else: "Украине"
          data -> data |> Map.get("locative")
        end

      replace_seo = %{
        "autobuyout_name" => autobuyout["title"],
        "autobuyout_eng" => autobuyout["eng"],
        "city_locative" => city_locative
      }

      seo =
        seo_task
        |> Task.await()
        |> SeoModel.makeSeo(replace_seo, lang_prefix)

      render(conn, "amp/final.amp.html", %{
        layout: {AutoserviceElixir.LayoutView, "amp.html"},
        user: user,
        lang_id: lang_id,
        lang_prefix: lang_prefix,
        canonical: conn.request_path |> String.replace("/amp", ""),
        page: "autobuyout_final",
        amp_seo: seo,
        autobuyout: autobuyout,
        marks: Task.await(marks_task),
        state_links: Task.await(state_links),
        initial_state: %{}
      })
    else
      conn
      |> send_resp(404, "404 - Not Found\nA")
    end
  end

  def search_amp(conn, params) do
    lang_id = conn.i18n.lang_id

    city = params["rewrite"] |> LocationModel.getAutobuyoutStateByName() |> Cache.wrap()

    if city do
      state = city["id"] |> LocationModel.getStatesDeclantions(lang_id) |> Cache.wrap()
      replace_map = %{"city_locative" => state["locative"]}
      canonical = "/avtovikup/#{state["eng"]}/"

      main_amp(conn, params, %{"state_id" => city["id"]}, canonical, replace_map, 186)
    else
      conn
      |> send_resp(404, "404 - Not Found\nA")
    end
  end

  def main_amp(conn, _params, parsed_params \\ %{}, canonical \\ "/avtovikup/", replace_map \\ %{}, seo_category \\ 185) do
    user = get_session(conn, :user)
    lang_id = conn.i18n.lang_id
    lang_prefix = conn.i18n.lang_prefix

    seo_task = Task.async(fn -> seo_category |> SeoModel.getSeo(lang_id) |> Cache.wrap() end)
    state_links = Task.async(fn -> lang_id |> AutobuyoutModel.getStatesLinks() |> Cache.wrap() end)

    {autobuyout_all_states, autobuyout_one_state} =
      parsed_params
      |> AutobuyoutModel.search()
      |> Cache.wrap(:timer.minutes(10))
      |> Enum.split_with(&(&1["state_id"] == 0))

    autobuyout_sorted =
      if Enum.count(autobuyout_one_state) > 0 do
        offset_by_time = trunc((DateTime.utc_now() |> DateTime.to_unix()) / (60 * 15))
        offset = offset_by_time - 1 - trunc((offset_by_time - 1) / length(autobuyout_one_state)) * length(autobuyout_one_state) + 1

        autobuyout_one_state
        |> Enum.slice(offset, length(autobuyout_one_state))
        |> Enum.concat(Enum.slice(autobuyout_one_state, 0, offset))
      else
        []
      end

    autobuyouts =
      (autobuyout_all_states ++ autobuyout_sorted)
      |> Enum.map(fn
        autobuyout ->
          case autobuyout["phones"] do
            phones when phones == nil or phones == "" ->
              Map.merge(autobuyout, %{
                "phones" =>
                  case autobuyout["user_id"] |> UserModel.getUserPhones() |> Cache.wrap(:timer.minutes(10)) do
                    nil ->
                      nil

                    [] ->
                      nil

                    data ->
                      data
                      |> Enum.map(fn el -> %{"phone" => el["phone"] |> Format.phone()} end)
                  end
              })

            _ ->
              autobuyout
              |> Map.merge(%{
                "phones" =>
                  autobuyout["phones"]
                  |> String.split(",")
                  |> Enum.map(fn el -> %{"phone" => el |> String.split(";") |> List.last()} end)
              })
          end
      end)

    seo = seo_task |> Task.await() |> SeoModel.makeSeo(replace_map, lang_prefix)

    render(conn, "amp/main.amp.html", %{
      layout: {AutoserviceElixir.LayoutView, "amp.html"},
      user: user,
      lang_id: lang_id,
      lang_prefix: lang_prefix,
      page: "autobuyout",
      amp_seo: seo,
      canonical: canonical,
      parsed_params: parsed_params,
      autobuyouts: autobuyouts,
      state_links: Task.await(state_links),
      initial_state: %{}
    })
  end
end
