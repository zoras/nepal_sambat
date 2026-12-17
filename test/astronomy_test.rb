# frozen_string_literal: true

require "test_helper"

module NepalSambat
  class AstronomyTest < Minitest::Test
    def test_j2000_noon
      assert_in_delta 2_451_545.0, Astronomy.julian_day(2000, 1, 1.5), 1e-9
    end

    def test_apparent_solar_longitude_matches_meeus_example
      # Meeus example 25.a: 1992 October 13, 0h TT.
      assert_in_delta 199.90895, Astronomy.solar_longitude(2_448_908.5), 0.001
    end

    def test_lunar_longitude_matches_meeus_example
      # Meeus example 47.a: 1992 April 12, 0h TT, before nutation.
      assert_in_delta 133.162655, Astronomy.lunar_longitude(2_448_724.5), 0.001
    end

    def test_new_moon_of_6_january_2000
      guess = Astronomy.ut_to_tt(Astronomy.julian_day(2000, 1, 6.75))
      new_moon_ut = Astronomy.tt_to_ut(Astronomy.refine_new_moon(guess))
      _year, _month, day = Astronomy.civil(new_moon_ut)
      hour = (day - day.floor) * 24.0

      assert_in_delta 18 + 14 / 60.0, hour, 5 / 60.0
    end

    def test_kathmandu_sunrise_falls_in_the_morning
      sunrise = Astronomy.sunrise_jd_ut(2026, 12, 17, Location.kathmandu)
      _year, _month, day = Astronomy.civil(sunrise + Location.kathmandu.utc_offset / 24.0)
      hour = (day - day.floor) * 24.0

      assert_includes 5.0..7.5, hour
    end
  end
end
