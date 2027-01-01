# frozen_string_literal: true

module Nomenclator
  class FieldsParser
    OTHER_FIELD_SEGMENT = Segment.new([Word.new("-")].freeze).freeze

    FIELD_NAMES_WITH_MOVABLE_SUFFIX = %i[
      middle_name
      last_name
    ].freeze

    MISSING_VALUES = DataFile.load("missing_field_values").transform_keys(&:to_sym).freeze

    Field = Data.define(:titles, :words, :preferred_name, :name_suffix, :credentials) do
      def initialize(words:, preferred_name:, titles: [], name_suffix: nil, credentials: [])
        super
      end
    end

    class << self
      def call(fields)
        new(fields).call
      end

      def missing_value?(value, as:)
        field_name = as
        return false unless MISSING_VALUES.key?(field_name)

        text = TextNormalizer.call(value)
        IssueDetector.blank?(text) || MISSING_VALUES.fetch(field_name).include?(text.downcase)
      end
    end

    def initialize(fields)
      @input = fields.to_hash if fields.respond_to?(:to_hash)
      resolved_fields = PartAliases.resolve(fields)
      @fields = clear_missing_values(resolved_fields)

      unknown_field_names = @fields.keys - PersonName::PART_NAMES
      raise ArgumentError, "Unknown name fields: #{unknown_field_names.join(', ')}" if unknown_field_names.any?
    end

    def call
      return build_name(@fields) if organization_name_included?

      first_name_field = read_field(:first_name)
      middle_name_field = read_field(:middle_name)
      last_name_field = read_field(:last_name)
      fields_with_first_name_first = [first_name_field, middle_name_field, last_name_field]
      fields_with_last_name_first = [last_name_field, first_name_field, middle_name_field]

      first_name_words, middle_name_words = separate_first_and_middle_name_words(first_name_field.words, middle_name_field.words)
      name_suffix, name_suffix_credentials = separate_name_suffix_and_credentials(@fields[:name_suffix])
      preferred_name = capitalize_preferred_name(@fields[:preferred_name])
      titles = normalize_list(:titles).map { |title| Vocabulary::Titles.standardize(title) }
      credentials = normalize_list(:credentials).map { |credential| Vocabulary::Credentials.standardize(credential) }

      titles_in_names = fields_with_first_name_first.flat_map(&:titles)
      preferred_names_in_names = fields_with_first_name_first.map(&:preferred_name)
      name_suffixes_in_names = fields_with_last_name_first.map(&:name_suffix)
      credentials_in_names = fields_with_last_name_first.flat_map(&:credentials)

      build_name({
        titles: titles | titles_in_names,
        first_name: Parts::FirstName.new(first_name_words).value,
        preferred_name: find_first_value(preferred_name, *preferred_names_in_names),
        middle_name: Parts::MiddleName.new(middle_name_words).value,
        last_name: Parts::LastName.new(last_name_field.words).value,
        name_suffix: find_first_value(name_suffix, *name_suffixes_in_names),
        credentials: credentials | name_suffix_credentials | credentials_in_names,
      })
    end

    private

    def clear_missing_values(fields)
      fields.to_h do |field_name, value|
        value_missing = self.class.missing_value?(value, as: field_name)
        [field_name, value_missing ? nil : value]
      end
    end

    def build_name(parts)
      PersonName.new({ **@fields, **parts, raw_input: @input })
    end

    def organization_name_included?
      names = @fields.values_at(:first_name, :middle_name, :last_name)
      text = names.map { |name| TextNormalizer.call(name) }.join(" ")
      normalized_text = TextNormalizer.call(text)

      NameText.new(normalized_text).organization_name_included?
    end

    def find_first_value(*values)
      values.find { |value| !TextNormalizer.call(value).empty? }
    end

    def normalize_list(field_name)
      values = Array(@fields[field_name]).map { |value| TextNormalizer.call(value) }
      values.reject(&:empty?)
    end

    ############################################################################
    ## Fields
    ############################################################################

    def read_field(field_name)
      text = TextNormalizer.call(@fields[field_name])
      name_text = NameText.new(text)
      preferred_name = capitalize_preferred_name(name_text.preferred_name)
      segment = Segment.new(read_words(name_text))

      suffix_movable = FIELD_NAMES_WITH_MOVABLE_SUFFIX.include?(field_name) && segment.only_unmistakable_suffixes?
      return Field.new(words: [], preferred_name: preferred_name, name_suffix: segment.first.text) if suffix_movable

      if field_name == :first_name && only_title?(segment)
        title = Vocabulary::Titles.standardize(segment.first.text)
        return Field.new(words: [], preferred_name: preferred_name, titles: [title])
      end

      return Field.new(words: segment.words, preferred_name: preferred_name) unless segment.size > 1

      segments = field_name == :last_name ? [segment, OTHER_FIELD_SEGMENT] : [OTHER_FIELD_SEGMENT, segment]
      credential_extractor = Extractors::Credentials.new(segments)
      suffix_extractor = Extractors::Suffixes.new(credential_extractor.remaining_segments)
      name_segments = suffix_extractor.remaining_segments - [OTHER_FIELD_SEGMENT]
      title_extractor = Extractors::Titles.new(name_segments)

      field_parts = {
        titles: Parts::Titles.new(title_extractor.words).value,
        words: title_extractor.remaining_segments.flat_map(&:words),
        preferred_name: preferred_name,
        name_suffix: Parts::NameSuffix.new(suffix_extractor.words).value,
        credentials: Parts::Credentials.new(credential_extractor.words).value,
      }

      Field.new(**field_parts)
    end

    def capitalize_preferred_name(preferred_name)
      Parts::PreferredName.from_text(preferred_name).value
    end

    def only_title?(segment)
      return false unless segment.one? && segment.first.title?

      title = segment.first.text
      !Vocabulary::Titles.also_used_as_name?(title) && !Vocabulary::Titles.resembles_initials?(title)
    end

    def separate_first_and_middle_name_words(first_name_field_words, middle_name_field_words)
      first_name = Parts::FirstName.new(first_name_field_words).without_missing_middle_name_codes
      first_name_words = first_name.separate_initials
      return Parts::FirstName.new(first_name_words).separate_middle_initials if middle_name_field_words.empty?

      middle_name_words = Parts::MiddleName.new(middle_name_field_words).separate_initials

      [first_name_words, middle_name_words]
    end

    def separate_name_suffix_and_credentials(name_suffix)
      text = TextNormalizer.call(name_suffix)
      name_text = NameText.new(text, enclosed_text_kept: true)
      words = read_words(name_text)

      credential_words, name_suffix_words = words.partition(&:credential?)
      return [name_suffix, []] if credential_words.empty?

      name_suffix = name_suffix_words.map(&:text).join(" ")
      credentials = Parts::Credentials.new(credential_words).value

      [name_suffix, credentials]
    end

    def read_words(name_text)
      name_text.segments.flat_map(&:words)
    end
  end

  private_constant :FieldsParser
end
