# frozen_string_literal: true

module Nomenclator
  module LetterCase
    LETTER_OR_DIGIT_REGEXP = %r{[\p{L}\p{N}]}
    CHARACTER_REGEXP = %r{(?=#{LETTER_OR_DIGIT_REGEXP})\X}

    class << self
      def single?(text)
        return true if text == text.upcase || text == text.downcase
        return false unless text.include?("ß")

        text_without_sharp_s = text.delete("ß")
        text_without_sharp_s == text_without_sharp_s.upcase
      end

      def capitalize_letter(letter)
        capital_letter = letter.capitalize

        capital_letter.length == 1 ? capital_letter : letter
      end

      def capitalize_every_letter(text)
        text.gsub(LETTER_OR_DIGIT_REGEXP) { |letter| capitalize_letter(letter) }
      end

      def copy(from:, to:)
        example_letters = from.scan(CHARACTER_REGEXP)

        to.gsub(CHARACTER_REGEXP) do |letter|
          example_letter = example_letters.shift
          example_letter == example_letter.upcase ? letter.upcase : letter.downcase
        end
      end
    end
  end

  private_constant :LetterCase
end
