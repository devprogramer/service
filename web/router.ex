defmodule AutoserviceElixir.Router do
  use AutoserviceElixir.Web, :router
  @moduledoc false

  forward("/wobserver", Wobserver.Web.Router)

  scope "/uk/" do
    forward("/", RoutesUk.Plug)
  end

  scope "/" do
    forward("/", RoutesRu.Plug)
  end
end
