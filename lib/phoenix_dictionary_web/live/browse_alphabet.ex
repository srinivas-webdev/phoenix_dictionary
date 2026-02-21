defmodule PhoenixDictionaryWeb.BrowseAlphabetLive do
alias PhoenixDictionary.Phrase
  use PhoenixDictionaryWeb, :live_view

  alias PhoenixDictionaryWeb.BrowsePhrases
  alias PhoenixDictionary.Phrase

  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app>
      <section class="grid grid-cols-1 m-8 gap-4">
      <p class="text-3xl font-lg text-rose-500 pb-4 border-dotted border-b-2 ">
        <span class="italic font-bold text-orange-500">{ if @phrase_type == "idioms", do: "Idioms", else: "Phrasal verbs" }</span> starting with
        <span class="font-extrabold text-sky-600">
          {@alphabet}
        </span>
      </p>
      <.live_component
        module={BrowsePhrases}
        id="browse-alphabet"
        alphabet={@alphabet}
        phraseType={ if @phrase_type == "idioms", do: "idioms", else: "phrasal-verbs" }
        phraseText={ if @phrase_type == "idioms", do: "Idioms", else: "Phrasal verbs" }
        bgColor="bg-yellow-400"
        textColor="blue-900"
      />
      <menu :if={@phrases != nil} class="flex flex-wrap">
        <.link
          :for={phrase <- @phrases}
          class="m-4 p-2 rounded-md text-xl text-teal-200 bg-sky-700 flex gap-2 shadow-md
          hover:bg-green-400 hover:outline hover:text-black
          hover:outline-sky-600 hover:outline-offset-2
          w-full sm:w-max flex flex-col items-center sm:flex-row"
          href={"#{getHref(phrase, @phrase_type, @alphabet)}"}
        >
          {Enum.at(phrase, 0) }
          {if (Enum.at(phrase, 0) !== Enum.at(phrase, 1)), do: " ...... #{Enum.at(phrase, 1)}" }
        </.link>
      </menu>
    </section>
    </Layouts.app>
    """
  end

  @impl true
  def mount(%{"phraseType" => phraseType, "alphabet" => alphabet}, _session, socket) do
    {:ok,
     socket
     |> assign(:page_title, "Phrases starting with - #{alphabet}")
     |> assign(phrase_type: phraseType, alphabet: alphabet)
     |> assign(phrases: Phrase.searchAllPhrases(phraseType, alphabet))}
  end

  def getHref(phrase, phrase_type, alphabet) do
    if (Enum.at(phrase, 0) == Enum.at(phrase, 1)) do
      "/dictionary?search=" <> Enum.at(phrase, 0)
    else
      "/browse/" <> phrase_type <> "/" <> alphabet <> "/from-to"
      <> "?from=" <> Enum.at(phrase, 0) <> "&to=" <> Enum.at(phrase, 1)
    end
  end

end
