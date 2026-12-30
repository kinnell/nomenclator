# frozen_string_literal: true

module Nomenclator
  module Extractors
    class LastName < Base
      def initialize(segments, name_text:)
        super(segments)
        @name_text = name_text
      end

      private

      def find_words_in(segment)
        if @segments.size > 1
          first_segment?(segment) ? segment.words : []
        else
          last_name_index = find_start_of_last_name(segment)
          segment.words.drop(last_name_index)
        end
      end

      def find_start_of_last_name(segment)
        return 0 if last_name_only?(segment)

        words = segment.words
        last_index = words.size - 1
        particle_index = (1...last_index).find { |index| words[index].particle? }

        conjunction_index = (2...last_index).find do |index|
          words[index].conjunction?(name_single_cased: @name_text.single_cased?)
        end

        index_before_conjunction = conjunction_index&.pred

        [particle_index, index_before_conjunction, last_index].compact.min
      end

      def last_name_only?(segment)
        first_word, second_word = segment.words
        return false unless first_word.particle?
        return true if segment.size > 2 && second_word.particle?

        @name_text.text.include?(",") && first_word.lowercase? && !@name_text.single_cased?
      end
    end
  end
end
