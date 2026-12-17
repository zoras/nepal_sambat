# frozen_string_literal: true

require "test_helper"
require "tmpdir"
require_relative "../tasks/version"

module NepalSambat
  class VersionBumpTest < Minitest::Test
    def test_patch
      assert_equal "0.1.2", VersionFile.bump("0.1.1", "patch")
      assert_equal "1.2.10", VersionFile.bump("1.2.9", :patch)
    end

    def test_minor_resets_patch
      assert_equal "0.2.0", VersionFile.bump("0.1.1", "minor")
    end

    def test_major_resets_minor_and_patch
      assert_equal "1.0.0", VersionFile.bump("0.1.1", "major")
    end

    def test_unknown_level
      error = assert_raises(ArgumentError) { VersionFile.bump("0.1.1", "pre") }
      assert_match "major, minor, or patch", error.message
    end

    def test_rejects_a_version_that_is_not_three_numbers
      assert_raises(ArgumentError) { VersionFile.bump("0.1", "patch") }
    end

    def test_rewrite_updates_the_version_file_and_lock
      Dir.mktmpdir do |dir|
        version = File.join(dir, "version.rb")
        lock = File.join(dir, "Gemfile.lock")
        File.write(version, <<~RUBY)
          # frozen_string_literal: true

          module NepalSambat
            VERSION = "0.1.1"
          end
        RUBY
        File.write(lock, "    nepal_sambat (0.1.1)\n  nepal_sambat (0.1.1)\n")

        assert_equal ["0.1.1", "0.2.0"], VersionFile.rewrite(version, "minor", lock_path: lock)
        assert_match 'VERSION = "0.2.0"', File.read(version)
        assert_equal "    nepal_sambat (0.2.0)\n  nepal_sambat (0.2.0)\n", File.read(lock)
      end
    end

    def test_rewrite_leaves_the_version_file_when_the_lock_is_missing_the_entry
      Dir.mktmpdir do |dir|
        version = File.join(dir, "version.rb")
        lock = File.join(dir, "Gemfile.lock")
        source = %(module NepalSambat\n  VERSION = "0.1.1"\nend\n)
        File.write(version, source)
        File.write(lock, "minitest (5.27.0)\n")

        assert_raises(RuntimeError) { VersionFile.rewrite(version, "patch", lock_path: lock) }
        assert_equal source, File.read(version)
        assert_equal "minitest (5.27.0)\n", File.read(lock)
      end
    end
  end
end
