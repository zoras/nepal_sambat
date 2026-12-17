# frozen_string_literal: true

module NepalSambat
  module VersionFile
    VERSION_PATTERN = /VERSION = "(\d+\.\d+\.\d+)"/

    def self.bump(version, level)
      major, minor, patch = split(version)

      case level.to_s
      when "major" then "#{major + 1}.0.0"
      when "minor" then "#{major}.#{minor + 1}.0"
      when "patch" then "#{major}.#{minor}.#{patch + 1}"
      else
        fail ArgumentError, "level must be major, minor, or patch (got #{level.inspect})"
      end
    end

    def self.rewrite(path, level, lock_path: nil)
      source = File.read(path)
      current = source[VERSION_PATTERN, 1] or fail "VERSION not found in #{path}"
      updated = bump(current, level)
      lock = lock_path && File.read(lock_path)
      needle = "nepal_sambat (#{current})"
      fail "Gemfile.lock has no #{needle}" if lock && !lock.include?(needle)

      File.write(path, source.sub(%(VERSION = "#{current}"), %(VERSION = "#{updated}")))
      File.write(lock_path, lock.gsub(needle, "nepal_sambat (#{updated})")) if lock
      [current, updated]
    end

    def self.split(version)
      parts = version.split(".")
      unless parts.size == 3 && parts.all? { |part| part.match?(/\A\d+\z/) }
        fail ArgumentError, "version must be major.minor.patch"
      end

      parts.map { |part| Integer(part) }
    end
    private_class_method :split
  end
end
