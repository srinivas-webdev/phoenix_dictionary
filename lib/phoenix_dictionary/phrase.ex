defmodule PhoenixDictionary.Phrase do
  def search(query) do
    SupabaseUtil.search(query)
  end

  def exactSearch(search_text) do
    SupabaseUtil.exactSearch(search_text)
  end

  def getRandomPhrase() do
    SupabaseUtil.getRandomPhrase()
  end

  def searchAllPhrases(phraseType, alphabet) do
    phrases = SupabaseUtil.searchAllPhrases(phraseType, alphabet)

    # divide the phrases into groups of 10
    # and get first and last phrases in each group
    groupSize = 10
    phrase_names = for phrase <- phrases, do: phrase["name"]

    groups = floor(length(phrase_names) / groupSize)
    grouped_phrases = if groups > 0 do
      for i <- 0..(groups-1) do
        first = Enum.at(phrase_names, i * groupSize)
        last = Enum.at(phrase_names, ((i+1) * groupSize) - 1)
        [first, last]
      end
    else
      []
    end


    grouped_phrases = if (length(phrases) > length(grouped_phrases) * groupSize) do
      first = Enum.at(phrase_names, length(grouped_phrases) * groupSize)
      last = Enum.at(phrase_names, length(phrase_names) - 1)
      grouped_phrases ++ [[first, last]]
    else
      grouped_phrases
    end

    grouped_phrases
  end

  def searchPhrasesFromTo(phraseType, from, to) do
    phrases = SupabaseUtil.searchPhrasesFromTo(phraseType, from, to)
    phrase_names = for phrase <- phrases, do: phrase["name"]
    phrase_names
  end
end
