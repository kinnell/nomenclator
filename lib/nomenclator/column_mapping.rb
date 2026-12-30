# frozen_string_literal: true

module Nomenclator
  module ColumnMapping
    class << self
      def reverse(columns_by_part)
        columns_by_part = PartAliases.resolve(columns_by_part)
        raise ArgumentError, "Expected a mapping of name parts to columns" if columns_by_part.empty?

        unknown_part_names = columns_by_part.keys - PersonName::PART_NAMES
        raise ArgumentError, "Unknown name parts: #{unknown_part_names.join(', ')}. The keys of the mapping are the name parts, and the values are the columns" if unknown_part_names.any?

        columns = columns_by_part.values.map(&:to_sym)
        repeated_columns = columns.tally.select { |_column, count| count > 1 }.keys
        raise ArgumentError, "More than one name part for the columns: #{repeated_columns.join(', ')}" if repeated_columns.any?

        columns.zip(columns_by_part.keys).to_h
      end
    end
  end

  private_constant :ColumnMapping
end
