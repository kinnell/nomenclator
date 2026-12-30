# frozen_string_literal: true

source "https://rubygems.org"

gemspec

group :development, :test do
  gem "activerecord", *ENV.fetch("ACTIVE_RECORD_VERSION", ">= 7.2, < 9.0").split(", ")
  gem "rake", "~> 13.0"
  gem "rspec", "~> 3.13"
  gem "rspec-core", "~> 3.13"
  gem "rspec-expectations", "~> 3.13"
  gem "rspec-mocks", "~> 3.13"
  gem "sqlite3", "~> 2.1"
end

group :development do
  gem "fuubar"
  gem "rubocop", "~> 1.70"
end
