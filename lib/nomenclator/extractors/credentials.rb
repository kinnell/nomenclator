# frozen_string_literal: true

module Nomenclator
  module Extractors
    class Credentials < Base
      private

      def find_words_in(segment)
        return [] unless segment.words.any?(&:credential?)

        words = words_before_suffixes_in(segment)
        return words if credentials_only?(segment, words)

        followed_by_suffix = words.size < segment.size

        credentials = words.reverse_each.take_while do |word|
          trailing_credential?(word, segment: segment, followed_by_suffix: followed_by_suffix)
        end

        credentials.reverse
      end

      ##########################################################################
      ## Suffixes after credentials
      ##########################################################################

      def words_before_suffixes_in(segment)
        words_before_suffixes = remove_trailing_words(segment.words) { |word| word.suffix? && !word.credential? }
        return words_before_suffixes if credentials_before_suffixes?(segment, words_before_suffixes)

        remove_trailing_words(segment.words, &:unmistakable_suffix?)
      end

      def remove_trailing_words(words, &)
        trailing_words = words.reverse_each.take_while(&)
        words.take(words.size - trailing_words.size)
      end

      def credentials_before_suffixes?(segment, words)
        if first_segment?(segment)
          words.last.credential?
        else
          !after_last_name?(segment) && words.all?(&:credential?)
        end
      end

      ##########################################################################
      ## Segments with only credentials
      ##########################################################################

      def credentials_only?(segment, words)
        return false if first_segment?(segment)
        return false unless words.all? { |word| word.credential? && !written_as_name?(word) }

        !after_last_name?(segment) || !possible_first_name?(words)
      end

      def after_last_name?(segment)
        segment.equal?(@segments[1]) && last_name_first?
      end

      def possible_first_name?(words)
        return true if words.all? { |word| possible_name?(word) }
        return false unless words.one?

        credential = words.first.text
        Vocabulary::Credentials.also_used_as_name?(credential) || Vocabulary::Credentials.resembles_initials?(credential)
      end

      ##########################################################################
      ## Credentials after a name
      ##########################################################################

      def trailing_credential?(word, segment:, followed_by_suffix:)
        return false if segment.first?(word) || !word.credential?
        return false if written_as_name?(word) || possible_name?(word)

        if first_segment?(segment)
          enough_words_before?(word, segment: segment) || credential_after_one_word?(word)
        else
          !possible_initials?(word, followed_by_suffix: followed_by_suffix)
        end
      end

      def written_as_name?(word)
        Vocabulary::Credentials.also_used_as_name?(word.text) && !word.uppercase?
      end

      def possible_name?(word)
        Vocabulary::Credentials.also_used_as_name?(word.text) && single_case? && !word.text.include?(".")
      end

      def possible_initials?(word, followed_by_suffix:)
        return false unless Vocabulary::Credentials.resembles_initials?(word.text)
        return true if followed_by_suffix
        return false unless word.text.include?(".")

        normalized_credential = Vocabulary::Credentials.normalize_for_lookup(word.text)
        normalized_credential != "do"
      end

      def credential_after_one_word?(word)
        return false if single_case? || !word.uppercase?

        !Vocabulary::Credentials.also_used_as_name?(word.text) && !Vocabulary::Credentials.resembles_initials?(word.text)
      end

      def single_case?
        return @single_case if defined?(@single_case)

        words = @segments.flat_map(&:words)
        text = words.map(&:text).join

        @single_case = LetterCase.single?(text)
      end
    end
  end
end
