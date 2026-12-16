defmodule HailstormWeb.Router do
  use HailstormWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {HailstormWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :check do
    plug Hailstorm.Plugs.CheckPlug
  end

  scope "/", HailstormWeb.GeneralLive do
    pipe_through([:browser])

    live_session :general_menu,
      on_mount: [
        {Hailstorm.Plugs.DefaultsPlug, {:set, %{site_menu_active: "scenarios"}}}
      ] do
      live "/", Menu, :menu
      live "/setup", Setup, :setup
    end
  end

  scope "/cluster", HailstormWeb.ClusterLive do
    pipe_through([:browser, :check])

    live_session :cluster,
      on_mount: [
        {Hailstorm.Plugs.DefaultsPlug, {:set, %{site_menu_active: "cluster"}}}
      ] do
      live "/", Menu, :menu
    end
  end

  scope "/scenarios", HailstormWeb.ScenarioLive do
    pipe_through([:browser, :check])

    live_session :scenario,
      on_mount: [
        {Hailstorm.Plugs.DefaultsPlug, {:set, %{site_menu_active: "scenarios"}}}
      ] do
      live "/", Menu, :menu
      live "/show/:scenario_name", Show, :show
      live "/definition/:scenario_name", Definition, :definition
    end
  end

  # Other scopes may use custom stacks.
  # scope "/api", HailstormWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard in development
  if Application.compile_env(:hailstorm, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: HailstormWeb.Telemetry
    end
  end
end
