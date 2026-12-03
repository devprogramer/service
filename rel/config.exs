
Path.join(["rel", "plugins", "*.exs"])
|> Path.wildcard()
|> Enum.map(&Code.eval_file(&1))

use Mix.Releases.Config,
    default_release: :default,
    default_environment: Mix.env()


environment :dev do
  set dev_mode: true
  set include_erts: false
  set cookie: :""
end



release :autoservice_elixir do
  set version: current_version(:autoservice_elixir)
  set applications: [
    :runtime_tools
  ]
end
