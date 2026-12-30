# frozen_string_literal: true

module Nomenclator
  module Vocabulary
    module NameWords
      DATA = DataFile.load("name_words")

      LAST_NAME_PARTICLES = Set.new(DATA.fetch("last_name_particles")).freeze
      PARTICLES_ALSO_USED_AS_NAMES = Set.new(DATA.fetch("particles_also_used_as_names")).freeze
      CAPITALIZED_PARTICLES = Set.new(DATA.fetch("capitalized_particles")).freeze
      LAST_NAME_CONJUNCTIONS = Set.new(DATA.fetch("last_name_conjunctions")).freeze
      NEWBORN_ABBREVIATIONS = Set.new(DATA.fetch("newborn_abbreviations")).freeze
      NAMES_RESEMBLING_INITIALS = Set.new(DATA.fetch("names_resembling_initials")).freeze
      FIRST_NAMES_RESEMBLING_INITIALS = Set.new(DATA.fetch("first_names_resembling_initials")).freeze
      PLACEHOLDERS_RESEMBLING_INITIALS = Set.new(DATA.fetch("placeholders_resembling_initials")).freeze
      KOREAN_NAME_SYLLABLES = Set.new(DATA.fetch("korean_name_syllables")).freeze
      MISSING_MIDDLE_NAME_CODES = Set.new(DATA.fetch("missing_middle_name_codes")).freeze
      NAMES_WITHOUT_MAC_PREFIX = Set.new(DATA.fetch("names_without_mac_prefix")).freeze
      LAST_NAMES_WITH_MAC_PREFIX = Set.new(DATA.fetch("last_names_with_mac_prefix")).freeze

      class << self
        def particle?(word)
          normalized_word = normalize_for_lookup(word)
          return true if Settings.current.particles.include?(normalized_word)
          return false if Settings.current.removed_particles.include?(normalized_word)
          return false unless LAST_NAME_PARTICLES.include?(normalized_word)

          !PARTICLES_ALSO_USED_AS_NAMES.include?(normalized_word) || word == word.downcase
        end

        def capitalized_particle?(word)
          normalized_word = normalize_for_lookup(word)
          CAPITALIZED_PARTICLES.include?(normalized_word)
        end

        def conjunction?(word)
          LAST_NAME_CONJUNCTIONS.include?(word.downcase)
        end

        def resembles_initials?(word)
          return true if newborn_abbreviation?(word)

          lowercase_word = word.downcase
          NAMES_RESEMBLING_INITIALS.include?(lowercase_word) || PLACEHOLDERS_RESEMBLING_INITIALS.include?(lowercase_word)
        end

        def newborn_abbreviation?(word)
          NEWBORN_ABBREVIATIONS.include?(word.downcase)
        end

        def first_name_resembling_initials?(word)
          FIRST_NAMES_RESEMBLING_INITIALS.include?(word.downcase)
        end

        def korean_name_syllable?(word)
          KOREAN_NAME_SYLLABLES.include?(word.downcase)
        end

        def missing_middle_name_code?(word)
          MISSING_MIDDLE_NAME_CODES.include?(word.downcase)
        end

        def name_without_mac_prefix?(word)
          NAMES_WITHOUT_MAC_PREFIX.include?(word.downcase)
        end

        def last_name_with_mac_prefix?(word)
          LAST_NAMES_WITH_MAC_PREFIX.include?(word.downcase)
        end

        def normalize_for_lookup(word)
          word_without_diacritics = TextNormalizer.remove_diacritics(word)
          word_without_diacritics.downcase.delete_suffix(".")
        end
      end
    end
  end
end
