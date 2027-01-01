# frozen_string_literal: true

module Nomenclator
  class FormatValidator
    def initialize(formats)
      @formats = formats
      @validated_names = Set.new
    end

    def validate!(format_name, included_by: [])
      return if @validated_names.include?(format_name)

      format_names = [*included_by, format_name]
      raise ArgumentError, "The format includes itself: #{format_names.join(' > ')}" if included_by.include?(format_name)

      value_names = @formats.fetch(format_name).value_names.map { |value_name| NameFormatter::ALIASES.fetch(value_name, value_name) }
      unknown_names = value_names - @formats.keys - NameFormatter::VALUE_NAMES
      raise ArgumentError, "Unknown names in the format #{format_name}: #{unknown_names.join(', ')}" if unknown_names.any?

      included_format_names = value_names & @formats.keys
      included_format_names.each { |included_format_name| validate!(included_format_name, included_by: format_names) }

      @validated_names << format_name
    end
  end

  private_constant :FormatValidator
end
