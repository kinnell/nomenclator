# frozen_string_literal: true

module Nomenclator
  module Extractors
    class Base
      def initialize(segments)
        @segments = segments
      end

      def words
        @words ||= words_by_segment.flat_map { |_segment, words| words }
      end

      def remaining_segments
        @remaining_segments ||= begin
          segments = words_by_segment.map { |segment, words| segment.without(words) }
          segments.reject(&:empty?)
        end
      end

      private

      def words_by_segment
        @words_by_segment ||= @segments.map { |segment| [segment, find_words_in(segment)] }
      end

      def first_segment?(segment)
        segment.equal?(@segments.first)
      end

      def enough_words_before?(word, segment:)
        minimum_words = @segments.one? ? 2 : 1
        segment.position_of(word) >= minimum_words
      end

      def last_name_first?
        first_segment = @segments.first
        first_segment.one? || first_segment.first.particle?
      end
    end
  end
end
