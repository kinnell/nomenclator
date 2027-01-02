# frozen_string_literal: true

module Nomenclator
  module Parts
    class FirstName < Name
      def value
        capitalized_words = @words.map do |word|
          leading?(word) && word.initials_used_as_first_name? ? word.uppercased : capitalize_name(word)
        end

        capitalized_words.join(" ")
      end

      def without_missing_middle_name_codes
        remaining_words = @words.select { |word| leading?(word) || !word.missing_middle_name_code? }

        FirstName.new(remaining_words, name_text: @name_text)
      end

      def separate_middle_initials
        return [@words, []] if @words.all?(&:single_initial?)

        first_name_size = @words.index { |word| middle_initial?(word) } || size

        [@words.take(first_name_size), @words.drop(first_name_size)]
      end

      private

      def separate_word(word)
        leading?(word) && word.unpunctuated_initials? ? [word] : super
      end

      def middle_initial?(word)
        !leading?(word) && !connects_names?(word) && word.single_initial?
      end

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
