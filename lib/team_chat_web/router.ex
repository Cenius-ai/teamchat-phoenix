defmodule TeamChatWeb.Router do
  use TeamChatWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
    plug TeamChatWeb.Plugs.ResponseTime
    plug TeamChatWeb.AuthPlug
  end

  pipeline :public_api do
    plug :accepts, ["json"]
    plug TeamChatWeb.Plugs.ResponseTime
  end

  # Public auth endpoints
  scope "/api/auth", TeamChatWeb do
    pipe_through :public_api
    post "/register", AuthController, :register
    post "/login", AuthController, :login
  end

  # Authenticated API
  scope "/api", TeamChatWeb do
    pipe_through :api

    get "/users/me", AuthController, :me

    get "/channels", ChannelController, :index
    post "/channels", ChannelController, :create
    get "/channels/:id", ChannelController, :show

    post "/channels/:id/join", MembershipController, :join
    delete "/channels/:id/leave", MembershipController, :leave

    get "/channels/:id/messages", MessageController, :index
    post "/channels/:id/messages", MessageController, :create
  end

  # SPA fallback - serve index.html for all non-API routes
  scope "/", TeamChatWeb do
    pipe_through :browser
    get "/*path", PageController, :index
  end
end
