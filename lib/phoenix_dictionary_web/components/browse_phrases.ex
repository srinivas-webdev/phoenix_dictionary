defmodule PhoenixDictionaryWeb.BrowsePhrases do
  use Phoenix.LiveComponent
  use Phoenix.VerifiedRoutes,
  endpoint: PhoenixDictionaryWeb.Endpoint,
  router: PhoenixDictionaryWeb.Router

  alias Phoenix.LiveView.JS

  def render(assigns) do
    ~H"""
    <section
      class={[
        "p-2 pl-8 flex flex-col items-center gap-2  text-white rounded-md",
        (if @alphabet != nil,  do: "bg-gray-200 text-black", else: "bg-slate-700 shadow-2xl")
      ]}
      style="box-shadow: 0 25px 50px -12px rgb(0 0 0 / 0.25);"
    >
      <h1
        :if={@alphabet == nil}
        class="text-2xl text-gray-300 font-semibold"
      >
        Browse {@phraseText}
      </h1>
      <menu class="flex flex-wrap justify-center gap-2 py-4">
        <button
          :for={ch <- String.graphemes(?a..?z |> Enum.to_list |> List.to_string)}
          class={["grid place-items-center text-xl font-bold rounded-md
          w-12 p-2 shadow-md hover:text-white hover:bg-[#FF4B4B] cursor-pointer",
          "text-#{@textColor} #{@bgColor}"]}
          phx-click={JS.navigate(~p"/browse/#{@phraseType}/#{ch}")}
        >
          { ch }
        </button>
      </menu>
    </section>
    """
  end
end
