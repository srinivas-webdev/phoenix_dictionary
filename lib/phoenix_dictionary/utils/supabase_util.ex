defmodule SupabaseUtil do
  def search(query) do
    supabase_url = Application.get_env(:phoenix_dictionary, :supabase_host)
    supabase_key = Application.get_env(:phoenix_dictionary, :supabase_key)

    url = supabase_url <> URI.encode("/rest/v1/phrase?select=id,name&name=ilike(any).{*#{query}*}&limit=10")
    req = Req.new(
      url: url,
      headers: [{"apiKey", supabase_key}, {"Authorization", "Bearer #{supabase_key}"}]
    )

    case Req.Request.run_request(req) do
      {_, %Req.Response{status: 200, body: phrases}} -> phrases
      _ -> []
    end
  end

  def exactSearch(search_text) do
    supabase_url = Application.get_env(:phoenix_dictionary, :supabase_host)
    supabase_key = Application.get_env(:phoenix_dictionary, :supabase_key)

    url = supabase_url <> URI.encode("/rest/v1/phrase?name=eq.#{search_text}")
    req = Req.new(
      url: url,
      headers: [{"apiKey", supabase_key}, {"Authorization", "Bearer #{supabase_key}"}]
    )

    case Req.Request.run_request(req) do
      {_, %Req.Response{status: 200, body: phrases}} -> phrases
      _ -> []
    end
  end

  def getRandomPhrase() do
    supabase_url = Application.get_env(:phoenix_dictionary, :supabase_host)
    supabase_key = Application.get_env(:phoenix_dictionary, :supabase_key)

    url = supabase_url <> "/rest/v1/phrase?select=id"
    req = Req.new(
      url: url,
      headers: [{"apiKey", supabase_key}, {"Authorization", "Bearer #{supabase_key}"}]
    )

    phrases = case Req.Request.run_request(req) do
      {_, %Req.Response{status: 200, body: phrases}} -> phrases
      _ -> []
    end

    random_phrase_id =
      if (length(phrases) > 0) do
        Enum.at(phrases, :rand.uniform(length(phrases)))["id"]
      else
        0
      end

    url = supabase_url <> URI.encode("/rest/v1/phrase?select=id,name,meanings&id=eq.#{random_phrase_id}")
    req = Req.new(
      url: url,
      headers: [{"apiKey", supabase_key}, {"Authorization", "Bearer #{supabase_key}"}]
    )

    phrases = case Req.Request.run_request(req) do
      {_, %Req.Response{status: 200, body: phrases}} -> phrases
      _ -> []
    end
    Enum.at(phrases, 0)
  end

  def searchAllPhrases(phraseType, alphabet) do
    supabase_url = Application.get_env(:phoenix_dictionary, :supabase_host)
    supabase_key = Application.get_env(:phoenix_dictionary, :supabase_key)

    type = if (phraseType == "idioms"), do: 1, else: 0
    url = supabase_url <> URI.encode("/rest/v1/phrase?select=name&type=eq.#{type}&name=ilike(any).{#{alphabet}*}&order=name")
    req = Req.new(
      url: url,
      headers: [{"apiKey", supabase_key}, {"Authorization", "Bearer #{supabase_key}"}]
    )

    case Req.Request.run_request(req) do
      {_, %Req.Response{status: 200, body: phrases}} -> phrases
      _ -> []
    end
  end

  def searchPhrasesFromTo(phraseType, from, to) do
    supabase_url = Application.get_env(:phoenix_dictionary, :supabase_host)
    supabase_key = Application.get_env(:phoenix_dictionary, :supabase_key)

    type = if (phraseType == "idioms"), do: 1, else: 0
    url = supabase_url <> URI.encode("/rest/v1/phrase?select=name&type=eq.#{type}&order=name&name=gte.#{from}&name=lte.#{to}")
    req = Req.new(
      url: url,
      headers: [{"apiKey", supabase_key}, {"Authorization", "Bearer #{supabase_key}"}]
    )

    case Req.Request.run_request(req) do
      {_, %Req.Response{status: 200, body: phrases}} -> phrases
      _ -> []
    end
  end
end
