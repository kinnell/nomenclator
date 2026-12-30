# frozen_string_literal: true

module Nomenclator
  module Truncation
    MINIMUM_REMAINING_LETTERS_BY_MISSING_LETTERS = {
      1 => 6,
      2 => 8,
      3 => 10,
    }.freeze

    MINIMUM_REMAINING_LETTERS_AFTER_ANOTHER_LAST_NAME = 2

    LISTED_NAMES = [
      DataFile.load("complete_first_names"),
      Vocabulary::PreferredNames::PREFERRED_NAMES_BY_FORMAL_NAME.to_a,
      Vocabulary::PreferredNames::LESS_COMMON_PREFERRED_NAMES_BY_FORMAL_NAME.to_a,
      Vocabulary::SpellingVariants::GROUPS,
    ].freeze

    COMPLETE_FIRST_NAMES = Set.new(LISTED_NAMES.flatten).freeze

    class << self
      def truncated_last_name?(words1, words2)
        return false unless same_words_before_final_word?(words1, words2)

        shorter_word, longer_word = sort_final_words(words1, words2)

        if words1.size > 1
          truncated_after_another_last_name?(shorter_word, longer_word)
        else
          truncated_word?(shorter_word, longer_word)
        end
      end

      def truncated_first_name?(words1, words2)
        return false unless same_words_before_final_word?(words1, words2)

        shorter_word, longer_word = sort_final_words(words1, words2)
        truncated_word?(shorter_word, longer_word) && !complete_first_name?(shorter_word)
      end

      private

      def complete_first_name?(first_name)
        COMPLETE_FIRST_NAMES.include?(first_name) || Vocabulary::PreferredNames.configured_name?(first_name)
      end

      def same_words_before_final_word?(words1, words2)
        words1.size == words2.size && words1[...-1] == words2[...-1]
      end

      def sort_final_words(words1, words2)
        [words1.last, words2.last].sort_by(&:length)
      end

      def truncated_after_another_last_name?(shorter_word, longer_word)
        missing_letters = longer_word.length - shorter_word.length
        return false unless MINIMUM_REMAINING_LETTERS_BY_MISSING_LETTERS.key?(missing_letters)

        shorter_word.length >= MINIMUM_REMAINING_LETTERS_AFTER_ANOTHER_LAST_NAME && longer_word.start_with?(shorter_word)
      end

      def truncated_word?(shorter_word, longer_word)
        missing_letters = longer_word.length - shorter_word.length
        minimum_remaining_letters = MINIMUM_REMAINING_LETTERS_BY_MISSING_LETTERS[missing_letters]
        return false if minimum_remaining_letters.nil?

        shorter_word.length >= minimum_remaining_letters && longer_word.start_with?(shorter_word)
      end
    end
  end

  private_constant :Truncation
end
