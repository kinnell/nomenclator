# frozen_string_literal: true

module Nomenclator
  module IssueDetector
    NOT_APPLICABLE_REGEXP = %r{\An/a\.?\z}i
    LETTER_NUMBER_OR_SYMBOL_REGEXP = %r{[\p{L}\p{N}\p{S}@#*_]}
    NON_NAME_CONTENT_REGEXP = %r{[\p{N}\p{S}@#*_:]|\bwww\.|\.(?:com|edu|gov|net|org)\b}i
    MULTIPLE_PEOPLE_REGEXP = %r{[^[:space:]] ?& ?[^[:space:]]|[^[:space:]] (?:and|or|c/o) [^[:space:]]}i
    CONJUNCTION_BETWEEN_FIRST_NAMES_REGEXP = %r{[^[:space:]] [ey] [^[:space:]]}
    FULL_NAMES_WITH_SLASH_REGEXP = %r{[^[:space:]] [^[:space:]]{2,}/[^[:space:]]{2,} [^[:space:]]}
    MAXIMUM_LENGTH = 255

    REJECTABLE_ISSUES = %i[
      blank_name
      name_too_long
      non_name_content
      organization_name
      placeholder_name
      test_record
    ].freeze

    UNMATCHABLE_ISSUES = %i[
      incomplete_name
      multiple_people
      newborn_placeholder
    ].freeze

    ISSUES = [*REJECTABLE_ISSUES, *UNMATCHABLE_ISSUES, :possible_placeholder].freeze

    class << self
      def find_part_issues(value, as:)
        part_name = as
        text = TextNormalizer.call(value)
        return [] if text.empty? || FieldsParser.missing_value?(value, as: part_name)

        if part_name == :name_suffix
          name_suffix = PersonName.new(name_suffix: value).name_suffix
          return detect_suffix_issues(name_suffix)
        end

        organization_name_included = NameText.new(text).organization_name_included?
        checked_part_name = part_name == :preferred_name ? :first_name : part_name
        checked_text = organization_name_included ? text : Extractors::PreferredName.remove_organizations(text)
        person_name = PersonName.new(checked_part_name => checked_text)
        issues = call(person_name, whole_name_provided: false)

        issues - [:incomplete_name]
      end

      def call(person_name, whole_name_provided: true)
        text = join_words(person_name.first_name, person_name.preferred_name, person_name.middle_name, person_name.last_name)
        return [:blank_name] if blank?(text)

        content_issues = detect_content_issues(person_name, text)
        phrase_issues = Settings.current.phrase_index.find_issues(person_name, whole_name_provided: whole_name_provided)

        issues = content_issues + phrase_issues
        issues << :multiple_people if multiple_people?(person_name) && !issues.include?(:organization_name)
        issues << :incomplete_name if person_name.incomplete? && !unmatchable?(issues)
        issues
      end

      def unmatchable?(issues)
        rejectable?(issues) || issues.intersect?(UNMATCHABLE_ISSUES)
      end

      def rejectable?(issues)
        issues.intersect?(REJECTABLE_ISSUES)
      end

      def blank?(text)
        !text.match?(LETTER_NUMBER_OR_SYMBOL_REGEXP) || not_applicable?(text)
      end

      def not_applicable?(text)
        text.match?(NOT_APPLICABLE_REGEXP)
      end

      private

      def multiple_people?(person_name)
        first_and_middle_name = join_words(person_name.first_name, person_name.middle_name)
        return true if first_and_middle_name.match?(CONJUNCTION_BETWEEN_FIRST_NAMES_REGEXP)

        name = join_words(first_and_middle_name, person_name.last_name)
        return true if name.match?(FULL_NAMES_WITH_SLASH_REGEXP)

        [name, *person_name.titles].any? { |text| text.match?(MULTIPLE_PEOPLE_REGEXP) }
      end

      def detect_content_issues(person_name, text)
        entire_text = join_words(*person_name.titles, text, person_name.name_suffix, *person_name.credentials)

        issues = []
        issues << :name_too_long if entire_text.length > MAXIMUM_LENGTH
        issues << :non_name_content if text.match?(NON_NAME_CONTENT_REGEXP) || non_name_suffix?(person_name.name_suffix)
        issues
      end

      def detect_suffix_issues(name_suffix)
        issues = []
        issues << :name_too_long if name_suffix.length > MAXIMUM_LENGTH
        issues << :non_name_content if non_name_suffix?(name_suffix)
        issues
      end

      def non_name_suffix?(name_suffix)
        return false if name_suffix.nil? || Vocabulary::Suffixes.recognized?(name_suffix)

        name_suffix.match?(NON_NAME_CONTENT_REGEXP)
      end

      def join_words(*words)
        words.compact.join(" ")
      end
    end
  end

  private_constant :IssueDetector
end
