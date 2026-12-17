# frozen_string_literal: true

require_relative "lib/nepal_sambat/version"

Gem::Specification.new do |spec|
  spec.name = "nepal_sambat"
  spec.version = NepalSambat::VERSION
  spec.authors = ["zoras"]
  spec.summary = "Lunar and solar Nepal Sambat calendars"
  spec.description = "Converts Gregorian civil days to traditional lunar Nepal Sambat from Meeus theory at Kathmandu sunrise, and to the fixed solar Nepal Sambat calendar."
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.2"
  spec.homepage = "https://github.com/zoras/nepal_sambat"
  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/zoras/nepal_sambat"
  spec.metadata["changelog_uri"] = "https://github.com/zoras/nepal_sambat/releases"
  spec.metadata["documentation_uri"] = "https://github.com/zoras/nepal_sambat#readme"
  spec.metadata["bug_tracker_uri"] = "https://github.com/zoras/nepal_sambat/issues"
  spec.metadata["rubygems_mfa_required"] = "true"
  spec.files = Dir["lib/**/*.rb", "exe/*", "LICENSE", "README.md", "docs/formulas.md", "docs/comparison.md", "docs/solar.md"]
  spec.bindir = "exe"
  spec.executables = ["nepal-sambat"]
  spec.require_paths = ["lib"]
end
