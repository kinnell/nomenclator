# frozen_string_literal: true

require "nomenclator"

RSpec.configure do |config|
  config.disable_monkey_patching!
  config.filter_run_when_matching :focus
  config.pattern = "**/*.spec.rb"

  config.before do
    Nomenclator.reset_configuration!
  end
end
