# frozen_string_literal: true

require "yaml"

RSpec::Matchers.define :contain_only_text do
  match do |path|
    @other_values = find_other_values(YAML.safe_load_file(path))
    @other_values.empty?
  end

  failure_message do |path|
    "expected #{path} to contain only text, but found: #{@other_values.map(&:inspect).join(', ')}"
  end

  def find_other_values(value)
    case value
    when Hash
      value.flat_map { |key, nested_value| find_other_values(key) + find_other_values(nested_value) }
    when Array
      value.flat_map { |nested_value| find_other_values(nested_value) }
    when String
      value.strip.empty? ? [value] : []
    else
      [value]
    end
  end
end

RSpec::Matchers.define :repeat_a_key do
  match do |path|
    mappings = YAML.parse_file(path).grep(Psych::Nodes::Mapping)
    @repeated_keys = mappings.flat_map { |mapping| find_repeated_keys(mapping) }
    @repeated_keys.any?
  end

  failure_message_when_negated do |path|
    "expected #{path} not to repeat a key, but found: #{@repeated_keys.join(', ')}"
  end

  def find_repeated_keys(mapping)
    keys = mapping.children.each_slice(2).map { |key, _value| key.value }
    keys.tally.select { |_key, count| count > 1 }.keys
  end
end
