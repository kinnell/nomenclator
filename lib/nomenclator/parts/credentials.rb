# frozen_string_literal: true

module Nomenclator
  module Parts
    class Credentials < Base
      def value
        @words.map { |word| Vocabulary::Credentials.standardize(word.text) }
      end

      private

      def capitalize_word(word)
        return word.capitalized unless word.credential?

        standard_credential = Vocabulary::Credentials.standardize(word.text)
        word.capitalized_like(standard_credential)
      end
    end
  end
end
