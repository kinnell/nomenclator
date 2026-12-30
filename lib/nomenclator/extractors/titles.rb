# frozen_string_literal: true

module Nomenclator
  module Extractors
    class Titles < Base
      private

      def find_words_in(segment)
        return [] unless segment.words.any?(&:title?)

        segment.words.take_while do |word|
          if word.title?
            title_before_name?(word, segment: segment)
          else
            connected_to_title?(word, segment: segment)
          end
        end
      end

      def title_before_name?(word, segment:)
        return false if Vocabulary::Titles.only_with_a_period?(word.text)

        following_words = segment.words_after(word)

        if Vocabulary::Titles.also_used_as_name?(word.text)
          following_words.size >= minimum_words_after_name_like_title && !following_words.all?(&:initials?)
        elsif following_words.empty?
          !first_segment?(segment) && !Vocabulary::Titles.resembles_initials?(word.text)
        else
          true
        end
      end

      def connected_to_title?(word, segment:)
        return false unless segment.word_after(word)&.title?

        segment.first?(word) ? word.text.casecmp?("the") : word.connects_titles?
      end

      def minimum_words_after_name_like_title
        @segments.one? ? 2 : 1
      end
    end
  end
end
