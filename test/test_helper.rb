# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "minitest/autorun"
require "nepal_sambat"
require "json"
require "open3"

module NepalSambat
  module TestHelpers
    def ns(year, month, day, **opts)
      Date.from_gregorian(year, month, day, **opts)
    end
  end
end
