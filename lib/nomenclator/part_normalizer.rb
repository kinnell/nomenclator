# frozen_string_literal: true

module Nomenclator
  PartNormalizer = Data.define(:part) do
    def initialize(part:)
      part = PersonName::PART_ALIASES.fetch(part, part)
      accepted_parts = [:full_name, *PersonName::TEXT_PART_NAMES]
      raise ArgumentError, "Unknown name part: #{part.inspect}" unless accepted_parts.include?(part)

      super
    end

    def call(value)
      text = TextNormalizer.call(value)
      return nil if text.empty?
      return text if NameText.new(text).organization_name?

      if part == :name_suffix
        Vocabulary::Suffixes.standardize(text)
      else
        NameCapitalizer.new(text, as: part).call
      end
    end
  end

  private_constant :PartNormalizer
end
