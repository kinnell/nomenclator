# frozen_string_literal: true

require "jaro_winkler"

require_relative "nomenclator/errors"
require_relative "nomenclator/version"

require_relative "nomenclator/data_file"
require_relative "nomenclator/text_normalizer"
require_relative "nomenclator/letter_case"
require_relative "nomenclator/vocabulary"
require_relative "nomenclator/truncation"
require_relative "nomenclator/part_aliases"
require_relative "nomenclator/phrase_index"
require_relative "nomenclator/settings"
require_relative "nomenclator/configuration"

require_relative "nomenclator/word_capitalizer"
require_relative "nomenclator/word"
require_relative "nomenclator/word_sequence"
require_relative "nomenclator/segment"
require_relative "nomenclator/extractors"
require_relative "nomenclator/name_text"
require_relative "nomenclator/name_reader"
require_relative "nomenclator/parts"

require_relative "nomenclator/issue_detector"
require_relative "nomenclator/comparable_name"
require_relative "nomenclator/part_comparison"
require_relative "nomenclator/part_comparer"
require_relative "nomenclator/comparison"
require_relative "nomenclator/name_comparer"
require_relative "nomenclator/person_name"
require_relative "nomenclator/parser"
require_relative "nomenclator/fields_parser"
require_relative "nomenclator/name_capitalizer"
require_relative "nomenclator/part_normalizer"
require_relative "nomenclator/composition_builder"
require_relative "nomenclator/column_mapping"

module Nomenclator
  autoload :Model, File.expand_path("nomenclator/model", __dir__)

  CAPITALIZABLE_PARTS = %i[
    full_name
    first_name
    middle_name
    last_name
  ].freeze

  private_constant :CAPITALIZABLE_PARTS

  class << self
    def parse(input)
      Parser.call(input)
    end

    def parse_fields(fields)
      FieldsParser.call(fields)
    end

    def capitalize(text, as: :full_name)
      part_name = PersonName::PART_ALIASES.fetch(as, as)
      raise ArgumentError, "Unknown name part: #{as.inspect}" unless CAPITALIZABLE_PARTS.include?(part_name)
      return nil if text.nil?

      NameCapitalizer.new(text, as: part_name).call
    end

    def normalize(text, as: :full_name)
      normalizer_for(as).call(text)
    end

    def normalizer_for(part)
      PartNormalizer.new(part: part)
    end

    def composition_options(overrides = {})
      CompositionBuilder.call(overrides)
    end

    def parse!(input)
      person_name = parse(input)
      raise InvalidNameError, person_name.issues if person_name.rejected?

      person_name
    end
  end
end
