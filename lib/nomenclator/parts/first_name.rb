# frozen_string_literal: true

module Nomenclator
  module Parts
    class FirstName < Name
      def value
        @words.map { |word| capitalize_plain_word(word) }.join(" ")
      end

      def without_missing_middle_name_codes
        remaining_words = @words.select { |word| leading?(word) || !word.missing_middle_name_code? }

        FirstName.new(remaining_words, name_text: @name_text)
      end

      private

      def uppercase_expected?(word)
        return super unless leading?(word)
        return true if word.unmistakable_numeral?

        word.initials? && !word.title? && !two_letter_name?(word)
      end

      def two_letter_name?(word)
        leading?(word) ? word.first_name_resembling_initials? : super
      end
    end
  end
end
