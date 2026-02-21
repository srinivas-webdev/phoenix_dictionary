defmodule PhoenixDictionaryWeb.HomeLive do
  use PhoenixDictionaryWeb, :live_view

  alias PhoenixDictionaryWeb.WordOfMoment
  alias PhoenixDictionaryWeb.BrowsePhrases

  def render(assigns) do
    ~H"""
    <Layouts.app>
      <div class="flex flex-col gap-8 m-4">
        <div class="flex h-12 shadow-lg shadow-gray-500 w-max">
          <div class="h-12 w-12 bg-yellow-400" />
          <p class="text-2xl text-white font:base sm:font-lg bg-[#1d2a57] w-max p-2 px-4">
            Phrase of the Moment
          </p>
        </div>
        <.live_component module={WordOfMoment} id="word-of-moment"/>
        <section class="grid gap-12 grid-cols-1 sm:grid-cols-2 justify-around">
          <.live_component
            module={BrowsePhrases}
            id="browse-idioms"
            alphabet={nil}
            phraseType="idioms"
            phraseText="Idioms"
            bgColor="bg-cyan-200"
            textColor="blue-900"
          />
          <.live_component
            module={BrowsePhrases}
            id="browse-phrasal-verbs"
            alphabet={nil}
            phraseType="phrasal-verbs"
            phraseText="Phrasal Verbs"
            bgColor="bg-pink-300"
            textColor="blue-900"
          />
        </section>
      </div>
    </Layouts.app>
    """
  end
end
