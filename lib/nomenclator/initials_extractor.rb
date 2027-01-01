# frozen_string_literal: true

module Nomenclator
  module InitialsExtractor
    ACCENTED_LETTER_REGEXP = %r{\p{L}\p{In_Combining_Diacritical_Marks}*}
    LETTER_WITH_MARKS_REGEXP = %r{\p{L}\p{M}*}
    SPACE_OR_HYPHEN_REGEXP = %r{[ -]}

    class << self
      def call(name)
        words = name.to_s.split(SPACE_OR_HYPHEN_REGEXP)
        letters = words.filter_map { |word| word[ACCENTED_LETTER_REGEXP] }
        return nil if letters.empty?

        letters.map { |letter| capitalize_letter(letter) }.join
      end

      def extract_first(name)
        call(name)&.slice(LETTER_WITH_MARKS_REGEXP)
      end

      def split(initials)
        initials.scan(LETTER_WITH_MARKS_REGEXP)
      end

      private

      def capitalize_letter(letter)
        TextNormalizer.remove_diacritics(letter).upcase[LETTER_WITH_MARKS_REGEXP]
      end
    end
  end

  private_constant :InitialsExtractor
end
