# frozen_string_literal: true

require "open3"
require "rbconfig"

RSpec::Matchers.define :print_in_a_new_process do |expected_text|
  match do |script|
    library_path = File.expand_path("../../../lib", __dir__)
    @printed_text, @status = Open3.capture2e(RbConfig.ruby, "-I", library_path, "-e", script)
    @status.success? && @printed_text.strip == expected_text
  end

  failure_message do
    "expected the script to print #{expected_text.inspect}, but it printed #{@printed_text.strip.inspect} and exited with #{@status.exitstatus}"
  end
end
