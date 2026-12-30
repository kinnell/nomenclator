# frozen_string_literal: true

module Nomenclator
  module Parts
    class Name < Base
      extend Capitalizable
      extend Normalizable

      def value
        @words.map { |word| capitalize_name(word) }.join(" ")
      end

      def separate_initials
        @words.flat_map do |word|
          if connects_names?(word) && !last?(word)
            [write_conjunction_or_initial(word)]
          else
            separate_word(word)
          end
        end
      end

      private

      def write_conjunction_or_initial(word)
        next_word = word_after(word)
        initial_expected = next_word.single_initial? || next_word.korean_name_syllable?
        text = initial_expected ? "#{word.text.capitalize}." : word.text.downcase

        Word.new(text)
      end

      def separate_word(word)
        two_letter_name?(word) ? [word] : word.separate_initials
      end

      ##########################################################################
      ## Capitalization
      ##########################################################################

      def capitalize_word(word)
        uppercase_expected?(word) ? word.uppercased : capitalize_name(word)
      end

      def capitalize_name(word)
        connecting = !last?(word) && !word.quoted? && (word.particle? || connects_names?(word))
        connecting ? capitalize_connecting_word(word) : capitalize_plain_word(word)
      end

      def capitalize_connecting_word(word)
        return word.written_text if written_deliberately?(word)

        capitalization_expected = opening?(word) || word.capitalized_particle?
        capitalization_expected ? capitalize_plain_word(word) : word.lowercased
      end

      def capitalize_plain_word(word)
        word.capitalized(with: organization_name_included? ? WordCapitalizers::OrganizationName : word_capitalizer)
      end

      def word_capitalizer
        WordCapitalizers::Name
      end

      ##########################################################################
      ## Conditions
      ##########################################################################

      def uppercase_expected?(word)
        return true if word.unmistakable_numeral?
        return false if word.unmistakable_suffix? || word.title?

        word.initials? && !two_letter_name?(word)
      end

      def two_letter_name?(word)
        word.vowel_then_consonant?
      end

      def organization_name_included?
        return false if @name_text.nil?

        @name_text.organization_name_included?
      end

      def written_deliberately?(word)
        !word.single_cased? || (word.lowercase? && !single_cased?)
      end

      def opening?(word)
        leading?(word)
      end

      def connects_names?(word)
        !leading?(word) && word.conjunction?(name_single_cased: single_cased?)
      end

      def leading?(word)
        first?(word)
      end
    end
  end
end
