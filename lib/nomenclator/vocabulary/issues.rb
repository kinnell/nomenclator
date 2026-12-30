# frozen_string_literal: true

module Nomenclator
  module Vocabulary
    module Issues
      DATA = DataFile.load("flagged_phrases")
      NEWBORN_WORDS = DATA.fetch("newborn_words")

      PHRASES_ANYWHERE = DATA.fetch("phrases_anywhere").transform_keys(&:to_sym).freeze
      PHRASES_STARTING_FIRST_NAMES = DATA.fetch("phrases_starting_first_names").transform_keys(&:to_sym).merge(newborn_placeholder: NEWBORN_WORDS).freeze
      PHRASES_IN_MIDDLE_NAMES = { newborn_placeholder: NEWBORN_WORDS }.freeze
      ENTIRE_NAMES = DATA.fetch("entire_names").transform_keys(&:to_sym).freeze
      REPEATED_NAMES = DATA.fetch("repeated_names").transform_keys(&:to_sym).freeze
      ENTIRE_FIRST_NAMES_WITH_SLASH = DATA.fetch("entire_first_names_with_slash").transform_keys(&:to_sym).freeze
      ENTIRE_LAST_NAMES = DATA.fetch("entire_last_names").transform_keys(&:to_sym).freeze

      ISSUES_WITH_PHRASES = (PHRASES_ANYWHERE.keys | PHRASES_STARTING_FIRST_NAMES.keys | ENTIRE_NAMES.keys).freeze

      PUNCTUATION_REMOVED_FOR_LOOKUP_REGEXP = %r{['.]}
      NON_WORD_CHARACTERS_REGEXP = %r{[^\p{L}\p{M}\p{N}]+}

      class << self
        def normalize_for_lookup(text)
          text_without_diacritics = TextNormalizer.remove_diacritics(text)
          lowercase_text = text_without_diacritics.downcase
          return lowercase_text.delete("'.").tr("^a-z0-9", " ").squeeze(" ").strip if lowercase_text.ascii_only?

          text_without_punctuation = lowercase_text.gsub(PUNCTUATION_REMOVED_FOR_LOOKUP_REGEXP, "")
          text_without_punctuation.gsub(NON_WORD_CHARACTERS_REGEXP, " ").strip
        end
      end
    end
  end
end
