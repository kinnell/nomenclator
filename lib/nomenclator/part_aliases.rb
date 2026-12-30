# frozen_string_literal: true

module Nomenclator
  module PartAliases
    class << self
      def resolve(parts)
        raise ArgumentError, "Expected a hash of name parts, got: #{parts.class}" unless parts.respond_to?(:to_hash)

        parts.to_hash.each_with_object({}) do |(name, value), resolved_parts|
          symbol_name = name.respond_to?(:to_sym) ? name.to_sym : name
          part_name = PersonName::PART_ALIASES.fetch(symbol_name, symbol_name)
          raise ArgumentError, "More than one value for the name part: #{part_name}" if resolved_parts.key?(part_name)

          resolved_parts[part_name] = value
        end
      end
    end
  end

  private_constant :PartAliases
end
