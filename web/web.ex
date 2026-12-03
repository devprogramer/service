defmodule AutoserviceElixir.Web do


  def model do
    quote do
      use Ecto.Schema

      import Ecto
      import Ecto.Changeset
      import Ecto.Query
    end
  end

  def controller do
    quote do
      use Phoenix.Controller

      alias AutoserviceElixir.Repo
      alias AutoserviceElixir.Repo2
      alias AutoserviceElixir.RepoDb1
      import Ecto
      import Ecto.Query

      import AutoserviceElixir.Router.Helpers
      import AutoserviceElixir.Gettext
    end
  end

  def view do
    quote do
      use Phoenix.View, root: Application.get_env(:autoservice_elixir, :templates), pattern: "**/*"

      # Import convenience functions from controllers
      import Phoenix.Controller, only: [get_csrf_token: 0, get_flash: 2, view_module: 1]

      # Use all HTML functionality (forms, tags, etc)
      use Phoenix.HTML

      import AutoserviceElixir.Router.Helpers
      import AutoserviceElixir.ErrorHelpers
      import AutoserviceElixir.Gettext
    end
  end

  def router do
    quote do
      use Phoenix.Router
    end
  end

  def channel do
    quote do
      use Phoenix.Channel

      alias AutoserviceElixir.Repo
      alias AutoserviceElixir.Repo2
      alias AutoserviceElixir.RepoDb1
      import Ecto
      import Ecto.Query
      import AutoserviceElixir.Gettext
    end
  end

  @doc """
  When used, dispatch to the appropriate controller/view/etc.
  """
  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
