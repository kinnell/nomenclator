# frozen_string_literal: true

module Nomenclator
  module StrayCapitals
    MARKS_REGEXP = %r{\p{M}+}
    MC_IN_CAPITALS_REGEXP = %r{\AMC(?=\p{L}\p{M}*\p{L})}
    CAPITALS_AFTER_PREFIX_REGEXP = %r{\A(Mc|[DO][#{TextNormalizer::APOSTROPHE_CHARACTERS}])(\p{Lu}\p{M}*\p{Lu}[\p{Lu}\p{M}ß]*+(?:\p{Ll}[\p{Ll}\p{M}]*+)?)(?!\p{L})}
    CAPITALS_AT_START_OR_END_REGEXP = %r{\A(?:\p{Lu}{2,}\p{Ll}+\p{Lu}*|\p{Lu}?\p{Ll}+\p{Lu}+)\z}
    TWO_CAPITALS_REGEXP = %r{\A\p{Lu}{2}\p{Ll}+\z}
    REPEATED_CAPITAL_REGEXP = %r{\A(\p{Lu})\1}
    CONSONANT_THEN_VOWEL_REGEXP = %r{\A[A-Z&&[^ADEIOU]][AEIOU]}
    THREE_OR_MORE_CAPITALS_REGEXP = %r{\A(\p{Lu}{3,})(\p{Ll}+)\z}
    CAPITALS_AFTER_FIRST_LETTER_REGEXP = %r{\A\p{Ll}\p{Lu}{2,}\z}
    ROMAN_ORDINAL_REGEXP = %r{\AX{0,3}(?:IX|IV|V?I{0,3})(?:st|nd|rd|th)\z}
    MINIMUM_LETTERS_WITH_TWO_CAPITALS = 4

    class << self
      def repair(word)
        word_with_prefix = word.sub(MC_IN_CAPITALS_REGEXP, "Mc")
        repaired_word = word_with_prefix.sub(CAPITALS_AFTER_PREFIX_REGEXP) do
          prefix, name = Regexp.last_match.captures
          "#{prefix}#{LetterCase.capitalize_word(name)}"
        end

        stray_capitals?(repaired_word) ? LetterCase.capitalize_word(repaired_word) : repaired_word
      end

      private

      def stray_capitals?(word)
        letters = word.gsub(MARKS_REGEXP, "").delete_suffix(".")
        return false if letters.match?(ROMAN_ORDINAL_REGEXP)

        misspelled_first_name?(letters) || two_stray_capitals?(letters) || mostly_capitals?(letters) || letters.match?(CAPITALS_AFTER_FIRST_LETTER_REGEXP)
      end

      def misspelled_first_name?(letters)
        return false unless letters.match?(CAPITALS_AT_START_OR_END_REGEXP)

        Vocabulary::FirstNames.recognized?(TextNormalizer.normalize_for_comparison(letters))
      end

      def two_stray_capitals?(letters)
        return false unless letters.match?(TWO_CAPITALS_REGEXP)

        letters_without_diacritics = TextNormalizer.remove_diacritics(letters)
        return true if letters_without_diacritics.match?(REPEATED_CAPITAL_REGEXP)

        letters.length >= MINIMUM_LETTERS_WITH_TWO_CAPITALS && letters_without_diacritics.match?(CONSONANT_THEN_VOWEL_REGEXP)
      end

      def mostly_capitals?(letters)
        capitals, lowercase_letters = letters.match(THREE_OR_MORE_CAPITALS_REGEXP)&.captures
        return false if capitals.nil?

        capitals.length > lowercase_letters.length
      end
    end
  end

  private_constant :StrayCapitals
end
