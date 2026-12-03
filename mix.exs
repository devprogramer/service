defmodule AutoserviceElixir.Mixfile do
  use Mix.Project

  def project do
    version = "2.0.1"

    [
      app: :autoservice_elixir,
      version: if(Mix.env() == :prod || Mix.env() == :stage, do: System.get_env("APP_VERSION") || version, else: version),
      elixirc_paths: elixirc_paths(Mix.env()),
      test_coverage: [tool: ExCoveralls],
      compilers: [:phoenix, :gettext] ++ Mix.compilers(),
      build_embedded: Mix.env() == :prod,
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      gettext: [
        write_reference_comments: false
      ],
      deps: deps(),
      docs: [
        # main: "MyApp",
        # logo: "web/static/images/project_logo.png",
        extras: ["README.md"],
        output: "./docs"
      ]
    ]
  end

  # Configuration for the OTP application.
  #
  # Type `mix help compile.app` for more information.
  def application do
    [
      mod: {AutoserviceElixir, []},
      applications: [
        :phoenix,
        :phoenix_pubsub,
        :phoenix_html,
        :cowboy,
        :plug_cowboy,
        :gettext,
        :phoenix_ecto,
        :mariaex,
        :httpoison,
        :libcluster,
        :httpotion,
        :number,
        :xml_builder,
        :quantum,
        :timex,
        :json,
        :ecto_sql,
        :myxql,
        :html_sanitize_ex,
        :html_entities,
        :con_cache,
        :sweet_xml,
        :wobserver,
        :xml_plug_parser
      ]
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test), do: ["lib", "web", "test/support"]
  defp elixirc_paths(_), do: ["lib", "web"]

  # Specifies your project dependencies.
  #
  # Type `mix help deps` for examples and options.
  defp deps do
    [
      {:phoenix, "~> 1.4.2"},
      {:phoenix_pubsub, "~> 1.0"},
      {:ecto_sql, ">= 0.0.0"},
      {:myxql, ">= 0.0.0"},
      {:phoenix_ecto, "~> 4.1"},
      {:phoenix_html, "~> 2.13.2"},
      {:phoenix_live_reload, "~> 1.0", only: :dev},
      {:distillery, "~> 1.0"},
      {:gettext, "~> 0.17.0"},
      {:cowboy, "~> 1.0"},
      {:plug_cowboy, "~> 1.0"},
      {:mariaex, ">= 0.0.0"},
      {:poison, ">= 0.0.0"},
      {:httpotion, "~> 3.1.0"},
      {:number, "~> 0.5.4"},
      {:xml_builder, "~> 0.1.1"},
      {:quantum, "~> 2.2.6"},
      {:timex, "~> 3.0"},
      {:floki, "~> 0.18.0"},
      {:json, "~> 1.0"},
      {:html_sanitize_ex, "~> 1.3"},
      {:html_entities, "~> 0.4"},
      {:excoveralls, "~> 0.7", only: :test},
      {:inch_ex, "~> 2.0", runtime: false},
      {:credo, "~> 0.8", runtime: false},
      {:ex_doc, "~> 0.19", runtime: false},
      {:con_cache, "~> 0.12.1"},
      {:sweet_xml, "~> 0.6.5"},
      {:wobserver, "~> 0.1"},
      {:libcluster, "~> 3.0"},
      {:websocket_client, "~> 1.2.0"},
      {:xml_plug_parser, "~> 0.0.1"}
    ]
  end

  # Aliases are shortcuts or tasks specific to the current project.
  # For example, to create, migrate and run the seeds file at once:
  #
  #     $ mix ecto.setup
  #
  # See the documentation for `Mix` for more info on aliases.
  defp aliases do
    [
      "ecto.setup": ["ecto.create", "ecto.migrate", "run priv/repo/seeds.exs"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
      test: ["ecto.create --quiet", "ecto.migrate", "test"]
      #      "gettext.extract": [&custom_gettext_extract/1, "gettext.extract"]
    ]
  end
end
