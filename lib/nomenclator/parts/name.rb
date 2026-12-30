# frozen_string_literal: true

module Nomenclator
  module Parts
    class Name < Base
      def value
        words.map { |word| capitalize_name(word) }.join(" ")
      end

      def separate_initials
        words.flat_map do |word|
          if connects_names?(word) && !last?(word)
            [write_conjunction_or_initial(word)]
          else
            separate_word(word)
          end
        end
      end

      private

      def leading?(word)
        first?(word)
      end

      def uppercase?(word)
        return true if word.unmistakable_numeral?
        return false if word.unmistakable_suffix? || word.title?

        word.initials? && !two_letter_name?(word)
      end

      def two_letter_name?(word)
        word.vowel_then_consonant?
      end

      def separate_word(word)
        two_letter_name?(word) ? [word] : word.separate_initials
      end

      def write_conjunction_or_initial(word)
        next_word = word_after(word)
        initial_expected = next_word.single_initial? || next_word.korean_name_syllable?
        text = initial_expected ? "#{word.text.capitalize}." : word.text.downcase

        Word.new(text)
      end

      ##########################################################################
      ## Capitalization
      ##########################################################################

      def capitalize_word(word)
        uppercase?(word) ? word.uppercased : capitalize_name(word)
      end

      def capitalize_name(word)
        connecting_word = !last?(word) && !word.quoted? && (word.particle? || connects_names?(word))
        connecting_word ? capitalize_connecting_word(word) : word.capitalized
      end

      def capitalize_connecting_word(word)
        return word.written_text unless word.single_case?
        return word.written_text if word.lowercase? && !single_case?

        capitalization_expected = leading?(word) || word.capitalized_particle?
        capitalization_expected ? word.capitalized : word.lowercased
      end

      def connects_names?(word)
        !leading?(word) && word.conjunction?(in_single_case: single_case?)
      end
    end
  end
end
