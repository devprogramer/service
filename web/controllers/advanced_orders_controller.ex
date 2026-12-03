defmodule AutoserviceElixir.AdvancedOrdersController do
  use AutoserviceElixir.Web, :controller
  alias AutoserviceElixir.AdvancedOrdersModel
  alias AutoserviceElixir.MainModel
  alias AutoserviceElixir.AutoshrotModel
  alias AutoserviceElixir.LocationModel
  alias AutoserviceElixir.MarksModel
  alias AutoserviceElixir.ModelsModel
  alias AutoserviceElixir.ApiModel
  alias AutoserviceElixir.NotificationModel

  alias Lib.Task
  alias Lib.Format

  def order_status(conn, params) do
    user = get_session(conn, :user)
    lang_id = conn.i18n.lang_id
    lang_prefix = conn.i18n.lang_prefix

    code =
      if params["tracking_id"] do
        params["tracking_id"]
        |> String.slice(0, 6)
        |> Format.to_int()
      else
        0
      end

    order_id =
      if params["tracking_id"] && params["tracking_id"] |> String.length() > 6 do
        params["tracking_id"]
        |> String.slice(6, String.length(params["tracking_id"]) - 6)
        |> Format.to_int()
      else
        0
      end

    {order, autorazborki, count} =
      if AdvancedOrdersModel.getOrdersByCode(order_id, code) do
        order = AdvancedOrdersModel.getOrder(order_id, lang_id)

        {:ok, autorazborki, count} = AdvancedOrdersModel.getAutorazborkaOpenOrder(order_id, lang_id)

        {order, autorazborki, count}
      else
        {nil, [], 0}
      end

    {etalon_marka_id, etalon_model_id} = ApiModel.getEtalonMarksModels(%{"marka_id" => order["marka_id"], "model_id" => order["model_id"]})

    render(conn, "order_status.html", %{
      user: user,
      lang_id: lang_id,
      lang_prefix: lang_prefix,
      base_css: true,
      page: "order_status",
      order: order,
      autorazborki: autorazborki,
      count: count,
      img_ext: AutoshrotModel.getImageExt(conn.headers),
      robots: "NOINDEX, FOLLOW",
      seo: %{
        "title" => Gettext.gettext(AutoserviceElixir.Gettext, "Статус заявки на запчасть - все авторазборки Украины"),
        "description" => Gettext.gettext(AutoserviceElixir.Gettext, "Статус заявки на запчасть  - все авторазборки Украины")
      },
      tracking_id: params["tracking_id"],
      initial_state: %{
        page: "order_status",
        lang_prefix: lang_prefix,
        shrots: autorazborki,
        etalon_marka_id: etalon_marka_id,
        etalon_model_id: etalon_model_id,
        params: %{
          "marka_id" => order["marka_id"],
          "model_id" => order["model_id"]
        }
      }
    })
  end

  def profile_edit(conn, params) do
    user = get_session(conn, :user)
    lang_id = conn.i18n.lang_id
    lang_prefix = conn.i18n.lang_prefix

    if user do
      {:ok, profile} = AdvancedOrdersModel.getUserProfile(user["user_id"], params["profile_id"])

      categories_task = Task.async(fn -> MainModel.getCategories(lang_id) end)
      marks_task = Task.async(fn -> MarksModel.getMarksAutoshrot(profile["category"]) end)
      models_task = Task.async(fn -> ModelsModel.getModels(profile["marka_id"]) end)
      spare_category_task = Task.async(fn -> AutoshrotModel.getSparesCategories(lang_id) end)
      states_task = Task.async(fn -> LocationModel.getStates(lang_id) end)

      conn = put_layout(conn, false)

      render(conn, "profile_edit.html", %{
        user: user,
        lang_id: lang_id,
        lang_prefix: lang_prefix,
        states: Task.await(states_task),
        categories: Task.await(categories_task),
        spare_category: Task.await(spare_category_task),
        marks: Task.await(marks_task),
        models: Task.await(models_task),
        profile: profile,
        p_models:
          if profile["models"] do
            profile["models"] |> Enum.map(fn m -> m["model_id"] end)
          else
            []
          end,
        p_states:
          if profile["states"] do
            profile["states"] |> Enum.map(fn m -> m["state_id"] end)
          else
            []
          end,
        p_spares:
          if profile["spares_category"] do
            profile["spares_category"] |> Enum.map(fn m -> m["subcategory_id"] end)
          else
            []
          end
      })
    else
      conn
      |> send_resp(404, "404 - Not Found\naaaa")
    end
  end

  def profile_save(conn, params) do
    user = get_session(conn, :user)
    # lang_id = conn.i18n.lang_id
    # conn.i18n.lang_prefix

    if user do
      status =
        if Format.to_int(params["category"]) > 0 || Format.to_int(params["marka_id"]) > 0 do
          AdvancedOrdersModel.saveProfile(user["user_id"], params)
          "ok"
        else
          "empty_fields"
        end

      conn
      |> put_status(200)
      |> json(%{status: status})
    else
      conn
      |> send_resp(404, "404 - Not Found\naaaa")
    end
  end

  def profiles(conn, params) do
    user = get_session(conn, :user)
    lang_id = conn.i18n.lang_id
    lang_prefix = conn.i18n.lang_prefix

    if user do
      page = Format.to_int(params["page"])

      params =
        params
        |> Map.put(
          "page",
          if page > 0 do
            page
          else
            1
          end
        )

      profiles_task = Task.async(fn -> AdvancedOrdersModel.getProfiles(user["user_id"], lang_id, params["page"]) end)
      orders_new_count_task = Task.async(fn -> AdvancedOrdersModel.getOrdersCount(user["user_id"], 0) end)
      options_task = Task.async(fn -> AdvancedOrdersModel.getOptions(user["user_id"]) end)

      {profiles, count} = Task.await(profiles_task)
      count_new = Task.await(orders_new_count_task)

      render(conn, "profiles.html", %{
        layout: {AutoserviceElixir.LayoutView, "cabinet.html"},
        base_css: true,
        user: user,
        lang_id: lang_id,
        lang_prefix: lang_prefix,
        page: "profiles",
        profiles: profiles,
        orders_new_count: count_new,
        paginator: MainModel.getPaginator(params["page"], round(Float.ceil(count / 10)), 7, "..."),
        params: params,
        options: Task.await(options_task),
        user_tags: 1,
        initial_state: %{
          lang_prefix: lang_prefix,
          page: page
        }
      })
    else
      conn
      |> Phoenix.Controller.redirect(to: "#{lang_prefix}/login.html")
      |> halt
    end
  end

  def profileoptions(conn, params) do
    user = get_session(conn, :user)

    if user do
      res = AdvancedOrdersModel.saveOptions(user["user_id"], params)

      conn
      |> put_status(200)
      |> json(%{
        status:
          if res do
            "ok"
          else
            "error"
          end
      })
    else
      conn
      |> send_resp(404, "404 - Not Found\naaaa")
    end
  end

  def orders(conn, params) do
    user = get_session(conn, :user)
    lang_id = conn.i18n.lang_id
    lang_prefix = conn.i18n.lang_prefix
    limit = 10

    if user do
      if AutoshrotModel.getActive(user["user_id"]) do
        page = Format.to_int(params["page"])

        params =
          params
          |> Map.put("page", (page > 0 && page) || 1)
          |> Map.put("viewed", Format.to_int(params["viewed"]))

        orders_new_count_task = Task.async(fn -> AdvancedOrdersModel.getOrdersCount(user["user_id"]) end)
        orders_archived_count_task = Task.async(fn -> AdvancedOrdersModel.getOrdersCount(user["user_id"], 1) end)
        orders = AdvancedOrdersModel.getOrders(user["user_id"], lang_id, params["viewed"], params["page"])
        count_new = Task.await(orders_new_count_task)
        count_archived = Task.await(orders_archived_count_task)

        count =
          case params["viewed"] == 1 do
            true -> count_archived
            _ -> count_new
          end

        render(conn, "orders.html", %{
          layout: {AutoserviceElixir.LayoutView, "cabinet.html"},
          base_css: true,
          user: user,
          lang_id: lang_id,
          lang_prefix: lang_prefix,
          page: "advanced_orders",
          orders: orders,
          params: params,
          query: ["viewed"] |> Enum.map(&"#{&1}=#{params[&1]}") |> Enum.join("&"),
          limit: limit,
          count: Format.to_int(count),
          count_new: count_new,
          count_archived: count_archived,
          paginator: MainModel.getPaginator(params["page"], round(Float.ceil(Format.to_int(count) / 10)), 7, "..."),
          initial_state: %{
            params: params
          }
        })
      else
        conn
        |> Phoenix.Controller.redirect(to: "#{lang_prefix}/avtorazborka/custom_packages.html")
        |> halt
      end
    else
      conn
      |> Phoenix.Controller.redirect(to: "#{lang_prefix}/login.html")
      |> halt
    end
  end

  def vieworder(conn, params) do
    user = get_session(conn, :user)

    answer = (params["answer"] && Regex.replace(~r/\s\d{10}/, Regex.replace(~r/\s38/, params["answer"], " "), "")) |> String.trim() || ""

    if user do
      status =
        if AutoshrotModel.getActive(user["user_id"]) do
          res = AdvancedOrdersModel.payOrderPhone(params["offer_id"], answer, user["user_id"])

          %{
            "status" =>
              if res["phone"] do
                NotificationModel.sendAnswerOrder(res["phone"], user["user_id"], "#{res["code"]}#{params["offer_id"]}")
                1
              else
                0
              end,
            "phone" => res["phone"]
          }
        else
          %{"status" => 6, "phone" => nil}
        end

      conn
      |> put_status(200)
      |> json(status)
    else
      conn
      |> send_resp(404, "404 - Not Found")
    end
  end

  def removeorder(conn, params) do
    user = get_session(conn, :user)

    if user do
      AdvancedOrdersModel.delOrder(user["user_id"], params["offer_id"])

      count = AdvancedOrdersModel.getOrdersCount(user["user_id"], Format.to_int(params["viewed"]))

      conn
      |> put_status(200)
      |> json(%{status: "ok", count: count})
    else
      conn
      |> send_resp(404, "404 - Not Found\naaaa")
    end
  end

  def removeprofile(conn, params) do
    user = get_session(conn, :user)

    if user do
      AdvancedOrdersModel.delProfiles(user["user_id"], params["profile_id"])

      {:ok, count} = AdvancedOrdersModel.getProfilesCount(user["user_id"])

      conn
      |> put_status(200)
      |> json(%{status: "ok", count: count})
    else
      conn
      |> send_resp(404, "404 - Not Found\naaaa")
    end
  end

  def stopprofile(conn, params) do
    user = get_session(conn, :user)

    if user do
      AdvancedOrdersModel.stopProfiles(user["user_id"], params["profile_id"])

      conn
      |> put_status(200)
      |> json(%{status: "ok", count: 0})
    else
      conn
      |> send_resp(404, "404 - Not Found\naaaa")
    end
  end
end
