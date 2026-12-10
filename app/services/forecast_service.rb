class ForecastService
  CACHE_TTL = 30.minutes

  RACE_CONDITION_TTL = 10.seconds

  Result = Data.define(:forecast, :cached) do
    alias_method :cached?, :cached
  end

  def self.cache_key(postal_code)
    "forecast/v1/us/#{postal_code}"
  end

  def initialize(weather_client: OpenWeatherMapClient.new, cache: Rails.cache)
    @weather_client = weather_client
    @cache = cache
  end

  def call(address)
    cached = true

    forecast = @cache.fetch(self.class.cache_key(address.postal_code), expires_in: CACHE_TTL, race_condition_ttl: RACE_CONDITION_TTL) do
      cached = false
      @weather_client.current(latitude: address.latitude, longitude: address.longitude)
    end

    Result.new(forecast:, cached:)
  end
end
