# frozen_string_literal: true

module Nomenclator
  module PartComparer
    MINIMUM_SIMILARITY = 0.88
    MINIMUM_SIMILAR_WORD_LENGTH = 4
    SIMILARITY_PRECISION = 4

    AGREEMENT = PartComparison.new(score: 1.0)

    SPELLING_VARIANT = PartComparison.new(score: 0.9, reason: :spelling_variant)
    PREFERRED_NAME = PartComparison.new(score: 0.9, reason: :preferred_name)
    AMBIGUOUS_PREFERRED_NAME = PartComparison.new(score: 0.7, reason: :ambiguous_preferred_name, highest_level: :possible)
    SAME_FIRST_INITIAL = PartComparison.new(score: 1.0, highest_level: :possible)
    FIRST_INITIAL = PartComparison.new(score: 0.6, reason: :first_initial, highest_level: :possible)
    FIRST_NAME_CONFLICT = PartComparison.new(score: 0.0, reason: :first_name_conflict, highest_level: :none)

    MIDDLE_INITIAL = PartComparison.new(score: 0.8, reason: :middle_initial)
    MIDDLE_NAME_PARTLY_MISSING = PartComparison.new(score: 0.7, reason: :middle_name_missing)
    MIDDLE_NAME_MISSING = PartComparison.new(score: 0.5, reason: :middle_name_missing)
    MIDDLE_NAME_CONFLICT = PartComparison.new(score: 0.0, reason: :middle_name_conflict, highest_level: :possible)
    TRUNCATED_MIDDLE_NAME = PartComparison.new(score: 0.0, reason: :truncated_middle_name, highest_level: :possible)

    PARTIAL_LAST_NAME = PartComparison.new(score: 0.6, reason: :partial_last_name, highest_level: :possible)
    LAST_NAME_CONFLICT = PartComparison.new(score: 0.0, reason: :last_name_conflict, highest_level: :none)

    NAME_SUFFIX_MISSING = PartComparison.new(score: 0.5, reason: :name_suffix_missing, highest_level: :possible)
    NAME_SUFFIX_CONFLICT = PartComparison.new(score: 0.0, reason: :name_suffix_conflict, highest_level: :none)

    TITLE_CONFLICT = PartComparison.new(score: 0.0, reason: :title_conflict, highest_level: :possible)

    class << self
      def compare_first_names(name1, name2)
        first_name1 = name1.first_name
        first_name2 = name2.first_name

        return compare_equal_first_names(first_name1) if first_name1 == first_name2
        return compare_first_initials(first_name1, first_name2) if initial?(first_name1) || initial?(first_name2)
        return SPELLING_VARIANT if Vocabulary::SpellingVariants.same_name?(first_name1, first_name2)
        return compare_preferred_name_used_as_first_name(name1, name2) if preferred_name_used_as_first_name?(name1, name2)
        return PREFERRED_NAME if Vocabulary::PreferredNames.added_pair?(first_name1, first_name2)

        compare_first_and_preferred_names(name1, name2)
      end

      def compare_middle_names(name1, name2)
        middle_names = [name1.middle_name_words, name2.middle_name_words]
        shorter_words, longer_words = middle_names.sort_by(&:size)

        return nil if longer_words.empty?
        return AGREEMENT if shorter_words == longer_words
        return MIDDLE_NAME_MISSING if shorter_words.empty?
        return compare_unmatched_middle_names(shorter_words, longer_words) unless ordered_words_included?(shorter_words, longer_words)

        shorter_words.size == longer_words.size ? MIDDLE_INITIAL : MIDDLE_NAME_PARTLY_MISSING
      end

      def compare_last_names(name1, name2)
        return AGREEMENT if name1.last_name == name2.last_name

        last_names = select_last_name_words(name1, name2)
        fewer_words, more_words = last_names.sort_by(&:size)
        unmatched_words = fewer_words - more_words
        return PARTIAL_LAST_NAME if unmatched_words.empty?

        if Truncation.truncated_last_name?(fewer_words, more_words)
          build_truncated_comparison(fewer_words.last, more_words.last, reason: :truncated_last_name)
        else
          compare_last_name_spellings(fewer_words, more_words)
        end
      end

      def compare_suffixes(name1, name2)
        return nil unless name1.name_suffix || name2.name_suffix
        return AGREEMENT if name1.name_suffix == name2.name_suffix

        name1.name_suffix && name2.name_suffix ? NAME_SUFFIX_CONFLICT : NAME_SUFFIX_MISSING
      end

      def compare_titles(name1, name2)
        return nil if name1.titles.empty? || name2.titles.empty?

        TITLE_CONFLICT if Vocabulary::Titles.conflicting?(name1.titles, name2.titles)
      end

      private

      def compare_last_name_spellings(words1, words2)
        return LAST_NAME_CONFLICT unless words1.size == words2.size

        different_words = words1.zip(words2).reject { |word1, word2| word1 == word2 }
        short_word_included = different_words.flatten.any? { |word| word.length < MINIMUM_SIMILAR_WORD_LENGTH }
        return LAST_NAME_CONFLICT if short_word_included

        similarities = different_words.map { |word1, word2| calculate_similarity(word1, word2) }
        lowest_similarity = similarities.min
        return LAST_NAME_CONFLICT if lowest_similarity < MINIMUM_SIMILARITY

        PartComparison.new(score: lowest_similarity.round(SIMILARITY_PRECISION), reason: :similar_last_name, highest_level: :possible)
      end

      def select_last_name_words(name1, name2)
        distinctive_words = [name1.distinctive_last_name_words, name2.distinctive_last_name_words]

        if distinctive_words.any?(&:empty?)
          [name1.last_name_words, name2.last_name_words]
        else
          distinctive_words
        end
      end

      def compare_equal_first_names(first_name)
        initial?(first_name) ? SAME_FIRST_INITIAL : AGREEMENT
      end

      def compare_first_initials(first_name1, first_name2)
        first_name1[0] == first_name2[0] ? FIRST_INITIAL : FIRST_NAME_CONFLICT
      end

      def compare_preferred_name_used_as_first_name(name1, name2)
        formal_name_shared = Vocabulary::PreferredNames.shared_less_common_formal_name?(name1.first_name, name2.first_name)
        formal_name_shared ? PREFERRED_NAME : AMBIGUOUS_PREFERRED_NAME
      end

      def compare_first_and_preferred_names(name1, name2)
        first_names = [name1.first_name, name2.first_name]
        first_names_related = Vocabulary::PreferredNames.shared_less_common_formal_name?(*first_names)
        return compare_unrelated_first_names(*first_names) unless first_names_related || same_preferred_name?(name1, name2)

        same_person_expected = Vocabulary::PreferredNames.unambiguous_pair?(*first_names) || same_related_preferred_name?(name1, name2)
        same_person_expected ? PREFERRED_NAME : AMBIGUOUS_PREFERRED_NAME
      end

      def compare_unrelated_first_names(first_name1, first_name2)
        return FIRST_NAME_CONFLICT unless Truncation.truncated_first_name?([first_name1], [first_name2])

        build_truncated_comparison(first_name1, first_name2, reason: :truncated_first_name)
      end

      def build_truncated_comparison(word1, word2, reason:)
        similarity = calculate_similarity(word1, word2)
        PartComparison.new(score: similarity.round(SIMILARITY_PRECISION), reason: reason, highest_level: :possible)
      end

      def calculate_similarity(word1, word2)
        first_word, second_word = [word1, word2].sort
        JaroWinkler.similarity(first_word, second_word)
      end

      def same_related_preferred_name?(name1, name2)
        return false unless same_preferred_name?(name1, name2)
        return false unless Vocabulary::PreferredNames.shared_formal_name?(name1.first_name, name2.first_name)

        [name1, name2].all? do |name|
          Vocabulary::PreferredNames.shared_less_common_formal_name?(name.first_name, name.preferred_name)
        end
      end

      def same_preferred_name?(name1, name2)
        !name1.preferred_name.nil? && name1.preferred_name == name2.preferred_name
      end

      def preferred_name_used_as_first_name?(name1, name2)
        name1.preferred_name == name2.first_name || name1.first_name == name2.preferred_name
      end

      def compare_unmatched_middle_names(words1, words2)
        Truncation.truncated_first_name?(words1, words2) ? TRUNCATED_MIDDLE_NAME : MIDDLE_NAME_CONFLICT
      end

      def ordered_words_included?(shorter_words, longer_words)
        remaining_words = longer_words

        shorter_words.all? do |word|
          matching_index = remaining_words.index { |remaining_word| compatible_middle_name_words?(word, remaining_word) }
          next false if matching_index.nil?
          next false if full_name_matched_after_skipped_initial?(word, words: remaining_words, matching_index: matching_index)

          remaining_words = remaining_words.drop(matching_index + 1)
          true
        end
      end

      def full_name_matched_after_skipped_initial?(name, words:, matching_index:)
        return false if initial?(name) || !initial?(words[matching_index])

        words.take(matching_index).any? { |word| initial?(word) }
      end

      def compatible_middle_name_words?(word1, word2)
        return word1[0] == word2[0] if initial?(word1) || initial?(word2)

        Vocabulary::SpellingVariants.same_name?(word1, word2)
      end

      def initial?(word)
        Vocabulary::Initials.single?(word)
      end
    end
  end

  private_constant :PartComparer
end
