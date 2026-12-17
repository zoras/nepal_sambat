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

    def month_name(script: :roman)
      return Names.anala(script) if anala?
      return "#{Names.month(month, script)}-#{Names.month(skipped_month, script)}" if nhanla?

      Names.month(month, script)
    end

    def month_name_devanagari = month_name(script: :devanagari)
    def month_name_ranjana = month_name(script: :ranjana)

    def skipped_month_name(script: :roman)
      skipped_month && Names.month(skipped_month, script)
    end

    def tithi_name(script: :roman)
      Names.tithi_name(paksha, tithi, script:)
    end

    def tithi_name_devanagari = tithi_name(script: :devanagari)
    def tithi_name_ranjana = tithi_name(script: :ranjana)

    def paksha_name(script: :roman)
      Names.paksha_name(paksha, script:)
    end

    def paksha_name_devanagari = paksha_name(script: :devanagari)
    def paksha_name_ranjana = paksha_name(script: :ranjana)

    def to_s(script: :roman)
      case script
      when :roman
        "NS #{year} #{month_name} #{paksha_name} #{tithi_name}"
      when :devanagari
        "#{Names::ERA_DEVANAGARI} #{Names.digits(year, :devanagari)} #{month_name(script:)} #{paksha_name(script:)} #{tithi_name(script:)}"
      when :ranjana
        "#{Names::ERA_RANJANA} #{Names.digits(year, :ranjana)} #{month_name(script:)} #{paksha_name(script:)} #{tithi_name(script:)}"
      else
        fail ArgumentError, "unknown script #{script.inspect}"
      end
    end

    def format(pattern)
      pattern.gsub(/%[YMmNPpTtDwRrS%]/) do |token|
        case token
        when "%Y" then year.to_s
        when "%m" then month.to_s
        when "%M" then month_name
        when "%N" then month_name_devanagari
        when "%R" then month_name_ranjana
        when "%p" then paksha_name
        when "%P" then paksha_name_devanagari
        when "%r" then paksha_name_ranjana
        when "%t" then tithi.to_s
        when "%T" then tithi_name
        when "%D" then tithi_name_devanagari
        when "%S" then tithi_name_ranjana
        when "%w" then weekday.to_s
        when "%%" then "%"
        else token
        end
      end
    end
  end
end
