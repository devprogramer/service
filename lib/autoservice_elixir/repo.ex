defmodule AutoserviceElixir.Repo do


  use Ecto.Repo,
    otp_app: :autoservice_elixir,
    adapter: Ecto.Adapters.MyXQL
end
