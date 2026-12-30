# frozen_string_literal: true

module Nomenclator
  module Parts
    class Base < WordSequence
      def initialize(words, name_text: nil)
        super(words)
        @name_text = name_text
      end

      def capitalize_words
        @words.to_h { |word| [word, capitalize_word(word)] }
      end

      def single_cased?
        return @single_cased if defined?(@single_cased)

        @single_cased = @name_text ? @name_text.single_cased? : super
      end
    end
  end
end
