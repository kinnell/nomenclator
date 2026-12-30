# frozen_string_literal: true

module Nomenclator
  module Parts
    class LastName < Name
      def sentence_cased?
        return @sentence_cased if defined?(@sentence_cased)

        @sentence_cased = !organization_name_included? && (@name_text&.sentence_cased? || super)
      end

      private

      ##########################################################################
      ## Capitalization
      ##########################################################################

      def capitalize_plain_word(word)
        capitalized_word = super
        return capitalized_word if last?(word) || !sentence_cased?

        LetterCase.capitalize_after_hyphens(capitalized_word)
      end

      def word_capitalizer
        WordCapitalizers::LastName
      end

      ##########################################################################
      ## Conditions
      ##########################################################################

      def uppercase_expected?(word)
        return true if word.unmistakable_numeral?

        word.numeral? && word.single_cased? && !leading?(word)
      end

      def written_deliberately?(word)
        super && !sentence_cased?
      end

      def opening?(word)
        organization_name_included? ? super : opening_words.include?(word)
      end

      def opening_words
        @opening_words ||= begin
          half_starting = true

          words_starting_each_half = @words.select do |word|
            opening = half_starting
            half_starting = word.ends_with_particle? && (opening || word.hyphenated?)
            opening
          end

          Set.new(words_starting_each_half)
        end
      end
    end
  end
end
