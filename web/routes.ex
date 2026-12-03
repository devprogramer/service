defmodule RoutesUk.Plug do
  @moduledoc """
    Роутер для запитів на "/uk.*"
  """
  def init(opts), do: opts
  def call(conn, opts), do: Routes.Router.call(conn, opts)
end

defmodule RoutesRu.Plug do
  @moduledoc """
    Роутер для запитів по замовчуванню "/.*"
  """
  def init(opts), do: opts
  def call(conn, opts), do: Routes.Router.call(conn, opts)
end

defmodule Routes.Router do
  use AutoserviceElixir.Web, :router

  pipeline :browser do
    plug(:accepts, ["html"])
    plug(:fetch_session)
    plug(:fetch_flash)
    plug(:fetch_cookies)
    plug(Lib.Locale)
    plug(Lib.Session)
    plug(Lib.EmptyParams)
  end

  pipeline :api do
    plug(:accepts, ["json"])
    plug(:fetch_cookies)
  end

  pipeline :authorized_api do
    plug(:accepts, ["json", "xml"])
    plug(:fetch_session)
    plug(:fetch_cookies)
    plug(Lib.Locale)
    plug(Lib.Session)
  end

  pipeline :xml_app do
    plug(:accepts, ["xml"])
    plug(Plug.Parsers, parsers: [:xml], pass: ["*/*"], xml_decoder: :xmerl_scan)
  end

  scope "/", AutoserviceElixir do
    pipe_through(:browser)


    # avtovikup
    get("/avtovikup/amp/", AutobuyoutController, :main_amp)
    get("/avtovikup/:rewrite/amp.html", AutobuyoutController, :final_amp)
    get("/avtovikup/:rewrite/amp/", AutobuyoutController, :search_amp)

    # feeds

  end

  scope "/autoservice/soap", AutoserviceElixir do
    pipe_through(:xml_app)
    post("/services", SoapController, :index)
  end
end
