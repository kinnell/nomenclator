# frozen_string_literal: true

module Nomenclator
  module Vocabulary
    module FirstNames
      LISTED_NAMES = [
        DataFile.load("complete_first_names"),
        PreferredNames::PREFERRED_NAMES_BY_FORMAL_NAME.to_a,
        PreferredNames::LESS_COMMON_PREFERRED_NAMES_BY_FORMAL_NAME.to_a,
        SpellingVariants::SPELLING_GROUPS,
      ].freeze

      COMPLETE_FIRST_NAMES = Set.new(LISTED_NAMES.flatten).freeze

      class << self
        def recognized?(first_name)
          COMPLETE_FIRST_NAMES.include?(first_name) || PreferredNames.configured_name?(first_name)
        end
      end
    end
  end
end
