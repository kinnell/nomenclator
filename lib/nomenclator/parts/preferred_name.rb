# frozen_string_literal: true

module Nomenclator
  module Parts
    class PreferredName < Name
      class << self
        def from_text(text, in_single_case: nil)
          normalized_text = TextNormalizer.call(text)
          words = normalized_text.split.map { |word_text| Word.new(word_text) }

          new(words, in_single_case: in_single_case)
        end
      end

      def value
        capitalized_words = words.map do |word|
          word.initials? ? word.text.upcase : capitalize_name(word)
        end

        capitalized_words.join(" ")
      end

      private

      def two_letter_name?(_word)
        false
      end
    end
  end
end
