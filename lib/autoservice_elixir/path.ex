defmodule Lib.Path do
  @moduledoc """
    Модуль для роботи із роутами
  """
  def get(module, route, router_params \\ [], query_params \\ []) do
    apply(
      Routes.Router.Helpers,
      :"#{module}_path",
      [AutoserviceElixir.Endpoint | [route | List.wrap(router_params)]] ++ [query_params]
    )
  end
end
