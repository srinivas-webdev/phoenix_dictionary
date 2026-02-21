defmodule PhoenixDictionaryWeb.DictLive do
  use PhoenixDictionaryWeb, :live_view

  alias PhoenixDictionary.Phrase

  @base_colors [
    "indigo", "purple", "DarkMagenta", "red",
    "OrangeRed", "MediumVioletRed", "DarkSlateBlue",
    "green", "crimson", "DarkSlateGray", "maroon"
  ]

  def render(assigns) do
    ~H"""
    <Layouts.app>
      <div class="flex flex-col gap-8 m-4">
        <menu class="flex justify-between items-center mt-2 p-1">
        <p class="text-teal-600 italic font-bold text-xl text-shadow-lg">
          Meaning(s) of
          <span class="pl-4 font-extrabold text-orange-600 text-2xl">
            { @searchText }
          </span>
          <span :if={@phrase_data !== nil} class="pl-2 font-extrabold text-xl text-violet-500">
            <%= case @phrase_data["type"] do %>
              <% 1 -> %>
                (Idiom)
              <% 0 -> %>
                (Phrasal Verb)
            <% end %>
          </span>
          in English
        </p>
        </menu>
        <menu
          :if={@phrase_data !== nil}
          style={
            "
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(16rem, 1fr));
            grid-template-rows: auto;
            "
          }
        >
          <section :for={{meaning, meaning_index} <- Enum.with_index(@phrase_data["meanings"])}
            class="row-span-4 grid grid-rows-subgrid m-1 mr-2 rounded-md p-1 rounded-xl border-solid border-4 border-teal-500
              text-gray-900 gap-2 shadow-2xl bg-teal-50"
          >
            <section
              style={
                "
                padding-block-end: 0.25rem;
                border-bottom: 2px solid #d1d5db;
                "
              }
            >
              <p class="text-xl font-normal">
                { meaning["name"] }
              </p>
            </section>
            <section
              class="flex flex-col gap-2"
              style={
                "
                padding-block-end: 0.25rem;
                border-bottom: 2px solid #d1d5db;
                "
              }
            >
              <p class="text-lg text-blue-900 font-bold">
                Example Sentences:
              </p>
              <p :for={{example, example_index} <- Enum.with_index(meaning["examples"])}
                data-allow-mismatch
                class="leading-normal italic text-xl font-normal rounded-md shadow-md p-2 bg-orange-600 text-white"
                style={
                  "background-color: oklch(from #{getRandomBaseColor(@color_agent_pid, example_index)} calc(#{getColorOffset(length(meaning["examples"]), example_index)} + l) c h);"
                }
              >
                { example_index+1 }. { example }
              </p>
            </section>
          </section>
        </menu>
      </div>
    </Layouts.app>
    """
  end

  def mount(params, _session, socket) do
    search = params["search"] || "get in"
    {:ok, color_agent_pid} = ColorBucket.start_link("indigo")

    if connected?(socket) do
      res = Phrase.exactSearch(search)
      phrase_data = Enum.at(res, 0)
      {:ok, assign(socket, phrase_data: phrase_data, searchText: search, color_agent_pid: color_agent_pid)}
    else
      {:ok, assign(socket, phrase_data: nil, searchText: search, color_agent_pid: color_agent_pid)}
    end
  end

  def getColorOffset(total \\ 10, index \\ 0) do
    middleIndex = Float.floor(total/2)
    (middleIndex - index) * 0.025
  end

  def getRandomBaseColor(color_agent_pid, index) do
    if (index == 0) do
      base_color = Enum.at(@base_colors, :rand.uniform(length(@base_colors)))
      ColorBucket.put(color_agent_pid, base_color)
    end
    ColorBucket.get(color_agent_pid)
  end
end
