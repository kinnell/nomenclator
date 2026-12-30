# frozen_string_literal: true

module Nomenclator
  module CompositionBuilder
    DEFAULT_OPTIONS = {
      mapping: {
        first_name: :first_name,
        middle_name: :middle_name,
        last_name: :last_name,
        name_suffix: :name_suffix,
      }.freeze,
      allow_nil: true,
    }.freeze

    class << self
      def call(overrides = {})
        validate_option_names!(overrides.keys)

        options_with_defaults = DEFAULT_OPTIONS.merge(overrides)
        mapping, allow_nil = options_with_defaults.values_at(:mapping, :allow_nil)
        part_names = mapping.values.map { |part_name| PersonName::PART_ALIASES.fetch(part_name, part_name) }
        validate_part_names!(part_names)

        options = {}
        options[:class_name] = PersonName.name
        options[:mapping] = mapping.keys.zip(part_names).to_h

        options[:constructor] = ->(*values) do
          fields = part_names.zip(values).to_h
          Nomenclator.parse_fields(fields)
        end

        options[:converter] = ->(value) do
          person_name = convert_to_person_name(value)
          next person_name unless person_name.blank?

          allow_nil ? nil : PersonName.new(raw_input: person_name.raw_input)
        end

        options[:allow_nil] = allow_nil
        options
      end

      private

      def validate_option_names!(option_names)
        unknown_option_names = option_names - DEFAULT_OPTIONS.keys
        raise ArgumentError, "Unknown options: #{unknown_option_names.join(', ')}. Expected :mapping or :allow_nil" if unknown_option_names.any?
      end

      def validate_part_names!(part_names)
        unknown_part_names = part_names - PersonName::PART_NAMES
        list_part_names = part_names & PersonName::LIST_PART_NAMES
        repeated_part_names = part_names.uniq.select { |part_name| part_names.count(part_name) > 1 }

        raise ArgumentError, "Expected a mapping of columns to name parts" if part_names.empty?
        raise ArgumentError, "Unknown name parts: #{unknown_part_names.join(', ')}" if unknown_part_names.any?
        raise ArgumentError, "Name parts that hold a list cannot be mapped to a column: #{list_part_names.join(', ')}" if list_part_names.any?
        raise ArgumentError, "More than one column for the name parts: #{repeated_part_names.join(', ')}" if repeated_part_names.any?
      end

      def convert_to_person_name(value)
        return value if value.is_a?(PersonName)

        value.respond_to?(:to_hash) ? Nomenclator.parse_fields(value.to_hash) : Nomenclator.parse(value)
      end
    end
  end

  private_constant :CompositionBuilder
end
