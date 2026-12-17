# frozen_string_literal: true

module NepalSambat
  class Date < Data.define(
    :gregorian, :year, :month, :month_type, :paksha, :tithi,
    :lunar_day, :tithi_type, :weekday, :skipped_month
  )
    def self.from_gregorian(*args, latitude: nil, longitude: nil, elevation: nil, utc_offset: nil)
      location = Location.build(latitude:, longitude:, elevation:, utc_offset:)
      Calendar.build(coerce(args, location), location)
    end

    def self.new(*args, **kwargs)
      if args.length == 1 && (args[0].is_a?(::Date) || args[0].is_a?(::Time))
        from_gregorian(args[0], **kwargs)
      else
        super
      end
    end

    def self.from_parts(year:, month:, paksha:, tithi:, month_type: 0, tithi_type: 0, **location_args)
      location = Location.build(**location_args)
      paksha = paksha.to_sym
      start = ::Date.new(year + 879, 9, 1)
      finish = ::Date.new(year + 881, 2, 1)
      match = (start..finish).find do |day|
        found = Calendar.build(day, location)
        found.year == year && found.month == month && found.paksha == paksha &&
          found.tithi == tithi && found.month_type == month_type && found.tithi_type == tithi_type
      end
      fail UnknownDate, "no Nepal Sambat date #{year}-#{month}.#{month_type} #{paksha} #{tithi}.#{tithi_type}" unless match

      Calendar.build(match, location)
    end

    def self.coerce(args, location)
      if args.length == 3 && args.all?(Integer)
        ::Date.new(*args)
      elsif args.length == 1
        civil_date(args[0], location)
      else
        fail ArgumentError, "expected year, month, day or a Date or Time"
      end
    end
    private_class_method :coerce

    def self.civil_date(value, location)
      case value
      when ::Time
        local = value.getlocal(location.utc_offset_seconds)
        ::Date.new(local.year, local.month, local.day)
      when ::DateTime
        local = value.to_time.getlocal(location.utc_offset_seconds)
        ::Date.new(local.year, local.month, local.day)
      when ::Date
        value
      else
        fail ArgumentError, "expected a Date or Time, got #{value.class}"
      end
    end
    private_class_method :civil_date

    def to_gregorian = gregorian

    def anala? = month_type == 3
    alias_method :analā?, :anala?

    def nhanla? = month_type == 4
    alias_method :nhanlā?, :nhanla?

    def repeated? = tithi_type == 8
    def skipped? = tithi_type == 9

    def month_name
      return Names::ANALA_ROMAN if anala?
      return "#{Names.roman_month(month)}-#{Names.roman_month(skipped_month)}" if nhanla?

      Names.roman_month(month)
    end

    def month_name_devanagari
      return Names::ANALA_DEVANAGARI if anala?
      return "#{Names.devanagari_month(month)}-#{Names.devanagari_month(skipped_month)}" if nhanla?

      Names.devanagari_month(month)
    end

    def skipped_month_name
      skipped_month && Names.roman_month(skipped_month)
    end

    def tithi_name
      Names.tithi_name(paksha, tithi)
    end

    def tithi_name_devanagari
      Names.tithi_name(paksha, tithi, script: :devanagari)
    end

    def paksha_name
      Names.paksha_name(paksha)
    end

    def paksha_name_devanagari
      Names.paksha_name(paksha, script: :devanagari)
    end

    def to_s(script: :roman)
      if script == :devanagari
        "ने.सं. #{Names.devanagari_digits(year)} #{month_name_devanagari} #{paksha_name_devanagari} #{tithi_name_devanagari}"
      else
        "NS #{year} #{month_name} #{paksha_name} #{tithi_name}"
      end
    end

    def format(pattern)
      pattern.gsub(/%[YMmNPpTtDw%]/) do |token|
        case token
        when "%Y" then year.to_s
        when "%m" then month.to_s
        when "%M" then month_name
        when "%N" then month_name_devanagari
        when "%p" then paksha_name
        when "%P" then paksha_name_devanagari
        when "%t" then tithi.to_s
        when "%T" then tithi_name
        when "%D" then tithi_name_devanagari
        when "%w" then weekday.to_s
        when "%%" then "%"
        else token
        end
      end
    end
  end
end
