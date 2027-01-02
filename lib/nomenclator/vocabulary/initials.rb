# frozen_string_literal: true

module Nomenclator
  module Vocabulary
    module Initials
      SINGLE_INITIAL_REGEXP = %r{\A[\p{Lu}\p{Ll}]\.?\z}
      PUNCTUATED_INITIALS_REGEXP = %r{\A[\p{Lu}\p{Ll}](?:(?:\.-?|-)[\p{Lu}\p{Ll}])+\.?\z}
      CONSONANTS_ONLY_REGEXP = %r{\A[a-z&&[^aeiouy]]{2,5}\z}
      VOWEL_THEN_CONSONANT_REGEXP = %r{\A[aeiou][a-z&&[^aeiouy]]\z}

      class << self
        def recognized?(word)
          single?(word) || punctuated?(word) || unpunctuated?(word)
        end

        def single?(word)
          word.match?(SINGLE_INITIAL_REGEXP)
        end

        def vowel_then_consonant?(word)
          word == word.upcase && word.downcase.match?(VOWEL_THEN_CONSONANT_REGEXP)
        end

        def punctuated?(word)
          word.match?(PUNCTUATED_INITIALS_REGEXP)
        end

        def unpunctuated?(word)
          return false unless LetterCase.single_cased?(word)
          return false if NameWords.resembles_initials?(word)

          lowercase_word = word.downcase
          return true if lowercase_word.match?(CONSONANTS_ONLY_REGEXP)

          vowel_then_consonant?(word)
        end

        def used_as_first_name?(word)
          return false if NameWords.first_name_resembling_initials?(word) || Titles.unmistakable?(word)

          unpunctuated?(word)
        end

        def separate_first_word(name)
          first_word, *other_words = name.to_s.split
          return name unless first_word && used_as_first_name?(first_word)

          [*first_word.chars, *other_words].join(" ")
        end
      end
    end
  end
end
