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

    private_constant :LETTER_REGEXP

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

    def first_initial
      InitialsExtractor.extract_first(@first_name)
    end

    def first_initials
      InitialsExtractor.call(Vocabulary::Initials.separate_first_word(@first_name))
    end

    def middle_initial
      InitialsExtractor.extract_first(@middle_name)
    end

    def middle_initials
      InitialsExtractor.call(@middle_name)
    end

    def last_initial
      InitialsExtractor.extract_first(@last_name)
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

      first_word_of_first_name = Vocabulary::Initials.separate_first_word(@first_name).split.first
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

    def present?
      !blank?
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

    def informal_first_name
      NameFormatter.call(self, :informal_first_name)
    end

    def informal_short_name
      NameFormatter.call(self, :informal_short_name)
    end

    def informal_standard_name
      NameFormatter.call(self, :informal_standard_name)
    end

    def standard_name
      NameFormatter.call(self, :standard_name)
    end

    def full_name
      NameFormatter.call(self, :full_name)
    end

    def full_name_with_middle_initial
      NameFormatter.call(self, :full_name_with_middle_initial)
    end

    def formal_name
      NameFormatter.call(self, :formal_name)
    end

    def professional_name
      NameFormatter.call(self, :professional_name)
    end

    def abbreviated_name
      NameFormatter.call(self, :abbreviated_name)
    end

    def citation_name
      NameFormatter.call(self, :citation_name)
    end

    def sorted_name
      NameFormatter.call(self, :sorted_name)
    end

    def informal_sorted_name
      NameFormatter.call(self, :informal_sorted_name)
    end

    def informal_sorted_name_with_suffix
      NameFormatter.call(self, :informal_sorted_name_with_suffix)
    end

    alias_method :to_s, :full_name
    alias_method :first_name_and_last_name, :standard_name
    alias_method :preferred_name_and_last_name, :informal_standard_name
    alias_method :sortable_name, :sorted_name

    def salutation(style = nil)
      case style
      when nil
        NameFormatter.call(self, :salutation)
      when :formal
        @titles.any? && @last_name ? [*@titles, @last_name].join(" ") : full_name
      when :informal
        @preferred_name || @first_name || full_name
      else
        raise ArgumentError, "Unknown salutation style: #{style.inspect}"
      end
    end

    def initials(delimiter: :none)
      formatted_initials = NameFormatter.call(self, :initials)
      joined_initials = join_initials(formatted_initials, delimiter: delimiter)

      joined_initials unless formatted_initials.empty?
    end

    def format_as(template, values = {})
      formatter = NameFormatter.new(self, values: PartAliases.resolve(values))
      formatter.render(FormatTemplate.parse(template))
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
      return "#<PersonName [FILTERED]>" if Settings.current.filter_inspection

      present_parts = to_h.reject { |_part_name, value| value.nil? || value.empty? }
      descriptions = present_parts.map { |part_name, value| "#{part_name}: #{value.inspect}" }

      descriptions.empty? ? "#<PersonName>" : "#<PersonName #{descriptions.join(', ')}>"
    end

    private

    def validate_person_name!(other)
      raise ArgumentError, "Expected a PersonName, got: #{other.class}" unless other.is_a?(PersonName)
    end

    def respond_to_missing?(method_name, include_private = false)
      Settings.current.formats.key?(method_name) || super
    end

    def method_missing(method_name, *arguments)
      return super unless arguments.empty? && Settings.current.formats.key?(method_name)

      NameFormatter.call(self, method_name)
    end

    def join_initials(formatted_initials, delimiter:)
      initials = InitialsExtractor.split(formatted_initials)

      case delimiter
      when :none
        formatted_initials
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
