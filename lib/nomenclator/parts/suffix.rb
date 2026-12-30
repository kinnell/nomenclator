# frozen_string_literal: true

module Nomenclator
  module Parts
    class Suffix < Base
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
