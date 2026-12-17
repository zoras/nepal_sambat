# frozen_string_literal: true

require "date"
require "time"

require_relative "nepal_sambat/version"
require_relative "nepal_sambat/location"
require_relative "nepal_sambat/names"
require_relative "nepal_sambat/astronomy"
require_relative "nepal_sambat/date"
require_relative "nepal_sambat/solar_date"
require_relative "nepal_sambat/calendar"

module NepalSambat
  class Error < StandardError; end
  class UnknownDate < Error; end
end
