# frozen_string_literal: true

module Nomenclator
  module Parts
    class NameSuffix < Base
      extend Capitalizable
      extend Normalizable

      class << self
        private

        def standardize(name_text)
          Vocabulary::Suffixes.standardize(name_text.text)
        end
      end

      def value
        first&.text
      end

      private

      def capitalize_word(word)
        standard_suffix = Vocabulary::Suffixes.standardize(word.text)
        word.capitalized_like(standard_suffix)
      end
    end
  end
end
