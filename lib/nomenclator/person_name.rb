# frozen_string_literal: true

module Nomenclator
  class PersonName
    PART_NAMES = %i[
      titles
      first_name
      preferred_name
      middle_name
      last_name
      name_suffix
      credentials
    ].freeze

    LIST_PART_NAMES = %i[
      titles
      credentials
    ].freeze

    TEXT_PART_NAMES = (PART_NAMES - LIST_PART_NAMES).freeze

    PART_ALIASES = {
      first: :first_name,
      given: :first_name,
      given_name: :first_name,
      forename: :first_name,
      preferred: :preferred_name,
      nickname: :preferred_name,
      given_informal: :preferred_name,
      middle: :middle_name,
      given2: :middle_name,
      last: :last_name,
      surname: :last_name,
      suffix: :name_suffix,
      generation: :name_suffix,
      title_suffix: :credentials,
    }.freeze

    LETTER_REGEXP = %r{\p{L}}
    SPACE_OR_HYPHEN_REGEXP = %r{[ -]}

    private_constant :LETTER_REGEXP
    private_constant :SPACE_OR_HYPHEN_REGEXP

    attr_reader :titles
    attr_reader :first_name
    attr_reader :preferred_name
    attr_reader :middle_name
    attr_reader :last_name
    attr_reader :name_suffix
    attr_reader :credentials
    attr_reader :raw_input
    attr_reader :issues

    alias_method :first, :first_name
    alias_method :given, :first_name
    alias_method :given_name, :first_name
    alias_method :forename, :first_name
    alias_method :preferred, :preferred_name
    alias_method :nickname, :preferred_name
    alias_method :given_informal, :preferred_name
    alias_method :middle, :middle_name
    alias_method :given2, :middle_name
    alias_method :last, :last_name
    alias_method :surname, :last_name
    alias_method :suffix, :name_suffix
    alias_method :generation, :name_suffix
    alias_method :title_suffix, :credentials

    def initialize(args = {})
      args = PartAliases.resolve(args)
      unknown_part_names = args.keys - PART_NAMES - [:raw_input]
      raise ArgumentError, "Unknown name parts: #{unknown_part_names.join(', ')}" if unknown_part_names.any?

      @titles = normalize_text_list(args[:titles])
      @first_name = normalize_text(args[:first_name])
      @preferred_name = normalize_text(args[:preferred_name])
      @middle_name = normalize_text(args[:middle_name])
      @last_name = normalize_text(args[:last_name])
      @name_suffix = normalize_suffix(args[:name_suffix])
      @credentials = normalize_text_list(args[:credentials])
      @raw_input = copy_and_freeze(args[:raw_input])

      @issues = IssueDetector.call(self).freeze

      freeze
    end

    ############################################################################
    ## Parts
    ############################################################################

    def middle_initial
      middle_initials&.slice(0)
    end

    def middle_initials
      words = @middle_name.to_s.split(SPACE_OR_HYPHEN_REGEXP)
      letters = words.filter_map { |word| word[LETTER_REGEXP] }
      return nil if letters.empty?

      TextNormalizer.remove_diacritics(letters.join).upcase
    end

    def initials(delimiter: :none)
      first_and_middle_names = [@first_name, @middle_name].compact
      first_and_middle_name_words = first_and_middle_names.flat_map { |name| name.split(SPACE_OR_HYPHEN_REGEXP) }

      words = [*first_and_middle_name_words, @last_name].compact
      letters = words.filter_map { |word| word[LETTER_REGEXP] }

      initials = letters.map do |letter|
        letter_without_diacritics = TextNormalizer.remove_diacritics(letter)
        letter_without_diacritics.upcase
      end

      joined_initials = join_initials(initials, delimiter: delimiter)

      joined_initials unless initials.empty?
    end

    def incomplete?
      [@first_name, @last_name].any? do |part|
        normalized_part = TextNormalizer.normalize_for_comparison(part.to_s)
        !normalized_part.match?(LETTER_REGEXP)
      end
    end

    ############################################################################
    ## Comparison
    ############################################################################

    def compare(other)
      validate_person_name!(other)
      NameComparer.call(self, other)
    end

    def match?(other, minimum_level: nil, minimum_score: nil)
      validate_person_name!(other)
      NameComparer.match?(self, other, minimum_level: minimum_level, minimum_score: minimum_score)
    end

    def match_key
      return nil unless matchable?

      first_word_of_first_name = @first_name.split.first
      normalized_last_name = TextNormalizer.normalize_for_comparison(@last_name)
      normalized_first_name = TextNormalizer.normalize_for_comparison(first_word_of_first_name)

      "#{normalized_last_name} #{normalized_first_name}"
    end

    ############################################################################
    ## Equality
    ############################################################################

    def ==(other)
      other.is_a?(PersonName) && to_h == other.to_h
    end

    alias_method :eql?, :==

    def hash
      [self.class, to_h].hash
    end

    ############################################################################
    ## Validation
    ############################################################################

    def blank?
      @issues.include?(:blank_name)
    end

    def review_required?
      valid? && @issues.any?
    end

    def valid?
      !rejected?
    end

    def rejected?
      IssueDetector.rejectable?(@issues)
    end

    def matchable?
      !IssueDetector.unmatchable?(@issues)
    end

    def organization_name_included?
      @issues.include?(:organization_name)
    end

    ############################################################################
    ## Formats
    ############################################################################

    def formal_name
      name_with_titles = join_parts([*@titles, full_name], separator: " ")

      join_parts([
        name_with_titles,
        *@credentials,
      ], separator: ", ")
    end

    def preferred_name_and_last_name
      join_parts([
        @preferred_name || @first_name,
        @last_name,
      ], separator: " ")
    end

    def first_name_and_last_name
      join_parts([
        @first_name,
        @last_name,
      ], separator: " ")
    end

    def sortable_name
      first_and_middle_name = join_parts([@first_name, @middle_name], separator: " ")

      join_parts([
        @last_name,
        first_and_middle_name,
        @name_suffix,
      ], separator: ", ")
    end

    def salutation(style)
      case style
      when :formal
        if @titles.any? && @last_name
          join_parts([*@titles, @last_name], separator: " ")
        else
          full_name
        end
      when :informal
        @preferred_name || @first_name || full_name
      else
        raise ArgumentError, "Unknown salutation style: #{style.inspect}"
      end
    end

    def full_name
      join_parts([
        @first_name,
        @middle_name,
        @last_name,
        @name_suffix,
      ], separator: " ")
    end

    alias_method :to_s, :full_name

    def format_as(template, fallback_values = {})
      fallback_values = PartAliases.resolve(fallback_values)

      values = build_template_values.merge(fallback_values) do |_name, value, fallback_value|
        value || fallback_value
      end

      values_by_alias = PART_ALIASES.transform_values { |part_name| values[part_name] }

      format(template, values_by_alias.merge(values))
    end

    def to_ascii
      ascii_parts = to_h.transform_values { |value| convert_to_ascii(value) }
      self.class.new({ **ascii_parts, raw_input: @raw_input })
    end

    def as_json(*)
      to_h.transform_keys(&:to_s)
    end

    def to_h
      PART_NAMES.to_h { |part_name| [part_name, public_send(part_name)] }
    end

    def inspect
      "#<PersonName [FILTERED]>"
    end

    private

    def validate_person_name!(other)
      raise ArgumentError, "Expected a PersonName, got: #{other.class}" unless other.is_a?(PersonName)
    end

    def join_parts(parts, separator:)
      parts
        .reject { |part| part.to_s.empty? }
        .join(separator)
        .encode(Encoding::UTF_8)
    end

    def build_template_values
      values = to_h
      values[:titles] = @titles.any? ? @titles.join(" ") : nil
      values[:credentials] = @credentials.any? ? @credentials.join(", ") : nil

      values
    end

    def join_initials(initials, delimiter:)
      case delimiter
      when :none
        initials.join
      when :dots
        initials.map { |initial| "#{initial}." }.join
      when :spaces
        initials.join(" ")
      when :dots_and_spaces
        initials.map { |initial| "#{initial}." }.join(" ")
      when String
        initials.join(delimiter)
      else
        raise ArgumentError, "Expected text or one of :none, :dots, :spaces, :dots_and_spaces, got: #{delimiter.inspect}"
      end
    end

    def convert_to_ascii(value)
      case value
      when Array
        value.map { |text| TextNormalizer.convert_to_ascii(text) }
      when String
        TextNormalizer.convert_to_ascii(value)
      end
    end

    def copy_and_freeze(value)
      case value
      when Hash
        value.transform_values { |nested_value| copy_and_freeze(nested_value) }.freeze
      when Array
        value.map { |nested_value| copy_and_freeze(nested_value) }.freeze
      else
        value.dup.freeze
      end
    end

    def normalize_suffix(value)
      text = normalize_text(value)
      Vocabulary::Suffixes.standardize(text) if text
    end

    def normalize_text_list(values)
      Array(values).filter_map { |value| normalize_text(value) }.freeze
    end

    def normalize_text(value)
      text = TextNormalizer.call(value)
      text.freeze unless text.empty?
    end
  end
end
