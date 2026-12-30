# frozen_string_literal: true

module Nomenclator
  module Vocabulary
    module Credentials
      DATA = DataFile.load("credentials")

      STANDARD_FORMS = DATA.fetch("standard_forms")
      CREDENTIALS_ALSO_USED_AS_NAMES = Set.new(DATA.fetch("also_used_as_names")).freeze
      UNMISTAKABLE_TWO_LETTER_CREDENTIALS = Set.new(DATA.fetch("unmistakable_two_letter_credentials")).freeze

      class << self
        def recognized?(word)
          !find_standard_form(word).nil?
        end

        def also_used_as_name?(word)
          CREDENTIALS_ALSO_USED_AS_NAMES.include?(normalize_for_lookup(word))
        end

        def resembles_initials?(word)
          key = normalize_for_lookup(word)
          key.length == 2 && !UNMISTAKABLE_TWO_LETTER_CREDENTIALS.include?(key)
        end

        def standardize(word)
          find_standard_form(word) || word
        end

        def normalize_for_lookup(word)
          word.downcase.delete(".")
        end

        private

        def find_standard_form(word)
          key = normalize_for_lookup(word)
          added_form = Settings.current.credentials[key]
          return added_form if added_form

          STANDARD_FORMS[key] unless Settings.current.removed_credentials.include?(key)
        end
      end
    end
  end
end
