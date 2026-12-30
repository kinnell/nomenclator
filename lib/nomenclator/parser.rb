# frozen_string_literal: true

module Nomenclator
  class Parser
    class << self
      def call(input)
        new(input).call
      end
    end

    def initialize(input)
      @input = input
      text = TextNormalizer.call(input)

      @name_text = NameText.new(text)
      @name_reader = NameReader.new(@name_text)
    end

    def call
      return PersonName.new(last_name: @name_text.text, raw_input: @input) if @name_text.organization_name_included?

      first_and_middle_names = build_part(Parts::FirstName, @name_reader.first_name_words).without_missing_middle_name_codes
      first_name_word, *middle_name_words = first_and_middle_names.separate_initials
      first_name_words = [first_name_word].compact
      middle_name = build_part(Parts::MiddleName, middle_name_words).value

      PersonName.new({
        titles: Parts::Titles.new(@name_reader.title_words).value,
        first_name: build_part(Parts::FirstName, first_name_words).value,
        preferred_name: read_preferred_name,
        middle_name: IssueDetector.not_applicable?(middle_name) ? nil : middle_name,
        last_name: last_name_only_suffixes? ? nil : last_name.value,
        name_suffix: Parts::NameSuffix.new(suffix_words).value,
        credentials: Parts::Credentials.new(@name_reader.credential_words).value,
        raw_input: @input,
      })
    end

    private

    def read_preferred_name
      Parts::PreferredName.from_text(@name_text.preferred_name, name_text: @name_text).value
    end

    def suffix_words
      if last_name_only_suffixes?
        [*@name_reader.suffix_words, *last_name.words]
      else
        @name_reader.suffix_words
      end
    end

    def last_name_only_suffixes?
      @name_reader.first_name_words.any? && last_name.only_unmistakable_suffixes?
    end

    def last_name
      @last_name ||= build_part(Parts::LastName, @name_reader.last_name_words)
    end

    def build_part(part_class, words)
      part_class.new(words, name_text: @name_text)
    end
  end

  private_constant :Parser
end
