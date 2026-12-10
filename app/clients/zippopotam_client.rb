class ZippopotamClient < ApiClient
  BASE_URL = "https://api.zippopotam.us/us/".freeze
  POSTAL_CODE_FORMAT = /\A\d{5}\z/

  def locate(postal_code)
    raise ArgumentError, "invalid US ZIP code: #{postal_code.inspect}" unless POSTAL_CODE_FORMAT.match?(postal_code.to_s)

    payload = get_json(URI("#{BASE_URL}#{postal_code}"))

    map_payload do
      place = payload.fetch("places").first or raise KeyError, "places is empty"

      {
        postal_code: payload.fetch("post code"),
        country_code: payload.fetch("country abbreviation"),
        city: place.fetch("place name"),
        state: place.fetch("state"),
        latitude: BigDecimal(place.fetch("latitude")),
        longitude: BigDecimal(place.fetch("longitude"))
      }
    end
  end
end
