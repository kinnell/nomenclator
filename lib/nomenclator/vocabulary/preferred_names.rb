# frozen_string_literal: true

module Nomenclator
  module Vocabulary
    module PreferredNames
      DATA = DataFile.load("preferred_names")

      PREFERRED_NAMES_BY_FORMAL_NAME = DATA.fetch("common")
      LESS_COMMON_PREFERRED_NAMES_BY_FORMAL_NAME = DATA.fetch("less_common")

      class << self
        def index_by_preferred_name(preferred_names_by_formal_name)
          index = preferred_names_by_formal_name.each_with_object({}) do |(formal_name, preferred_names), formal_names_by_preferred_name|
            standard_formal_name = normalize_name(formal_name).freeze

            Array(preferred_names).each do |preferred_name|
              preferred_name_text = TextNormalizer.call(preferred_name)
              normalized_preferred_name = TextNormalizer.normalize_for_comparison(preferred_name_text)

              formal_names_by_preferred_name[normalized_preferred_name] ||= []
              formal_names_by_preferred_name[normalized_preferred_name] |= [standard_formal_name]
            end
          end

          index.each_value(&:freeze)
        end

        def shared_formal_name?(first_name1, first_name2)
          formal_names1 = possible_formal_names_for(first_name1)
          formal_names2 = possible_formal_names_for(first_name2)

          formal_names1.intersect?(formal_names2)
        end

        def unambiguous_pair?(first_name1, first_name2)
          return false if ambiguous?(first_name1) || ambiguous?(first_name2)

          formal_name_for?(first_name1, first_name2) || formal_name_for?(first_name2, first_name1)
        end

        def shared_less_common_formal_name?(first_name1, first_name2)
          formal_names1, formal_names2 = [first_name1, first_name2].map do |first_name|
            possible_formal_names_for(first_name) + less_common_formal_names_for(first_name)
          end

          formal_names1.intersect?(formal_names2)
        end

        def added_pair?(first_name1, first_name2)
          added_formal_name_for?(first_name1, first_name2) || added_formal_name_for?(first_name2, first_name1)
        end

        def configured_name?(first_name)
          return true if formal_names_for(first_name).any? || added_formal_names_for(first_name).any?

          formal_name_indexes = [Settings.current.formal_names_by_preferred_name, Settings.current.added_formal_names_by_preferred_name]

          formal_name_indexes.any? do |formal_names_by_preferred_name|
            formal_names_by_preferred_name.each_value.any? { |formal_names| formal_names.include?(first_name) }
          end
        end

        private

        def ambiguous?(first_name)
          formal_names_for(first_name).size > 1
        end

        def formal_name_for?(preferred_name, formal_name)
          standard_formal_name = SpellingVariants.standardize(formal_name)
          possible_formal_names_for(preferred_name).include?(standard_formal_name)
        end

        def added_formal_name_for?(preferred_name, formal_name)
          standard_formal_name = SpellingVariants.standardize(formal_name)
          added_formal_names_for(preferred_name).include?(standard_formal_name)
        end

        def possible_formal_names_for(first_name)
          standard_first_name = SpellingVariants.standardize(first_name)
          [standard_first_name, *formal_names_for(first_name), *added_formal_names_for(first_name)]
        end

        def formal_names_for(preferred_name)
          Settings.current.formal_names_by_preferred_name.fetch(preferred_name, [])
        end

        def less_common_formal_names_for(preferred_name)
          Settings.current.less_common_formal_names_by_preferred_name.fetch(preferred_name, [])
        end

        def added_formal_names_for(preferred_name)
          Settings.current.added_formal_names_by_preferred_name.fetch(preferred_name, [])
        end

        def normalize_name(formal_name)
          text = TextNormalizer.call(formal_name)
          normalized_text = TextNormalizer.normalize_for_comparison(text)

          SpellingVariants.standardize(normalized_text)
        end
      end

      DEFAULT_FORMAL_NAMES_BY_PREFERRED_NAME = index_by_preferred_name(PREFERRED_NAMES_BY_FORMAL_NAME).freeze
      DEFAULT_LESS_COMMON_FORMAL_NAMES_BY_PREFERRED_NAME = index_by_preferred_name(LESS_COMMON_PREFERRED_NAMES_BY_FORMAL_NAME).freeze
    end
  end
end
