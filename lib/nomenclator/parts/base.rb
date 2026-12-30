# frozen_string_literal: true

module Nomenclator
  module Parts
    class Base < WordSequence
      def initialize(words, in_single_case: nil)
        super(words)
        @in_single_case = in_single_case
      end

      def capitalize_words
        words.to_h { |word| [word, capitalize_word(word)] }
      end

      def single_case?
        return @in_single_case unless @in_single_case.nil?

        @in_single_case = super
      end
    end
  end
end
