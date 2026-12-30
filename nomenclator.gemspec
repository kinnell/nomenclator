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
    Parses person names from text or separate fields, cleans them up, formats them, flags placeholders, test records and other bad entries, and compares two names with a level, a score and reasons.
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
  spec.add_dependency "jaro_winkler", "~> 1.7", ">= 1.7.1"

  spec.required_ruby_version = Gem::Requirement.new(">= 3.3")
  spec.required_rubygems_version = Gem::Requirement.new(">= 2.0")
end
