# frozen_string_literal: true

require_relative "lib/nomenclator/version"

Gem::Specification.new do |spec|
  spec.name = "nomenclator"
  spec.version = Nomenclator::VERSION
  spec.platform = Gem::Platform::RUBY
  spec.authors = ["Kinnell Shah"]
  spec.email = ["kinnell@gmail.com"]

  spec.summary = "Parses, formats, validates and compares person names"
  spec.description = <<~TEXT
    Parses, formats, validates and compares person names. Functionality is in active development and nothing is usable yet.
  TEXT

  spec.homepage = "https://github.com/kinnell/nomenclator"
  spec.license = "MIT"

  spec.metadata["github_repo"] = "ssh://github.com/kinnell/nomenclator"
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "https://github.com/kinnell/nomenclator/blob/main/CHANGELOG.md"
  spec.metadata["bug_tracker_uri"] = "https://github.com/kinnell/nomenclator/issues"
  spec.metadata["rubygems_mfa_required"] = "true"

  spec.files = Dir["lib/**/*", "LICENSE", "*.md"]

  spec.require_paths = ["lib"]
  spec.required_ruby_version = Gem::Requirement.new(">= 3.0")
  spec.required_rubygems_version = Gem::Requirement.new(">= 2.0")
end
