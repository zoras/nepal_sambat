# frozen_string_literal: true

module NepalSambat
  class SolarDate < Data.define(:gregorian, :year, :month, :day)
    MONTH_LENGTHS = [30, 30, 30, 30, 30, 29, 31, 31, 31, 31, 31, 31].freeze

    def self.leap?(year)
      ::Date.leap?(year + 880)
    end

    def self.month_length(year, month)
      length = MONTH_LENGTHS.fetch(month - 1)
      month == 6 && leap?(year) ? length + 1 : length
    end

    def self.from_gregorian(*args)
      build(coerce(args))
    end

    def self.from_parts(year:, month:, day:)
      fail ArgumentError, "month must be 1..12" unless month.is_a?(Integer) && month.between?(1, 12)

      length = month_length(year, month)
      unless day.is_a?(Integer) && day.between?(1, length)
        fail UnknownDate, "no solar Nepal Sambat date #{year}-#{month}-#{day}"
      end

      offset = (1...month).sum { |index| month_length(year, index) } + day - 1
      new(gregorian: year_start(year) + offset, year:, month:, day:)
    end

    def self.build(date)
      ns_year = if date.month > 10 || (date.month == 10 && date.day >= 20)
        date.year - 879
      else
        date.year - 880
      end
      offset = (date - year_start(ns_year)).to_i

      MONTH_LENGTHS.each_index do |index|
        month = index + 1
        length = month_length(ns_year, month)
        return new(gregorian: date, year: ns_year, month:, day: offset + 1) if offset < length

        offset -= length
      end

      fail Error, "solar year #{ns_year} does not contain #{date}"
    end
    private_class_method :build

    def self.year_start(year)
      ::Date.new(year + 879, 10, 20)
    end
    private_class_method :year_start

    def self.coerce(args)
      if args.length == 3 && args.all?(Integer)
        ::Date.new(*args)
      elsif args.length == 1 && args[0].is_a?(::Date)
        args[0]
      else
        fail ArgumentError, "expected year, month, day or a Date"
      end
    end
    private_class_method :coerce

    def leap? = self.class.leap?(year)
    def to_gregorian = gregorian

    def month_name(script: :roman)
      Names.month(month, script)
    end

    def month_name_devanagari = month_name(script: :devanagari)
    def month_name_ranjana = month_name(script: :ranjana)

    def weekday
      Names::WEEKDAYS.fetch(gregorian.wday)
    end

    def to_s(script: :roman)
      case script
      when :roman
        "NS #{year} #{month_name} #{day}"
      when :devanagari
        "#{Names::ERA_DEVANAGARI} #{Names.digits(year, :devanagari)} #{month_name(script:)} #{Names.digits(day, :devanagari)}"
      when :ranjana
        "#{Names::ERA_RANJANA} #{Names.digits(year, :ranjana)} #{month_name(script:)} #{Names.digits(day, :ranjana)}"
      else
        fail ArgumentError, "unknown script #{script.inspect}"
      end
    end
  end
end
