# frozen_string_literal: true

module Nomenclator
  class NameCapitalizer
    PART_CLASSES = {
      first_name: Parts::FirstName,
      preferred_name: Parts::PreferredName,
      middle_name: Parts::MiddleName,
      last_name: Parts::LastName,
    }.freeze

    def initialize(text, as:)
      written_text = TextNormalizer.convert_to_utf8(text.to_s)
      text = TextNormalizer.call(written_text)

      @name_text = NameText.new(text, written_text: written_text)
      @part_name = as
    end

    def call
      parts = begin
        if @part_name == :full_name
          read_parts
        else
          part_class = PART_CLASSES.fetch(@part_name)
          [part_class.new(@name_text.words)]
        end
      end

      capitalized_words = parts.map(&:capitalize_words).reduce(:merge)

      @name_text.replace_words(capitalized_words)
    end

    private

    def read_parts
      return [Parts::LastName.new(@name_text.words)] if @name_text.organization_name?

      name_reader = NameReader.new(@name_text)

      [
        build_part(Parts::Titles, name_reader.title_words),
        build_part(Parts::FirstName, name_reader.first_name_words),
        build_part(Parts::LastName, name_reader.last_name_words),
        build_part(Parts::Suffix, name_reader.suffix_words),
        build_part(Parts::Credentials, name_reader.credential_words),
        build_part(Parts::PreferredName, @name_text.preferred_name_words),
        build_part(Parts::Note, @name_text.note_words),
      ]
    end

    def build_part(part_class, words)
      written_words = words.flat_map(&:pieces).reject(&:symbols_only?)
      part_class.new(written_words, in_single_case: @name_text.single_case?)
    end
  end

  private_constant :NameCapitalizer
end
