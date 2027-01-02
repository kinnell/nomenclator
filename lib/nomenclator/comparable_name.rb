# frozen_string_literal: true

module Nomenclator
  class ComparableName
    SPACE_OR_HYPHEN_REGEXP = %r{[ -]}
    MAXIMUM_JOINED_WORDS = 4

    def initialize(person_name)
      @person_name = person_name
    end

    def preferred_name
      return nil if @person_name.preferred_name.nil?

      @preferred_name ||= TextNormalizer.normalize_for_comparison(@person_name.preferred_name)
      @preferred_name unless @preferred_name.empty?
    end

    def last_name
      @last_name ||= TextNormalizer.normalize_for_comparison(@person_name.last_name)
    end

    def distinctive_last_name_words
      @distinctive_last_name_words ||= last_name_words.reject do |word|
        Vocabulary::NameWords.particle?(word) || Vocabulary::NameWords.conjunction?(word)
      end
    end

    def last_name_words
      @last_name_words ||= split_into_words(@person_name.last_name).uniq
    end

    def name_suffix
      return nil if @person_name.name_suffix.nil?

      @name_suffix ||= Vocabulary::Suffixes.normalize_for_comparison(@person_name.name_suffix)
    end

    def titles
      @person_name.titles
    end

    def join_first_name_words_like(other)
      words = [first_name, *middle_name_words]
      maximum_word_count = [words.size, MAXIMUM_JOINED_WORDS].min

      joined_word_count = (2..maximum_word_count).find do |word_count|
        first_words = words.first(word_count)
        joinable_words?(first_words) && first_words.join == other.first_name
      end

      return self unless joined_word_count

      remaining_words = words.drop(joined_word_count)
      dup.tap { |name| name.replace_first_and_middle_name(other.first_name, remaining_words) }
    end

    def middle_name_words
      @middle_name_words ||= first_and_middle_name_words.drop(1)
    end

    def first_name
      @first_name ||= first_and_middle_name_words.first
    end

    protected

    def replace_first_and_middle_name(first_name, middle_name_words)
      @first_name = first_name
      @middle_name_words = middle_name_words
    end

    private

    def joinable_words?(words)
      return true if words.none? { |word| Vocabulary::Initials.single?(word) }
      return false unless words.all? { |word| Vocabulary::Initials.single?(word) }

      joined_initials = words.join.upcase
      Vocabulary::Initials.recognized?(joined_initials)
    end

    def first_and_middle_name_words
      @first_and_middle_name_words ||= begin
        first_name = Vocabulary::Initials.separate_first_word(@person_name.first_name)
        first_and_middle_names = [first_name, @person_name.middle_name].compact
        split_into_words(first_and_middle_names.join(" "))
      end
    end

    def split_into_words(text)
      words = text.split(SPACE_OR_HYPHEN_REGEXP).map { |word| normalize_word(word) }
      words.reject(&:empty?)
    end

    def normalize_word(word)
      normalized_word = TextNormalizer.normalize_for_comparison(word)
      Vocabulary::Initials.single?(word) ? normalized_word.slice(0, 1) : normalized_word
    end
  end

  private_constant :ComparableName
end
