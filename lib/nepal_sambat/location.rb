# frozen_string_literal: true

module NepalSambat
  # Reference point for the civil tithi: Kaal Bhairab, Hanuman Dhoka.
  Location = Data.define(:latitude, :longitude, :elevation, :utc_offset) do
    def self.kathmandu
      new(latitude: 27.7172, longitude: 85.3240, elevation: 1400.0, utc_offset: 5.75)
    end

    # Unspecified fields stay at the Kathmandu reference. A longitude without an
    # explicit offset uses local mean time (longitude / 15 hours).
    def self.build(latitude: nil, longitude: nil, elevation: nil, utc_offset: nil)
      base = kathmandu
      lon = longitude || base.longitude
      offset = if !utc_offset.nil?
        utc_offset
      elsif longitude
        longitude / 15.0
      else
        base.utc_offset
      end
      new(
        latitude: latitude || base.latitude,
        longitude: lon,
        elevation: elevation.nil? ? base.elevation : elevation,
        utc_offset: offset
      )
    end

    def utc_offset_seconds
      (utc_offset * 3600).round
    end
  end
end
