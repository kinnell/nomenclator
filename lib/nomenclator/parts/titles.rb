# frozen_string_literal: true

module Nomenclator
  module Parts
    class Titles < Base
      def value
        @words.each_with_object([]) do |word, titles|
          if word.connects_titles?
            titles[-1] = "#{titles.last} #{word.text.downcase}" unless last?(word)
          elsif word_before(word)&.connects_titles?
            titles[-1] = "#{titles.last} #{Vocabulary::Titles.standardize(word.text)}"
          elsif word.title?
            titles << Vocabulary::Titles.standardize(word.text)
          end
        end
      end

      private

      def capitalize_word(word)
        word.connects_titles? ? word.lowercased : word.capitalized
      end
    end
  end
end
