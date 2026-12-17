# frozen_string_literal: true

require "test_helper"

module NepalSambat
  class SolarDateTest < Minitest::Test
    def test_anchor_days
      new_year = SolarDate.from_gregorian(2026, 10, 20)
      assert_equal "NS 1147 Kachhalā 1", new_year.to_s
      assert_equal 1, new_year.month
      assert_equal 1, new_year.day
      assert_equal :tuesday, new_year.weekday

      assert_equal "NS 1146 Kaulā 31", SolarDate.from_gregorian(2026, 10, 19).to_s
      assert_equal "NS 1147 Thinlā 1", SolarDate.from_gregorian(2026, 11, 19).to_s
      assert_equal "NS 1147 Kachhalā 30", SolarDate.from_gregorian(2026, 11, 18).to_s

      thinla = SolarDate.from_gregorian(::Date.new(2026, 12, 17))
      assert_equal "NS 1147 Thinlā 29", thinla.to_s
      assert_equal 1147, thinla.year
      assert_equal 2, thinla.month
      assert_equal 29, thinla.day
      assert_equal :thursday, thinla.weekday
      assert_equal "ने.सं. ११४७ थिंला २९", thinla.to_s(script: :devanagari)
      assert_equal "𑐣𑐾.𑐳𑑄 𑑑𑑑𑑔𑑗 𑐠𑐶𑑄𑐮𑐵 𑑒𑑙", thinla.to_s(script: :ranjana)
      assert_raises(ArgumentError) { thinla.to_s(script: :newar) }
    end

    def test_leap_day_lands_in_chaula
      assert SolarDate.leap?(1144)
      refute SolarDate.leap?(1147)
      assert_equal 30, SolarDate.month_length(1144, 6)
      assert_equal 29, SolarDate.month_length(1147, 6)

      assert_equal "NS 1144 Chillā 30", SolarDate.from_gregorian(2024, 3, 17).to_s
      assert_equal "NS 1144 Chaulā 1", SolarDate.from_gregorian(2024, 3, 18).to_s
      assert_equal "NS 1144 Chaulā 30", SolarDate.from_gregorian(2024, 4, 16).to_s
      assert_equal "NS 1147 Chillā 30", SolarDate.from_gregorian(2027, 3, 18).to_s
      assert_equal "NS 1147 Chaulā 1", SolarDate.from_gregorian(2027, 3, 19).to_s
      assert_equal "NS 1144 Bachhalā 1", SolarDate.from_gregorian(2024, 4, 17).to_s
      assert_equal "NS 1147 Bachhalā 1", SolarDate.from_gregorian(2027, 4, 17).to_s
    end

    def test_round_trip_covers_a_common_year_and_a_leap_year
      [1147, 1144, 0].each do |year|
        finish = SolarDate.from_parts(year: year + 1, month: 1, day: 1).gregorian - 1
        date = SolarDate.from_parts(year:, month: 1, day: 1).gregorian
        count = 0

        while date <= finish
          solar = SolarDate.from_gregorian(date)
          restored = SolarDate.from_parts(year: solar.year, month: solar.month, day: solar.day)

          assert_equal year, solar.year, date.to_s
          assert_equal date, restored.gregorian, date.to_s
          assert_equal solar, restored
          date += 1
          count += 1
        end

        assert_equal SolarDate.leap?(year) ? 366 : 365, count
      end
    end

    def test_missing_day_and_bad_month
      assert_raises(UnknownDate) { SolarDate.from_parts(year: 1147, month: 6, day: 30) }
      assert_raises(UnknownDate) { SolarDate.from_parts(year: 1147, month: 1, day: 0) }
      assert_raises(ArgumentError) { SolarDate.from_parts(year: 1147, month: 13, day: 1) }
    end

    def test_epoch_and_century_leaps
      assert_equal "NS 0 Kachhalā 1", SolarDate.from_gregorian(879, 10, 20).to_s
      assert SolarDate.leap?(1120)
      refute SolarDate.leap?(1020)
    end

    def test_cli_prints_the_solar_date
      root = File.expand_path("..", __dir__)
      ruby = RbConfig.ruby
      exe = File.join(root, "exe", "nepal-sambat")
      env = { "RUBYLIB" => File.join(root, "lib") }

      out, status = Open3.capture2(env, ruby, exe, "--solar", "2026-12-17")
      assert status.success?
      assert_equal "NS 1147 Thinlā 29\n", out
    end
  end
end
