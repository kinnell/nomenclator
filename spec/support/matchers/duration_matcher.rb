# frozen_string_literal: true

require "timeout"

RSpec::Matchers.define :finish_within_seconds do |seconds|
  supports_block_expectations

  match do |block|
    Timeout.timeout(seconds, &block)
    true
  rescue Timeout::Error
    false
  end

  failure_message do
    "expected the block to finish within #{seconds} seconds"
  end
end
