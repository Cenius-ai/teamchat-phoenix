defmodule TeamChatWeb do
  def static_paths, do: ~w(css js images favicon.ico robots.txt)

  def controller do
    quote do
      use Phoenix.Controller,
        namespace: TeamChatWeb,
        formats: [:html, :json]

      import Plug.Conn
      alias TeamChatWeb.Router.Helpers, as: Routes
    end
  end

  def router do
    quote do
      use Phoenix.Router
      import Plug.Conn
      import Phoenix.Controller
    end
  end

  def channel do
    quote do
      use Phoenix.Channel
    end
  end

  @doc """
  When used, dispatch to the appropriate controller/view/etc.
  """
  defmacro __using__(which) when is_atom(which) do
    apply(__MODULE__, which, [])
  end
end
