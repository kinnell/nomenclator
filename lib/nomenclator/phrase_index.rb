# frozen_string_literal: true

module Nomenclator
  class PhraseIndex
    FIRST_WORD_REGEXP = %r{\A[^ ]+}

    def initialize(added_phrases:, removed_phrases:)
      @removed_phrases = removed_phrases

      phrases_anywhere = list_active_phrases(Vocabulary::Issues::PHRASES_ANYWHERE) + list_phrases(added_phrases)
      phrases_starting_first_names = list_active_phrases(Vocabulary::Issues::PHRASES_STARTING_FIRST_NAMES)
      phrases_in_middle_names = list_active_phrases(Vocabulary::Issues::PHRASES_IN_MIDDLE_NAMES)
      entire_names = list_active_phrases(Vocabulary::Issues::ENTIRE_NAMES)
      repeated_names = list_active_phrases(Vocabulary::Issues::REPEATED_NAMES)
      entire_first_names_with_slash = list_active_phrases(Vocabulary::Issues::ENTIRE_FIRST_NAMES_WITH_SLASH)
      entire_last_names = list_active_phrases(Vocabulary::Issues::ENTIRE_LAST_NAMES)

      @phrases_anywhere = index_by_first_word(phrases_anywhere)
      @phrases_starting_first_names = index_by_first_word(phrases_starting_first_names)
      @phrases_in_middle_names = index_by_first_word(phrases_in_middle_names)
      @entire_names = index_by_phrase(entire_names)
      @repeated_names = index_by_phrase(repeated_names)
      @entire_first_names_with_slash = index_by_phrase(entire_first_names_with_slash)
      @entire_last_names = index_by_phrase(entire_last_names)
      @first_words = list_first_words

      freeze
    end

    def organization_name_included?(text)
      normalized_text = Vocabulary::Issues.normalize_for_lookup(text)
      find_issues_included_in(normalized_text, @phrases_anywhere).include?(:organization_name)
    end

    def find_issues(person_name, whole_name_provided: true)
      names = [person_name.first_name, person_name.middle_name, person_name.last_name]
      entire_name = Vocabulary::Issues.normalize_for_lookup(names.compact.join(" "))
      return [] unless first_word_included?(entire_name)

      first_name, middle_name, last_name = names.map { |name| Vocabulary::Issues.normalize_for_lookup(name.to_s) }
      first_and_middle_name = join_names(first_name, middle_name)
      first_and_last_name = join_names(first_name, last_name)

      issues = [
        *find_issues_included_in(entire_name, @phrases_anywhere),
        *find_issues_starting(first_and_middle_name),
        *find_issues_included_in(middle_name, @phrases_in_middle_names),
        *@entire_last_names[last_name],
      ]

      issues.concat(find_issues_for_entire_name(first_and_last_name)) if whole_name_provided
      issues.concat(@repeated_names.fetch(first_name, [])) if first_name == last_name
      issues.concat(@entire_first_names_with_slash.fetch(first_name, [])) if person_name.first_name&.include?("/")

      issues.empty? ? issues : Vocabulary::Issues::ISSUES_WITH_PHRASES & issues
    end

    private

    def first_word_included?(text)
      text.split.any? { |word| @first_words.include?(word) }
    end

    def find_issues_included_in(text, phrases_by_first_word)
      text_with_boundaries = " #{text} "

      text.split.uniq.flat_map do |word|
        phrases = phrases_by_first_word.fetch(word, [])
        phrases.filter_map { |issue, phrase| issue if text_with_boundaries.include?(" #{phrase} ") }
      end
    end

    def find_issues_starting(text)
      first_word = text[FIRST_WORD_REGEXP]
      phrases = @phrases_starting_first_names.fetch(first_word, [])
      phrases.filter_map { |issue, phrase| issue if "#{text} ".start_with?("#{phrase} ") }
    end

    def find_issues_for_entire_name(text)
      text_without_repeated_words = text.split.uniq.join(" ")
      @entire_names.fetch(text_without_repeated_words, [])
    end

    def join_names(*names)
      names.reject(&:empty?).join(" ")
    end

    ############################################################################
    ## Index
    ############################################################################

    def list_active_phrases(phrases_by_issue)
      list_phrases(phrases_by_issue).reject do |issue, phrase|
        removed_phrases = @removed_phrases.fetch(issue, [])
        removed_phrases.include?(phrase)
      end
    end

    def list_phrases(phrases_by_issue)
      phrases_by_issue.flat_map do |issue, phrases|
        phrases.map { |phrase| [issue, phrase] }
      end
    end

    def list_first_words
      phrases_by_first_word = [@phrases_anywhere, @phrases_starting_first_names, @phrases_in_middle_names]
      issues_by_phrase = [@entire_names, @repeated_names, @entire_first_names_with_slash, @entire_last_names]

      phrases = issues_by_phrase.flat_map(&:keys)
      first_words_of_phrases = phrases.map { |phrase| phrase.split.first }
      indexed_first_words = phrases_by_first_word.flat_map(&:keys)

      Set.new(indexed_first_words + first_words_of_phrases).freeze
    end

    def index_by_first_word(issues_and_phrases)
      issues_and_phrases.group_by { |_issue, phrase| phrase.split.first }.freeze
    end

    def index_by_phrase(issues_and_phrases)
      issues_by_phrase = issues_and_phrases.group_by { |_issue, phrase| phrase }
      issues_by_phrase.transform_values { |entries| entries.map(&:first) }.freeze
    end
  end

  private_constant :PhraseIndex
end
