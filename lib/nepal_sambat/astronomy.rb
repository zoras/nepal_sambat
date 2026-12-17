# frozen_string_literal: true

module NepalSambat
  # Meeus, Astronomical Algorithms, 2nd ed. Angles are degrees. Instants fed to
  # the solar and lunar series are Terrestrial Time Julian Days.
  module Astronomy
    J2000 = 2451545.0
    SYNODIC_MONTH = 29.530588861
    ELONGATION_RATE = 12.190749 # degrees per day, mean Moon-minus-Sun
    SIDEREAL_YEAR = 365.25636
    DEG = Math::PI / 180.0

    # Meeus Table 47.A: D, M, M', F, coefficient in units of 10^-6 degree.
    LUNAR_TERMS = [
      [0, 0, 1, 0, 6_288_774],
      [2, 0, -1, 0, 1_274_027],
      [2, 0, 0, 0, 658_314],
      [0, 0, 2, 0, 213_618],
      [0, 1, 0, 0, -185_116],
      [0, 0, 0, 2, -114_332],
      [2, 0, -2, 0, 58_793],
      [2, -1, -1, 0, 57_066],
      [2, 0, 1, 0, 53_322],
      [2, -1, 0, 0, 45_758],
      [0, 1, -1, 0, -40_923],
      [1, 0, 0, 0, -34_720],
      [0, 1, 1, 0, -30_383],
      [2, 0, 0, -2, 15_327],
      [0, 0, 1, 2, -12_528],
      [0, 0, 1, -2, 10_980],
      [4, 0, -1, 0, 10_675],
      [0, 0, 3, 0, 10_034],
      [4, 0, -2, 0, 8_548],
      [2, 1, -1, 0, -7_888],
      [2, 1, 0, 0, -6_766],
      [1, 0, -1, 0, -5_163],
      [1, 1, 0, 0, 4_987],
      [2, -1, 1, 0, 4_036],
      [2, 0, 2, 0, 3_994],
      [4, 0, 0, 0, 3_861],
      [2, 0, -3, 0, 3_665],
      [0, 1, -2, 0, -2_689],
      [2, 0, -1, 2, -2_602],
      [2, -1, -2, 0, 2_390],
      [1, 0, 1, 0, -2_348],
      [2, -2, 0, 0, 2_236],
      [0, 1, 2, 0, -2_120],
      [0, 2, 0, 0, -2_069],
      [2, -2, -1, 0, 2_048],
      [2, 0, 1, -2, -1_773],
      [2, 0, 0, 2, -1_595],
      [4, -1, -1, 0, 1_215],
      [0, 0, 2, 2, -1_110],
      [3, 0, -1, 0, -892],
      [2, 1, 1, 0, -810],
      [4, -1, -2, 0, 759],
      [0, 2, -1, 0, -713],
      [2, 2, -1, 0, -700],
      [2, 1, -2, 0, 691],
      [2, -1, 0, -2, 596],
      [4, 0, 1, 0, 549],
      [0, 0, 4, 0, 537],
      [4, -1, 0, 0, 520],
      [1, 0, -2, 0, -487],
      [2, 1, 0, -2, -399],
      [0, 0, 2, -2, -381],
      [1, 1, 1, 0, 351],
      [3, 0, -2, 0, -340],
      [4, 0, -3, 0, 330],
      [2, -1, 2, 0, 327],
      [0, 2, 1, 0, -323],
      [1, 1, -1, 0, 299],
      [2, 0, 3, 0, 294]
    ].freeze

    module_function

    def wrap360(degrees)
      degrees % 360.0
    end

    def sind(degrees)
      Math.sin(wrap360(degrees) * DEG)
    end

    def cosd(degrees)
      Math.cos(wrap360(degrees) * DEG)
    end

    # Julian Day for a Gregorian (or proleptic Gregorian) calendar instant.
    # `day` may include a fractional time of day in Universal Time.
    def julian_day(year, month, day)
      year, month = month <= 2 ? [year - 1, month + 12] : [year, month]
      a = (year / 100.0).floor
      b = 2 - a + (a / 4.0).floor
      (365.25 * (year + 4716)).floor + (30.6001 * (month + 1)).floor + day + b - 1524.5
    end

    # [year, month, day_with_fraction] from a Julian Day. Proleptic Gregorian.
    def civil(jd)
      z = (jd + 0.5).floor
      f = jd + 0.5 - z
      a = if z < 2_299_161
        z
      else
        alpha = ((z - 1_867_216.25) / 36_524.25).floor
        z + 1 + alpha - (alpha / 4.0).floor
      end
      b = a + 1524
      c = ((b - 122.1) / 365.25).floor
      d = (365.25 * c).floor
      e = ((b - d) / 30.6001).floor
      day = b - d - (30.6001 * e).floor + f
      month = e < 14 ? e - 1 : e - 13
      year = month > 2 ? c - 4716 : c - 4715
      [year, month, day]
    end

    # ΔT = TT − UT, in seconds. Espenak & Meeus polynomials (NASA).
    def delta_t(decimal_year)
      y = decimal_year
      if y < -500
        u = (y - 1820) / 100.0
        -20 + 32 * u * u
      elsif y < 500
        u = y / 100.0
        10583.6 - 1014.41 * u + 33.78311 * u**2 - 5.952053 * u**3 -
          0.1798452 * u**4 + 0.022174192 * u**5 + 0.0090316521 * u**6
      elsif y < 1600
        u = (y - 1000) / 100.0
        1574.2 - 556.01 * u + 71.23472 * u**2 + 0.319781 * u**3 -
          0.8503463 * u**4 - 0.005050998 * u**5 + 0.0083572073 * u**6
      elsif y < 1700
        t = y - 1600
        120 - 0.9808 * t - 0.01532 * t**2 + t**3 / 7129.0
      elsif y < 1800
        t = y - 1700
        8.83 + 0.1603 * t - 0.0059285 * t**2 + 0.00013336 * t**3 - t**4 / 1_174_000.0
      elsif y < 1860
        t = y - 1800
        13.72 - 0.332447 * t + 0.0068612 * t**2 + 0.0041116 * t**3 -
          0.00037436 * t**4 + 0.0000121272 * t**5 - 0.0000001699 * t**6 + 0.000000000875 * t**7
      elsif y < 1900
        t = y - 1860
        7.62 + 0.5737 * t - 0.251754 * t**2 + 0.01680668 * t**3 -
          0.0004473624 * t**4 + t**5 / 233_174.0
      elsif y < 1920
        t = y - 1900
        -2.79 + 1.494119 * t - 0.0598939 * t**2 + 0.0061966 * t**3 - 0.000197 * t**4
      elsif y < 1941
        t = y - 1920
        21.20 + 0.84493 * t - 0.076100 * t**2 + 0.0020936 * t**3
      elsif y < 1961
        t = y - 1950
        29.07 + 0.407 * t - t**2 / 233.0 + t**3 / 2547.0
      elsif y < 1986
        t = y - 1975
        45.45 + 1.067 * t - t**2 / 260.0 - t**3 / 718.0
      elsif y < 2005
        t = y - 2000
        63.86 + 0.3345 * t - 0.060374 * t**2 + 0.0017275 * t**3 + 0.000651814 * t**4 + 0.00002373599 * t**5
      elsif y < 2050
        t = y - 2000
        62.92 + 0.32217 * t + 0.005589 * t**2
      elsif y < 2150
        u = (y - 1820) / 100.0
        -20 + 32 * u * u - 0.5628 * (2150 - y)
      else
        u = (y - 1820) / 100.0
        -20 + 32 * u * u
      end
    end

    def decimal_year(jd)
      year, month, day = civil(jd)
      year + (month - 0.5) / 12.0 + (day - 1) / 365.25
    end

    def ut_to_tt(jd_ut)
      jd_ut + delta_t(decimal_year(jd_ut)) / 86_400.0
    end

    def tt_to_ut(jd_tt)
      jd_tt - delta_t(decimal_year(jd_tt)) / 86_400.0
    end

    # Apparent geocentric ecliptic longitude of the Sun (Meeus ch. 25).
    def solar_longitude(jd_tt)
      t = (jd_tt - J2000) / 36_525.0
      l0 = wrap360(280.46646 + 36_000.76983 * t + 0.0003032 * t * t)
      m = wrap360(357.52911 + 35_999.05029 * t - 0.0001537 * t * t)
      c = (1.914602 - 0.004817 * t - 0.000014 * t * t) * sind(m) +
        (0.019993 - 0.000101 * t) * sind(2 * m) +
        0.000289 * sind(3 * m)
      omega = 125.04 - 1934.136 * t
      wrap360(l0 + c - 0.00569 - 0.00478 * sind(omega))
    end

    # Geocentric ecliptic longitude of the Moon before nutation (Meeus ch. 47).
    def lunar_longitude(jd_tt)
      t = (jd_tt - J2000) / 36_525.0
      t2 = t * t
      t3 = t2 * t
      t4 = t3 * t
      lp = wrap360(218.3164477 + 481_267.88123421 * t - 0.0015786 * t2 + t3 / 538_841.0 - t4 / 65_194_000.0)
      d = wrap360(297.8501921 + 445_267.1114034 * t - 0.0018819 * t2 + t3 / 545_868.0 - t4 / 113_065_000.0)
      m = wrap360(357.5291092 + 35_999.0502909 * t - 0.0001536 * t2 + t3 / 24_490_000.0)
      mp = wrap360(134.9633964 + 477_198.8675055 * t + 0.0087414 * t2 + t3 / 69_699.0 - t4 / 14_712_000.0)
      f = wrap360(93.2720950 + 483_202.0175233 * t - 0.0036539 * t2 - t3 / 3_526_000.0 + t4 / 863_310_000.0)
      e = 1.0 - 0.002516 * t - 0.0000074 * t2
      e2 = e * e

      sigma = 0.0
      LUNAR_TERMS.each do |cd, cm, cmp, cf, coef|
        factor = cm.abs == 1 ? e : cm.abs == 2 ? e2 : 1.0
        sigma += coef * factor * sind(cd * d + cm * m + cmp * mp + cf * f)
      end
      sigma += 3958.0 * sind(119.75 + 131.849 * t)
      sigma += 1962.0 * sind(lp - f)
      sigma += 318.0 * sind(53.09 + 479_264.290 * t)
      wrap360(lp + sigma / 1_000_000.0)
    end

    def nutation_longitude(jd_tt)
      t = (jd_tt - J2000) / 36_525.0
      omega = 125.04452 - 1934.136261 * t
      -0.00478 * sind(omega)
    end

    def apparent_lunar_longitude(jd_tt)
      wrap360(lunar_longitude(jd_tt) + nutation_longitude(jd_tt))
    end

    # Lahiri (Chitra Paksha) ayanamsa, degrees.
    def lahiri_ayanamsa(jd_tt)
      t = (jd_tt - J2000) / 36_525.0
      23.85709233 + (5028.796195 * t + 1.1054348 * t * t) / 3600.0
    end

    def sidereal_solar_longitude(jd_tt)
      wrap360(solar_longitude(jd_tt) - lahiri_ayanamsa(jd_tt))
    end

    # Signed Moon-minus-Sun elongation in (-180, 180].
    def signed_elongation(jd_tt)
      angle = wrap360(apparent_lunar_longitude(jd_tt) - solar_longitude(jd_tt))
      angle > 180.0 ? angle - 360.0 : angle
    end

    # Elongation in [0, 360).
    def elongation(jd_tt)
      wrap360(apparent_lunar_longitude(jd_tt) - solar_longitude(jd_tt))
    end

    # Geometric altitude of the Sun's center at rise, degrees (negative).
    # 0.833° is refraction plus the solar semi-diameter. Dip grows with elevation.
    def sunrise_altitude(elevation_m)
      -(0.833 + 0.0353 * Math.sqrt([elevation_m, 0.0].max))
    end

    # Julian Day (UT) of sunrise on the given proleptic-Gregorian civil date,
    # evaluated in the location's civil offset.
    def sunrise_jd_ut(year, month, day, location)
      noon_ut_day = day + (12.0 - location.utc_offset) / 24.0
      jd_noon = julian_day(year, month, noon_ut_day)
      dt = delta_t(year + (month - 0.5) / 12.0)
      n = (jd_noon - J2000 - 0.0009 + dt / 86_400.0).round
      j_star = n + 0.0009 - location.longitude / 360.0
      mean_anomaly = wrap360(357.5291 + 0.98560028 * j_star)
      equation = 1.9148 * sind(mean_anomaly) + 0.0200 * sind(2 * mean_anomaly) + 0.0003 * sind(3 * mean_anomaly)
      lam = wrap360(mean_anomaly + equation + 180.0 + 102.9372)
      j_transit = J2000 + j_star + 0.0053 * sind(mean_anomaly) - 0.0069 * sind(2 * lam)
      sin_dec = sind(lam) * sind(23.4397)
      cos_dec = Math.cos(Math.asin(sin_dec))
      lat = location.latitude
      cos_hour = (sind(sunrise_altitude(location.elevation)) - sind(lat) * sin_dec) / (cosd(lat) * cos_dec)
      cos_hour = cos_hour.clamp(-1.0, 1.0)
      hour_angle = Math.acos(cos_hour) / DEG
      j_transit - hour_angle / 360.0
    end

    def refine_new_moon(jd_tt)
      previous = jd_tt
      previous_elongation = signed_elongation(previous)
      current = previous - previous_elongation / ELONGATION_RATE
      20.times do
        current_elongation = signed_elongation(current)
        return current if current_elongation.abs < 1e-8

        slope = (current_elongation - previous_elongation) / (current - previous)
        break if slope.abs < 1e-12

        nxt = current - current_elongation / slope
        previous = current
        previous_elongation = current_elongation
        current = nxt
      end
      current
    end

    # [previous_new_moon_tt, next_new_moon_tt] with previous <= jd_tt < next.
    def lunation_bounds(jd_tt)
      phase = elongation(jd_tt)
      previous = refine_new_moon(jd_tt - (phase / 360.0) * SYNODIC_MONTH)
      previous = refine_new_moon(previous - SYNODIC_MONTH) while previous > jd_tt + 1e-8
      nxt = refine_new_moon(previous + SYNODIC_MONTH)
      nxt = refine_new_moon(nxt + SYNODIC_MONTH) while nxt <= jd_tt + 1e-8
      [previous, nxt]
    end
  end
end
