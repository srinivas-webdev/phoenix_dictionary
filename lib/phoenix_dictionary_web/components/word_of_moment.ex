defmodule PhoenixDictionaryWeb.WordOfMoment do
  use Phoenix.LiveComponent
  use Phoenix.VerifiedRoutes,
  endpoint: PhoenixDictionaryWeb.Endpoint,
  router: PhoenixDictionaryWeb.Router

  alias Phoenix.LiveView.JS
  alias PhoenixDictionary.Phrase

  def render(assigns) do
    ~H"""
    <section>
      <.async_result :let={phrase} assign={@phrase}>
        <:loading>
          <section
            class="grid place-items-center bg-gradient-to-r from-orange-500 to-orange-600 shadow-2xl
            rounded-t-2xl sm:rounded-l-2xl sm:rounded-tr-none h-24"
            style="box-shadow: 0 25px 50px -12px rgb(0 0 0 / 0.25);"
          >
            <section class="flex gap-2 place-items-center">
              <div class="h-10 w-10 border-2 border-blue-300 border-t-transparent rounded-full animate-spin"></div>
              <p class="text-2xl text-white font-semibold p-2">
                Loading a random phrase...
              </p>
            </section>
          </section>
        </:loading>
        <:failed :let={_failure}>
          <section
            class="grid place-items-center bg-gradient-to-r from-orange-500 to-orange-600 shadow-2xl
            rounded-t-2xl sm:rounded-l-2xl sm:rounded-tr-none h-24"
          >
            <p class="text-2xl text-white font-semibold p-2">
              There is a problem while loading a random phrase.
            </p>
          </section>
        </:failed>
        <%= if phrase do %>
        <div class="grid grid-rows-[0fr]"
        phx-mounted={JS.transition({"ease-out duration-500", "grid-rows-[0fr]", "grid-rows-[1fr]"}, time: 500)}
        >
        <section
          class="grid grid-cols-1 sm:grid-cols-[1fr_2fr] overflow-hidden"
          style="box-shadow: 0 25px 50px -12px rgb(0 0 0 / 0.25);"
        >
          <section
            class="grid place-items-center bg-gradient-to-r from-orange-500 to-orange-600 shadow-2xl
            rounded-t-2xl sm:rounded-l-2xl sm:rounded-tr-none"
          >
            <p class="text-2xl text-white font-semibold p-2">
              { phrase["name"] }
            </p>
          </section>
          <section class="bg-gray-200 shadow-2xl rounded-b-2xl sm:rounded-r-2xl sm:rounded-bl-none">
            <%= for {meaning, index} <- Enum.with_index(phrase["meanings"]) do %>
            <section
              class="py-2 px-4 flex flex-col gap-2 text-[#1d2a57]"
            >
              <p class="text-xl font-semibold italic">
                { index + 1 }.  { meaning["name"] }
              </p>
              <%= for {example, example_index} <- Enum.with_index(meaning["examples"]) do %>
                <p class="pl-4 text-md font-medium">
                  { example_index+1 }. { example }
                </p>
              <% end %>
            </section>
            <% end %>
          </section>
        </section>
        </div>
        <% end %>
      </.async_result>
    </section>
    """
  end

  def mount(socket) do
    {:ok,
      socket
      |> assign_async(:phrase, fn -> {:ok, %{phrase: Phrase.getRandomPhrase()}} end)}
  end
end
