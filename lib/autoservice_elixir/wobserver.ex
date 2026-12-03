defmodule Lib.Wobserver do
  @moduledoc """
      Модуль для роботи Wobserver в кластері
  """

  def get_local_ip do
    case :inet.getif() do
      {:ok, [{{_, _, _, _} = ip, _, _} | _]} -> Lib.Format.ip2string(ip)
      _ -> "127.0.0.1"
    end
  end

  def discover() do
    [
      %{
        name: Node.self(),
        host: get_local_ip(),
        port: System.get_env("PORT"),
        local?: true
      }
      | Node.list()
        |> Enum.map(
          &%{
            name: &1,
            host: :rpc.call(&1, Lib.Wobserver, :get_local_ip, []),
            port: :rpc.call(&1, System, :get_env, ["PORT"]),
            local?: false
          }
        )
    ]
  end
end
