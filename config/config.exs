# This file is responsible for configuring your application
# and its dependencies with the aid of the Mix.Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.
use Mix.Config

# General application configuration
config :autoservice_elixir,
  ecto_repos: [AutoserviceElixir.Repo, AutoserviceElixir.Repo2, AutoserviceElixir.RepoDb1]

# Configures the endpoint
config :autoservice_elixir, AutoserviceElixir.Endpoint,
  url: [host: "localhost"],
  secret_key_base: "",
  render_errors: [view: AutoserviceElixir.ErrorView, accepts: ~w(html json)],
  pubsub: [name: AutoserviceElixir.PubSub, adapter: Phoenix.PubSub.PG2],
  debug_errors: false,
  server: true,
  http: [compress: true, protocol_options: [max_request_line_length: 8192, max_header_value_length: 8192]]

config :wobserver,
  discovery: :custom,
  discovery_search: "&Lib.Wobserver.discover/0",
  mode: :plug,
  remote_url_prefix: "/avtorazborka/wobserver"


config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

config :plug,
  validate_header_keys_during_test: false

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
config :autoservice_elixir,
  seo_category: %{

  },

import_config "#{Mix.env()}.exs"
