# frozen_string_literal: true

module Nomenclator
  module LetterCase
    LETTER_OR_DIGIT_REGEXP = %r{[\p{L}\p{N}]}
    LETTER_OR_DIGIT_WITH_MARKS_REGEXP = %r{(?=#{LETTER_OR_DIGIT_REGEXP})\X}
    SENTENCE_CASED_TEXT_REGEXP = %r{\A\P{L}*\p{Lu}[^ \p{Lu}]* [^\p{Lu}]*\z}
    LOWERCASE_PIECE_AFTER_HYPHEN_REGEXP = %r{(?<=[#{TextNormalizer::HYPHEN_CHARACTERS}])\p{Ll}[^#{TextNormalizer::HYPHEN_CHARACTERS}]*}
    FINAL_SIGMA_REGEXP = %r{(?<=\p{L})σ(?!\p{L})}

    class << self
      def single_cased?(text)
        return true if text == text.upcase || text == text.downcase
        return false unless text.include?("ß")

        text_without_sharp_s = text.delete("ß")
        text_without_sharp_s == text_without_sharp_s.upcase
      end

      def capitalize_word(text)
        "#{capitalize_letter(text[0])}#{lowercase_word(text)[1..]}"
      end

      def lowercase_word(text)
        text.tr("İ", "i").downcase.gsub(FINAL_SIGMA_REGEXP, "ς")
      end

      def sentence_cased?(text)
        text.match?(SENTENCE_CASED_TEXT_REGEXP)
      end

      def capitalize_after_hyphens(text)
        text.gsub(LOWERCASE_PIECE_AFTER_HYPHEN_REGEXP) do |piece|
          Vocabulary::NameWords.conjunction?(piece) ? piece : "#{capitalize_letter(piece[0])}#{piece[1..]}"
        end
      end

      def capitalize_every_letter(text)
        text.gsub(LETTER_OR_DIGIT_REGEXP) { |letter| capitalize_letter(letter) }
      end

      def capitalize_letter(letter)
        capital_letter = letter.capitalize

        capital_letter.length == 1 ? capital_letter : letter
      end

      def copy(from:, to:)
        example_letters = from.scan(LETTER_OR_DIGIT_WITH_MARKS_REGEXP)

        to.gsub(LETTER_OR_DIGIT_WITH_MARKS_REGEXP) do |letter|
          example_letter = example_letters.shift
          example_letter == example_letter.upcase ? letter.upcase : letter.downcase
        end
      end
    end
  end

  private_constant :LetterCase
end
