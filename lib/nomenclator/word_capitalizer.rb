# frozen_string_literal: true

module Nomenclator
  module WordCapitalizer
    COMPANY_ABBREVIATION_REGEXP = %r{\A(?:llc|llp|pllc)\.?\z}i
    SIMPLE_WORD_REGEXP = %r{\A(?!ma?c)[a-z]+\z}i
    HYPHENS = "\\-#{TextNormalizer::HYPHEN_VARIANTS_REGEXP.source}".freeze
    APOSTROPHES = "'#{TextNormalizer::APOSTROPHE_VARIANTS_REGEXP.source}".freeze
    FIRST_LETTER_OF_SEGMENT_REGEXP = %r{(?<=\A|[#{HYPHENS}#{APOSTROPHES}"(/.*<&])\p{L}}
    FINAL_LETTER_AFTER_APOSTROPHE_REGEXP = %r{(?<=[#{APOSTROPHES}])\p{L}\z}
    FINAL_SIGMA_REGEXP = %r{(?<=\p{L})σ(?!\p{L})}
    MC_PREFIX_REGEXP = %r{(?<=\A|[#{HYPHENS}#{APOSTROPHES}])Mc(\p{L})(?=\p{L})}
    MAC_NAME_REGEXP = %r{(?<=\A|[#{HYPHENS}#{APOSTROPHES}])Mac(?!k)\p{L}{3,}}
    LOWERCASE_LETTER_AFTER_PREFIX_REGEXP = %r{(?<=\A|[#{HYPHENS}])(Mc|[DO][#{APOSTROPHES}])(\p{Ll})(?=\p{L})}
    LOWERCASE_PIECE_AFTER_HYPHEN_REGEXP = %r{(?<=[#{HYPHENS}])\p{Ll}[^#{HYPHENS}]*}

    class << self
      def call(word)
        return word.upcase if Vocabulary::NameWords.newborn_abbreviation?(word)
        return word.upcase if word.match?(COMPANY_ABBREVIATION_REGEXP)
        return correct_title_case(word) unless LetterCase.single?(word)
        return word.capitalize if word.match?(SIMPLE_WORD_REGEXP)

        lowercase_word = word.tr("İ", "i").downcase.gsub(FINAL_SIGMA_REGEXP, "ς")
        capitalized_word = lowercase_word.gsub(FIRST_LETTER_OF_SEGMENT_REGEXP) { |letter| LetterCase.capitalize_letter(letter) }
        capitalized_word = capitalized_word.sub(FINAL_LETTER_AFTER_APOSTROPHE_REGEXP, &:downcase)
        capitalized_word = capitalized_word.gsub(MC_PREFIX_REGEXP) { "Mc#{Regexp.last_match(1).upcase}" }
        capitalized_word = capitalized_word.gsub(MAC_NAME_REGEXP) { |mac_name| capitalize_mac_name(mac_name) }

        restore_dotted_capitals(capitalized_word, from: word)
      end

      private

      def correct_title_case(word)
        corrected_word = word.gsub(LOWERCASE_PIECE_AFTER_HYPHEN_REGEXP) do |piece|
          next piece if Vocabulary::NameWords.particle?(piece) || Vocabulary::NameWords.conjunction?(piece)

          call(piece)
        end

        corrected_word.gsub(LOWERCASE_LETTER_AFTER_PREFIX_REGEXP) do
          prefix, letter = Regexp.last_match.captures
          "#{prefix}#{letter.upcase}"
        end
      end

      def restore_dotted_capitals(capitalized_word, from:)
        original_word = from
        return capitalized_word unless original_word.include?("İ")

        letters = capitalized_word.each_char.zip(original_word.each_char)
        letters.map do |letter, original_letter|
          letter == "I" && original_letter == "İ" ? "İ" : letter
        end.join
      end

      def capitalize_mac_name(mac_name)
        return mac_name if Vocabulary::NameWords.name_without_mac_prefix?(mac_name)

        name_without_prefix = mac_name.delete_prefix("Mac")
        "Mac#{name_without_prefix.capitalize}"
      end
    end
  end

  private_constant :WordCapitalizer
end
