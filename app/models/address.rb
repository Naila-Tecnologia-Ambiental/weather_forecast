class Address < ApplicationRecord
  POSTAL_CODE_FORMAT = /\A\d{5}\z/

  normalizes :postal_code, with: ->(value) { value.to_s.strip.sub(/\A(\d{5})-\d{4}\z/, '\1') }

  validates :postal_code, format: { with: POSTAL_CODE_FORMAT }
  validates :city, :state, :country_code, presence: true
  validates :latitude, numericality: { in: -90..90 }
  validates :longitude, numericality: { in: -180..180 }

  def self.valid_postal_code?(postal_code)
    POSTAL_CODE_FORMAT.match?(postal_code)
  end

  def to_param
    postal_code
  end
end
