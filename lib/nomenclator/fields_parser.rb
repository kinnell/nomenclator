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

      first_name_field = read_first_name_field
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
        titles: add_titles(titles_in_names, to: titles),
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

    def too_long?(texts)
      texts.join(" ").length > IssueDetector::MAXIMUM_LENGTH
    end

    def normalize_list(field_name)
      values = Array(@fields[field_name]).map { |value| TextNormalizer.call(value) }
      values.reject(&:empty?)
    end

    ############################################################################
    ## Fields
    ############################################################################

    def read_first_name_field
      name_text = build_name_text(:first_name)
      field = begin
        if only_titles?(name_text) && name_text.preferred_name
          read_preferred_name_as_first_name(name_text)
        elsif only_titles?(name_text) && preferred_name_in_other_field?
          Field.new(words: [], preferred_name: nil, titles: read_titles(name_text))
        else
          read_field(:first_name, name_text: name_text)
        end
      end

      return field unless only_provided_title?(field.words)

      field.with(words: [], titles: read_titles(name_text) + field.titles)
    end

    def read_field(field_name, name_text: build_name_text(field_name))
      preferred_name = capitalize_preferred_name(name_text.preferred_name)
      segment = Segment.new(read_words(name_text))

      suffix_movable = FIELD_NAMES_WITH_MOVABLE_SUFFIX.include?(field_name) && segment.only_unmistakable_suffixes?
      return Field.new(words: [], preferred_name: preferred_name, name_suffix: segment.first.text) if suffix_movable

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

    def build_name_text(field_name)
      text = TextNormalizer.call(@fields[field_name])
      NameText.new(text)
    end

    def capitalize_preferred_name(preferred_name)
      Parts::PreferredName.from_text(preferred_name).value
    end

    def only_titles?(name_text)
      build_title_extractor(name_text).remaining_segments == [OTHER_FIELD_SEGMENT]
    end

    def preferred_name_in_other_field?
      preferred_names_in_names = %i[middle_name last_name].map { |field_name| build_name_text(field_name).preferred_name }
      !find_first_value(@fields[:preferred_name], *preferred_names_in_names).nil?
    end

    def read_preferred_name_as_first_name(name_text)
      field = read_field(:first_name, name_text: NameText.new(name_text.preferred_name))
      field.with(titles: read_titles(name_text) + field.titles)
    end

    def read_titles(name_text)
      Parts::Titles.new(build_title_extractor(name_text).words).value
    end

    def build_title_extractor(name_text)
      segment = Segment.new(read_words(name_text))
      Extractors::Titles.new([OTHER_FIELD_SEGMENT, segment])
    end

    def only_provided_title?(first_name_words)
      return false unless first_name_words.one? && first_name_words.first.unmistakable_title?

      title = Vocabulary::Titles.standardize(first_name_words.first.text)
      provided_titles = normalize_list(:titles).flat_map { |provided_title| separate_joined_titles(provided_title) }
      provided_titles.include?(title)
    end

    def add_titles(new_titles, to:)
      return to | new_titles if [to.uniq, new_titles.uniq].any? { |titles| too_long?(titles) }

      new_titles.reduce(to.uniq) do |titles, new_title|
        next titles if titles.any? { |title| title_includes?(title, new_title) }

        other_titles = titles.reject { |title| title_includes?(new_title, title) }
        [*other_titles, new_title]
      end
    end

    def title_includes?(longer_title, title)
      return false if titles_joined?(title) && !titles_joined?(longer_title)

      missing_titles = separate_joined_titles(title) - separate_joined_titles(longer_title)
      missing_titles.empty?
    end

    def titles_joined?(title)
      title.split.any? { |word| Vocabulary::Titles.connecting_word?(word) }
    end

    def separate_joined_titles(title)
      titles = title.split.reject { |word| Vocabulary::Titles.connecting_word?(word) }
      titles.map { |title_word| Vocabulary::Titles.standardize(title_word) }
    end

    def separate_first_and_middle_name_words(first_name_field_words, middle_name_field_words)
      first_name = Parts::FirstName.new(first_name_field_words).without_missing_middle_name_codes
      first_name_words = first_name.separate_initials
      return Parts::FirstName.new(first_name_words).separate_middle_initials if middle_name_field_words.empty?

      middle_name_words = Parts::MiddleName.new(middle_name_field_words).separate_initials
      name_too_long = [first_name_words, middle_name_words].any? { |words| too_long?(words.map(&:text)) }
      return [first_name_words, middle_name_words] if name_too_long

      remove_repeated_middle_name(first_name_words, middle_name_words)
    end

    def remove_repeated_middle_name(first_name_words, middle_name_words)
      return [first_name_words, middle_name_words] if first_name_words.all?(&:single_initial?)

      repeated_words = find_repeated_words(first_name_words, middle_name_words)
      return [first_name_words, middle_name_words] if repeated_words.empty?

      words_before_repeated_words = first_name_words.take(first_name_words.size - repeated_words.size)
      words_kept_in_first_name = repeated_words.take_while { |word| !word.single_initial? }
      remaining_first_name_words = words_before_repeated_words + words_kept_in_first_name
      remaining_middle_name_words = middle_name_words.drop(words_kept_in_first_name.size)

      remove_repeated_middle_name(remaining_first_name_words, remaining_middle_name_words)
    end

    def find_repeated_words(first_name_words, middle_name_words)
      maximum_word_count = [first_name_words.size - 1, middle_name_words.size].min

      repeated_word_count = maximum_word_count.downto(1).find do |word_count|
        word_pairs = first_name_words.last(word_count).zip(middle_name_words)
        word_pairs.all? { |first_name_word, middle_name_word| first_name_word.stands_for?(middle_name_word) }
      end

      repeated_word_count ? first_name_words.last(repeated_word_count) : []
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
