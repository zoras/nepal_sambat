# frozen_string_literal: true

require_relative "lib/nepal_sambat/version"

Gem::Specification.new do |spec|
  spec.name = "nepal_sambat"
  spec.version = NepalSambat::VERSION
  spec.authors = ["zoras"]
  spec.summary = "Astronomical Nepal Sambat lunisolar calendar"
  spec.description = "Converts Gregorian civil days to traditional lunar Nepal Sambat dates from Meeus solar and lunar theory, evaluated at Kathmandu sunrise."
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"
  spec.metadata["rubygems_mfa_required"] = "true"
  spec.files = Dir["lib/**/*.rb", "exe/*", "LICENSE", "README.md"]
  spec.bindir = "exe"
  spec.executables = ["nepal-sambat"]
  spec.require_paths = ["lib"]
end
