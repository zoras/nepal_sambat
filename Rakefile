# frozen_string_literal: true

require "bundler/gem_tasks"
require "rake/testtask"
require_relative "tasks/version"

Rake::TestTask.new(:test) do |task|
  task.libs << "test" << "lib"
  task.test_files = FileList["test/**/*_test.rb"]
end

namespace :version do
  desc "Bump NepalSambat::VERSION by major, minor, or patch (default: patch)"
  task :bump, [:level] do |_task, args|
    current, updated = NepalSambat::VersionFile.rewrite(
      "lib/nepal_sambat/version.rb",
      args[:level] || "patch",
      lock_path: "Gemfile.lock"
    )
    puts "#{current} -> #{updated}"
  end
end

task default: :test
