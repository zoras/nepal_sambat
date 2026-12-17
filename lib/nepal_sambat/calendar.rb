# frozen_string_literal: true

module NepalSambat
  module Calendar
    VRISHCHIKA = 210.0

    module_function

    def build(gregorian, location = Location.kathmandu)
      today = observe(gregorian, location)
      yesterday = observe(gregorian - 1, location)
      Date.new(
        **today,
        tithi_type: tithi_type(today[:lunar_day], yesterday[:lunar_day])
      )
    end

    def observe(gregorian, location)
      sunrise_ut = Astronomy.sunrise_jd_ut(gregorian.year, gregorian.month, gregorian.day, location)
      sunrise_tt = Astronomy.ut_to_tt(sunrise_ut)
      lunar_day = lunar_day_number(Astronomy.elongation(sunrise_tt))
      previous_moon, next_moon = Astronomy.lunation_bounds(sunrise_tt)
      sidereal_start = Astronomy.sidereal_solar_longitude(previous_moon)
      sidereal_end = Astronomy.sidereal_solar_longitude(next_moon)
      month = resolve_month(sidereal_start, sidereal_end)
      paksha = lunar_day <= 15 ? :thwa : :ga

      {
        gregorian: gregorian,
        year: ns_year(sidereal_end, next_moon),
        month: month[:number],
        month_type: month[:type],
        paksha: paksha,
        tithi: paksha == :thwa ? lunar_day : lunar_day - 15,
        lunar_day: lunar_day,
        weekday: Names::WEEKDAYS[gregorian.wday],
        skipped_month: month[:skipped]
      }
    end

    def lunar_day_number(phase_degrees)
      [[(phase_degrees / 12.0).floor, 29].min, 0].max + 1
    end

    # 8 when today repeats yesterday's tithi, 9 when one tithi was skipped, else 0.
    def tithi_type(today, yesterday)
      step = (today - yesterday) % 30
      return 8 if step.zero?
      return 9 if step == 2

      0
    end

    def resolve_month(sidereal_start, sidereal_end)
      rashi_start = (sidereal_start / 30.0).floor % 12
      rashi_end = (sidereal_end / 30.0).floor % 12
      sankrantis = (rashi_end - rashi_start) % 12

      if sankrantis.zero?
        upcoming = (rashi_start + 1) % 12
        { number: month_number(upcoming), type: 3, skipped: nil }
      elsif sankrantis == 2
        first = (rashi_start + 1) % 12
        { number: month_number(first), type: 4, skipped: month_number(rashi_end) }
      else
        { number: month_number(rashi_end), type: 0, skipped: nil }
      end
    end

    def month_number(rashi)
      (rashi - 7) % 12 + 1
    end

    # Gregorian year of the sidereal Vrishchika sankranti (210°) that opened this NS year.
    def ns_year(sidereal_end, ending_new_moon_tt)
      traveled = (sidereal_end - VRISHCHIKA) % 360.0
      sankranti_tt = ending_new_moon_tt - (traveled / 360.0) * Astronomy::SIDEREAL_YEAR
      Astronomy.civil(Astronomy.tt_to_ut(sankranti_tt))[0] - 879
    end
  end
end
