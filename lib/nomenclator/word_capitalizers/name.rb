# frozen_string_literal: true

module Nomenclator
  module WordCapitalizers
    class Name
      COMPANY_ABBREVIATION_REGEXP = %r{\A(?:llc|llp|pllc)\.?\z}i
      ASCII_WORD_WITHOUT_MC_OR_MAC_REGEXP = %r{\A(?!ma?c)[a-z]+\z}i
      CAPITALIZABLE_LETTER_REGEXP = %r{(?<=\A|[#{TextNormalizer::HYPHEN_CHARACTERS}#{TextNormalizer::APOSTROPHE_CHARACTERS}"(/.*<&])\p{L}}
      FINAL_LETTER_AFTER_APOSTROPHE_REGEXP = %r{(?<=[#{TextNormalizer::APOSTROPHE_CHARACTERS}])\p{L}\z}
      MC_PREFIX_REGEXP = %r{(?<=\A|[#{TextNormalizer::HYPHEN_CHARACTERS}#{TextNormalizer::APOSTROPHE_CHARACTERS}])Mc(\p{L})(?=\p{L})}
      MAC_NAME_REGEXP = %r{(?<=\A|[#{TextNormalizer::HYPHEN_CHARACTERS}#{TextNormalizer::APOSTROPHE_CHARACTERS}])Mac(?!k)\p{L}{3,}}
      LOWERCASE_LETTER_AFTER_PREFIX_REGEXP = %r{(?<=\A|[#{TextNormalizer::HYPHEN_CHARACTERS}])(Mc|[DO][#{TextNormalizer::APOSTROPHE_CHARACTERS}])(\p{Ll})(?=\p{L})}
      TITLE_CASED_WORD_REGEXP = %r{\A(?!Mc)[A-Z][a-z]+\z}
      PIECE_BETWEEN_HYPHENS_REGEXP = %r{[^#{TextNormalizer::HYPHEN_CHARACTERS}]+}
      ROMAN_NUMERAL_REGEXP = %r{\AX{0,3}(?:IX|IV|V?I{0,3})\.?\z}
      THREE_OR_MORE_LETTERS_REGEXP = %r{(?:\p{L}[^\p{L}]*){3}}
      MAC_BEFORE_INNER_CAPITAL_REGEXP = %r{\AMac[bdfglmnpqrstvw]}

      class << self
        def call(word)
          return word.upcase if Vocabulary::NameWords.newborn_abbreviation?(word)
          return word.upcase if word.match?(COMPANY_ABBREVIATION_REGEXP)
          return word if word.match?(TITLE_CASED_WORD_REGEXP)
          return correct_mixed_case(word) unless LetterCase.single_cased?(word)
          return word.capitalize if word.match?(ASCII_WORD_WITHOUT_MC_OR_MAC_REGEXP)

          capitalized_word = LetterCase.lowercase_word(word).gsub(CAPITALIZABLE_LETTER_REGEXP) { |letter| LetterCase.capitalize_letter(letter) }
          capitalized_word = capitalized_word.sub(FINAL_LETTER_AFTER_APOSTROPHE_REGEXP, &:downcase)
          capitalized_word = capitalized_word.gsub(MC_PREFIX_REGEXP) { "Mc#{Regexp.last_match(1).upcase}" }

          restore_dotted_capitals(capitalize_mac_names(capitalized_word), from: word)
        end

        private

        def correct_mixed_case(word)
          corrected_word = repair_stray_capitals(word).gsub(LetterCase::LOWERCASE_PIECE_AFTER_HYPHEN_REGEXP) do |piece|
            next piece if Vocabulary::NameWords.particle?(piece) || Vocabulary::NameWords.conjunction?(piece)

            call(piece)
          end

          corrected_word.gsub(LOWERCASE_LETTER_AFTER_PREFIX_REGEXP) do
            prefix, letter = Regexp.last_match.captures
            "#{prefix}#{letter.upcase}"
          end
        end

        def repair_stray_capitals(word)
          word.gsub(PIECE_BETWEEN_HYPHENS_REGEXP) do |piece|
            if !LetterCase.single_cased?(piece)
              repair_mixed_case_piece(piece)
            elsif fully_capitalized_name?(piece) || fully_capitalized_particle?(piece)
              call(piece)
            else
              piece
            end
          end
        end

        def repair_mixed_case_piece(piece)
          repaired_piece = StrayCapitals.repair(piece)

          repaired_piece == piece ? piece : capitalize_mac_names(repaired_piece)
        end

        def fully_capitalized_name?(piece)
          piece != piece.downcase && piece.match?(THREE_OR_MORE_LETTERS_REGEXP) && !piece.match?(ROMAN_NUMERAL_REGEXP)
        end

        def fully_capitalized_particle?(piece)
          piece != piece.downcase && Vocabulary::NameWords.particle?(piece)
        end

        def restore_dotted_capitals(capitalized_word, from:)
          original_word = from
          return capitalized_word unless original_word.include?("İ")

          letters = capitalized_word.each_char.zip(original_word.each_char)
          letters.map do |letter, original_letter|
            letter == "I" && original_letter == "İ" ? "İ" : letter
          end.join
        end

        def capitalize_mac_names(text)
          text.gsub(MAC_NAME_REGEXP) { |mac_name| capitalize_mac_name(mac_name) }
        end

        def capitalize_mac_name(mac_name)
          return mac_name unless inner_capital_expected?(mac_name)

          name_without_prefix = mac_name.delete_prefix("Mac")
          "Mac#{name_without_prefix.capitalize}"
        end

        def inner_capital_expected?(mac_name)
          mac_name.match?(MAC_BEFORE_INNER_CAPITAL_REGEXP) && !Vocabulary::NameWords.name_without_mac_prefix?(mac_name)
        end
      end
    end
  end
end
