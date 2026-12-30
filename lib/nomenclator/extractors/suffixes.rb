# frozen_string_literal: true

module Nomenclator
  module Extractors
    class Suffixes < Base
      private

      def find_words_in(segment)
        segment.words.select { |word| word.suffix? && used_as_suffix?(word, segment: segment) }
      end

      def used_as_suffix?(word, segment:)
        if Vocabulary::Suffixes.only_after_last_name?(word.text)
          suffix_after_last_name?(word, segment: segment)
        elsif Vocabulary::Suffixes.also_used_as_name?(word.text)
          name_like_suffix?(word, segment: segment)
        else
          !first_segment?(segment) || !segment.first?(word)
        end
      end

      def suffix_after_last_name?(word, segment:)
        return false unless segment.last?(word) && word.single_cased?

        if first_segment?(segment)
          enough_words_before?(word, segment: segment) && !segment.word_before(word).single_initial?
        else
          standalone_suffix?(segment)
        end
      end

      def name_like_suffix?(word, segment:)
        if first_segment?(segment)
          enough_words_before?(word, segment: segment)
        else
          !segment.first?(word) || standalone_suffix?(segment)
        end
      end

      def standalone_suffix?(segment)
        segment.one? && (@segments.size > 2 || !last_name_first?)
      end
    end
  end
end
