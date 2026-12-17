# frozen_string_literal: true

require "test_helper"

module NepalSambat
  class DateTest < Minitest::Test
    include TestHelpers

    FIXTURES = JSON.parse(File.read(File.expand_path("fixtures/golden_dates.json", __dir__)))

    def test_golden_dates
      FIXTURES.each do |row|
        date = Date.from_gregorian(::Date.iso8601(row.fetch("gregorian")))
        assert_equal row["year"], date.year, row["gregorian"] if row.key?("year")
        assert_equal row["month"], date.month, row["gregorian"] if row.key?("month")
        assert_equal row["month_name"], date.month_name, row["gregorian"] if row.key?("month_name")
        assert_equal row["month_type"], date.month_type, row["gregorian"] if row.key?("month_type")
        assert_equal row["paksha"].to_sym, date.paksha, row["gregorian"] if row.key?("paksha")
        assert_equal row["tithi"], date.tithi, row["gregorian"] if row.key?("tithi")
        assert_equal row["tithi_name"], date.tithi_name, row["gregorian"] if row.key?("tithi_name")
        assert_equal row["tithi_type"], date.tithi_type, row["gregorian"] if row.key?("tithi_type")
        assert_equal row["weekday"].to_sym, date.weekday, row["gregorian"] if row.key?("weekday")
        assert_equal row["skipped_month_name"], date.skipped_month_name, row["gregorian"] if row.key?("skipped_month_name")
        assert_equal row["anala"], date.anala?, row["gregorian"] if row.key?("anala")
        assert_equal row["nhanla"], date.nhanla?, row["gregorian"] if row.key?("nhanla")
      end
    end

    def test_string_form_and_format
      date = ns(2026, 12, 17)

      assert_equal "NS 1147 Thinlā Thwa Aṣṭamī", date.to_s
      assert_equal "ने.सं. ११४७ थिंला थ्व अष्टमी", date.to_s(script: :devanagari)
      assert_equal "𑐣𑐾.𑐳𑑄 𑑑𑑑𑑔𑑗 𑐠𑐶𑑄𑐮𑐵 𑐠𑑂𑐰𑑅 𑐀𑐲𑑂𑐚𑐩𑐷", date.to_s(script: :ranjana)
      assert_equal "1147 Thinlā Thwa Aṣṭamī", date.format("%Y %M %p %T")
      assert_equal "𑐠𑐶𑑄𑐮𑐵 𑐠𑑂𑐰𑑅 𑐀𑐲𑑂𑐚𑐩𑐷", date.format("%R %r %S")
      assert_equal "थिंला", date.month_name_devanagari
      assert_equal "𑐠𑐶𑑄𑐮𑐵", date.month_name_ranjana
      assert_equal "𑐀𑐣𑐮𑐵", ns(2026, 5, 17).month_name_ranjana
      assert_equal "𑐥𑑂𑐰𑑃𑐴𑐾𑐮𑐵-𑐳𑐶𑐮𑐵", ns(1983, 1, 20).month_name_ranjana
      assert_equal "𑐳𑐶𑐮𑐵", ns(1983, 1, 20).skipped_month_name(script: :ranjana)
      assert_raises(ArgumentError) { date.to_s(script: :newar) }
      assert_equal :thursday, date.weekday
      assert_equal ::Date.new(2026, 12, 17), date.to_gregorian
      refute date.repeated?
      refute date.skipped?
      refute date.analā?
      refute date.nhanlā?
    end

    def test_constructor_accepts_a_date_and_ignores_time_of_day
      via_date = Date.new(::Date.new(2026, 12, 17))
      morning = Date.from_gregorian(Time.new(2026, 12, 5, 0, 5, 0, "+05:45"))
      night = Date.from_gregorian(Time.new(2026, 12, 5, 23, 55, 0, "+05:45"))
      utc = Date.from_gregorian(Time.new(2026, 12, 5, 10, 0, 0, "+00:00"))

      assert_equal ns(2026, 12, 17), via_date
      assert_equal morning, night
      assert_equal morning.gregorian, utc.gregorian
      assert_equal 12, morning.tithi
    end

    def test_round_trip_of_golden_dates
      FIXTURES.each do |row|
        original = Date.from_gregorian(::Date.iso8601(row.fetch("gregorian")))
        restored = Date.from_parts(
          year: original.year,
          month: original.month,
          paksha: original.paksha,
          tithi: original.tithi,
          month_type: original.month_type,
          tithi_type: original.tithi_type
        )

        assert_equal original.gregorian, restored.gregorian, row["gregorian"]
      end
    end

    def test_tithi_types_in_2026_match_the_previous_day
      found = { 8 => false, 9 => false }

      (::Date.new(2026, 1, 1)..::Date.new(2026, 12, 31)).each do |day|
        date = Date.from_gregorian(day)
        previous = Date.from_gregorian(day - 1)
        step = (date.lunar_day - previous.lunar_day) % 30

        case date.tithi_type
        when 8
          assert_equal 0, step, day.to_s
          found[8] = true
        when 9
          assert_equal 2, step, day.to_s
          found[9] = true
        else
          assert_equal 0, date.tithi_type, day.to_s
          assert_equal 1, step, day.to_s
        end
      end

      assert found[8], "expected a repeated tithi in 2026"
      assert found[9], "expected a skipped tithi in 2026"
    end

    def test_skipped_tithi_has_no_civil_day
      assert_raises(UnknownDate) do
        Date.from_parts(year: 1146, month: 8, paksha: :thwa, tithi: 1, month_type: 0, tithi_type: 0)
      end
    end

    def test_dates_far_from_j2000_stay_well_formed
      [ns(1000, 6, 15), ns(2100, 1, 1)].each do |date|
        assert_includes 1..12, date.month
        assert_includes 1..15, date.tithi
        assert_includes %i[thwa ga], date.paksha
        assert_in_delta date.gregorian.year - 879, date.year, 2
      end
    end

    def test_cli_prints_the_anchor_and_rejects_a_bad_date
      root = File.expand_path("..", __dir__)
      ruby = RbConfig.ruby
      exe = File.join(root, "exe", "nepal-sambat")
      env = { "RUBYLIB" => File.join(root, "lib") }

      out, status = Open3.capture2(env, ruby, exe, "2026-12-17")
      assert status.success?
      assert_equal "NS 1147 Thinlā Thwa Aṣṭamī\n", out

      _err, bad = Open3.capture2e(env, ruby, exe, "not-a-date")
      refute bad.success?
    end
  end
end
