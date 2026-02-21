defmodule PhoenixDictionaryWeb.Router do
  use PhoenixDictionaryWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {PhoenixDictionaryWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", PhoenixDictionaryWeb do
    pipe_through :browser

    live "/", HomeLive, :home
    live "/dictionary", DictLive, :dict
  end

  scope "/browse", PhoenixDictionaryWeb do
    pipe_through :browser

    live "/:phraseType/:alphabet", BrowseAlphabetLive, :browse_alphabet
    live "/:phraseType/:alphabet/from-to", BrowseFromToLive, :browse_from_to
  end

  # Other scopes may use custom stacks.
  # scope "/api", PhoenixDictionaryWeb do
  #   pipe_through :api
  # end
end
