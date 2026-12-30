# frozen_string_literal: true

module Nomenclator
  module Vocabulary
    module SpellingVariants
      GROUPS = DataFile.load("spelling_variants")

      STANDARD_SPELLINGS = GROUPS.each_with_object({}) do |spellings, standard_spellings|
        standard_spelling = spellings.first
        spellings.each { |spelling| standard_spellings[spelling] = standard_spelling }
      end.freeze

      class << self
        def standardize(first_name)
          STANDARD_SPELLINGS.fetch(first_name, first_name)
        end

        def same_name?(first_name1, first_name2)
          standardize(first_name1) == standardize(first_name2)
        end
      end
    end
  end
end
