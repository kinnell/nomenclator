# frozen_string_literal: true

module Nomenclator
  module Vocabulary
    module Suffixes
      DATA = DataFile.load("suffixes")

      STANDARD_FORMS = DATA.fetch("standard_forms")
      EQUIVALENT_SUFFIXES = DATA.fetch("equivalent_suffixes")
      SUFFIXES_ONLY_AFTER_LAST_NAMES = DATA.fetch("only_after_last_names")
      SUFFIXES_ALSO_USED_AS_NAMES = DATA.fetch("also_used_as_names")

      class << self
        def recognized?(text)
          !find_standard_form(text).nil?
        end

        def only_after_last_name?(text)
          SUFFIXES_ONLY_AFTER_LAST_NAMES.include?(normalize_for_lookup(text))
        end

        def also_used_as_name?(text)
          key = normalize_for_lookup(text)
          custom_suffix = Settings.current.suffixes.key?(key) && !STANDARD_FORMS.key?(key)

          SUFFIXES_ALSO_USED_AS_NAMES.include?(key) || custom_suffix
        end

        def unmistakable?(text)
          recognized?(text) && !only_after_last_name?(text) && !also_used_as_name?(text)
        end

        def standardize(text)
          find_standard_form(text) || text
        end

        def normalize_for_lookup(text)
          text.downcase.delete_suffix(".")
        end

        def normalize_for_comparison(text)
          normalized_text = TextNormalizer.normalize_for_comparison(text)
          EQUIVALENT_SUFFIXES.fetch(normalized_text, normalized_text)
        end

        private

        def find_standard_form(text)
          key = normalize_for_lookup(text)
          added_form = Settings.current.suffixes[key]
          return added_form if added_form

          STANDARD_FORMS[key] unless Settings.current.removed_suffixes.include?(key)
        end
      end
    end
  end
end
