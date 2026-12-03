use Mix.Config

config :autoservice_elixir, AutoserviceElixir.Endpoint,
  http: [port: 4001, acceptors: 500],
  # http: [port: {:system, "PORT"}, acceptors: 500],
  debug_errors: true,
  code_reloader: true,
  cache_static_lookup: false,
  check_origin: false,
  watchers: [
    npm: ["run", "watch"]
  ],
  live_reload: [
    patterns: [
      ~r{priv/static/.*(js|css|png|jpeg|jpg|gif|svg|wsdl)$},
      ~r{priv/gettext/.*(po)$},
      ~r{web/views/.*(ex)$},
      ~r{web/templates/.*(eex)$}
    ]
  ]

# Do not include metadata nor timestamps in development logs
config :logger, :console, format: "[$level] $message\n"
# config :logger, level: :error

# Set a higher stacktrace during development. Avoid configuring such
# in production as building large stacktraces may be expensive.
config :phoenix, :stacktrace_depth, 20

# Configure your database
config :autoservice_elixir, AutoserviceElixir.Repo,
  adapter: Ecto.Adapters.MySQL,
  username: "",
  password: "",
  database: "",
  hostname: "",
  port: 3306,
  pool_size: 3


config :mariaex,
  default_repo: AutoserviceElixir.Repo2

config :autoservice_elixir,
  templates: "web/templates",
  env: :dev,

config :libcluster,
  topologies: [
    newauto_elixir: [
      strategy: Cluster.Strategy.Epmd,
      config: [
        hosts: [
          :"a@autoservice-elixir",
          :"b@autoservice-elixir"
        ]
      ]
    ]
  ]
