# frozen_string_literal: true

module Nomenclator
  module Vocabulary
    module Titles
      DATA = DataFile.load("titles")

      STANDARD_FORMS = DATA.fetch("standard_forms")
      TITLES_ALSO_USED_AS_NAMES = Set.new(DATA.fetch("also_used_as_names")).freeze
      TITLES_ONLY_WITH_A_PERIOD = Set.new(DATA.fetch("only_with_a_period")).freeze
      UNMISTAKABLE_TWO_LETTER_TITLES = Set.new(DATA.fetch("unmistakable_two_letter_titles")).freeze
      TITLES_FOR_MEN = Set.new(DATA.fetch("for_men")).freeze
      TITLES_FOR_WOMEN = Set.new(DATA.fetch("for_women")).freeze
      CONNECTING_WORDS = Set.new(DATA.fetch("connecting_words")).freeze

      class << self
        def recognized?(word)
          !find_standard_form(word).nil?
        end

        def unmistakable?(word)
          recognized?(word) && !also_used_as_name?(word) && !resembles_initials?(word)
        end

        def also_used_as_name?(word)
          !word.end_with?(".") && TITLES_ALSO_USED_AS_NAMES.include?(normalize_for_lookup(word))
        end

        def only_with_a_period?(word)
          key = normalize_for_lookup(word)
          return false if word.end_with?(".") || Settings.current.titles.key?(key)

          TITLES_ONLY_WITH_A_PERIOD.include?(key)
        end

        def resembles_initials?(word)
          return false if UNMISTAKABLE_TWO_LETTER_TITLES.include?(normalize_for_lookup(word))

          word.length == 2 && word == word.upcase
        end

        def connecting_word?(word)
          CONNECTING_WORDS.include?(word.downcase)
        end

        def conflicting?(titles1, titles2)
          genders = [find_gender(titles1), find_gender(titles2)]
          genders.none?(&:nil?) && genders.uniq.size > 1
        end

        def standardize(word)
          find_standard_form(word) || word
        end

        def normalize_for_lookup(word)
          word.downcase.delete_suffix(".")
        end

        private

        def find_gender(titles)
          keys = titles.map { |title| normalize_for_lookup(title) }
          title_for_men_included = keys.any? { |key| TITLES_FOR_MEN.include?(key) }
          title_for_women_included = keys.any? { |key| TITLES_FOR_WOMEN.include?(key) }
          return nil if title_for_men_included == title_for_women_included

          title_for_men_included ? :men : :women
        end

        def find_standard_form(word)
          key = normalize_for_lookup(word)
          added_form = Settings.current.titles[key]
          return added_form if added_form

          STANDARD_FORMS[key] unless Settings.current.removed_titles.include?(key)
        end
      end
    end
  end
end
