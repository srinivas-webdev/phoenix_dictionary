defmodule PhoenixDictionaryWeb.AppHeader do
  use Phoenix.LiveComponent
  use Phoenix.VerifiedRoutes,
  endpoint: PhoenixDictionaryWeb.Endpoint,
  router: PhoenixDictionaryWeb.Router

  alias Phoenix.LiveView.JS
  alias PhoenixDictionary.Phrase

  def render(assigns) do
    ~H"""
    <header
      class="flex flex-col gap-1 p-1 py-2 sm:flex-row"
      style="
        padding-left: .25rem;
        box-shadow: rgb(47, 53, 60) 0px 15px 10px -10px;
        background:linear-gradient(to right,rgb(0 0 0 / 80%), rgb(176, 176, 176), rgb(0 0 0 / 80%));
      "
    >
      <section class="flex items-center gap-2 mr-4">
        <picture
          class="cursor-pointer"
          title="Click to home"
          phx-click={JS.navigate(~p"/")}
        >
          <img
            src="/images/logo.svg"
            alt="logo"
            width="40"
            height="40"
          >
        </picture>
        <p class="font-semibold text-white text-lg">
          Dictionary of Idioms/Phrasal Verbs
        </p>

      </section>
      <section
        id="search-wrapper"
        class="flex flex-col sm:w-2/5 shadow-md shadow-gray-800 hover:shadow-xl hover:shadow-gray-700"
      >
        <section class="h-10 sm:h-12">
          <button
            class="flex items-center cursor-pointer text-gray-500 gap-2 bg-white font-bold h-full w-full rounded-md outline-none pl-2"
            phx-click={open_modal()}
          >
            <svg viewBox="0 0 20 20" fill="none" aria-hidden="true" class="h-10 w-10 stroke-current">
              <path
                stroke-linecap="round"
                stroke-linejoin="round"
                d="M12.01 12a4.25 4.25 0 1 0-6.02-6 4.25 4.25 0 0 0 6.02 6Zm0 0 3.24 3.25"
              >
              </path>
            </svg>
            Search here...
          </button>
        </section>

      </section>
      <div
        id="searchbar-dialog"
        class="hidden fixed inset-0 z-50"
        role="dialog"
        aria-modal="true"
        phx-window-keydown={hide_modal()}
        phx-key="escape"
      >
        <div class="fixed inset-0 bg-zinc-400/25 backdrop-blur-sm opacity-100"></div>
        <div class="fixed inset-0 overflow-y-auto px-4 py-4 sm:py-20 sm:px-6 md:py-32 lg:px-8 lg:py-[15vh]">
          <div
            id="searchbox_container"
            class="mx-auto overflow-hidden rounded-lg bg-zinc-50 shadow-xl ring-zinc-900/7.5 sm:max-w-xl opacity-100 scale-100"
            phx-hook="SearchBar"
          >
            <div
              role="combobox"
              aria-haspopup="listbox"
              phx-click-away={hide_modal()}
              aria-expanded={@phrases != []}
            >
              <form action="" novalidate="" role="search" phx-change="change" phx-target={@myself}>
                <div class="group relative flex h-12">
                  <svg
                    viewBox="0 0 20 20"
                    fill="none"
                    aria-hidden="true"
                    class="pointer-events-none absolute left-3 top-0 h-full w-5 stroke-zinc-500"
                  >
                    <path
                      stroke-linecap="round"
                      stroke-linejoin="round"
                      d="M12.01 12a4.25 4.25 0 1 0-6.02-6 4.25 4.25 0 0 0 6.02 6Zm0 0 3.24 3.25"
                    >
                    </path>
                  </svg>
                  <input
                    id="search-input"
                    name="search[query]"
                    class="flex-auto rounded-lg appearance-none bg-transparent pl-10 text-zinc-900 outline-none focus:outline-none border-slate-200 focus:border-slate-200 focus:ring-0 focus:shadow-none placeholder:text-zinc-500 focus:w-full focus:flex-none sm:text-sm [&::-webkit-search-cancel-button]:hidden [&::-webkit-search-decoration]:hidden [&::-webkit-search-results-button]:hidden [&::-webkit-search-results-decoration]:hidden pr-4"
                    style={
                      @phrases != [] &&
                        "border-bottom-left-radius: 0; border-bottom-right-radius: 0; border-bottom: none"
                    }
                    aria-autocomplete="both"
                    aria-controls="searchbox__results_list"
                    autocomplete="off"
                    autocorrect="off"
                    autocapitalize="off"
                    enterkeyhint="search"
                    spellcheck="false"
                    placeholder="Find something..."
                    type="search"
                    value=""
                    tabindex="0"
                  />
                </div>
                <ul
                  :if={@phrases != []}
                  class="divide-y divide-slate-200 overflow-y-auto rounded-b-lg border-t border-slate-200 text-sm leading-6 shadow-2xl"
                  id="searchbox__results_list"
                  role="listbox"
                >
                  <li
                    :for={{phrase, index} <- Enum.with_index(@phrases)}
                    id={"#{phrase["id"]}"}
                    style={
                      "background-color: oklch(from lime calc(#{getColorOffset(length(@phrases), index)} + l) c h);"
                    }
                    class="rounded-md m-[2px] shadow-2xl text-lg"
                  >
                    <.link
                      navigate={~p"/dictionary?search=#{phrase["name"]}"}
                      class="block rounded-md pl-2 focus:outline-none focus:bg-rose-600 hover:bg-rose-600 focus:text-white hover:text-white"
                    >
                      <%= phrase["name"] %>
                    </.link>
                  </li>
                </ul>
              </form>
            </div>
          </div>
        </div>
      </div>
    </header>
    """
  end

  def mount(socket) do
    socket = assign(socket, phrases: [])
    {:ok, socket, layout: false}
  end

  def handle_event("change", %{"search" => %{"query" => ""}}, socket) do
    socket = assign(socket, :phrases, [])
    {:noreply, socket}
  end

  def handle_event("change", %{"search" => %{"query" => search_query}}, socket) do
    phrases = Phrase.search(search_query)
    socket = assign(socket, :phrases, phrases)

    {:noreply, socket}
  end

  def getColorOffset(total \\ 10, index \\ 0) do
    middleIndex = Float.floor(total/2)
    (middleIndex - index) * 0.025
  end

  def open_modal(js \\ %JS{}) do
    js
    |> JS.show(
      to: "#searchbox_container",
      transition:
        {"transition ease-out duration-200", "opacity-0 scale-95", "opacity-100 scale-100"}
    )
    |> JS.show(
      to: "#searchbar-dialog",
      transition: {"transition ease-in duration-100", "opacity-0", "opacity-100"}
    )
    |> JS.focus(to: "#search-input")
  end

  def hide_modal(js \\ %JS{}) do
    js
    |> JS.hide(
      to: "#searchbar-searchbox_container",
      transition:
        {"transition ease-in duration-100", "opacity-100 scale-100", "opacity-0 scale-95"}
    )
    |> JS.hide(
      to: "#searchbar-dialog",
      transition: {"transition ease-in duration-100", "opacity-100", "opacity-0"}
    )
  end
end
