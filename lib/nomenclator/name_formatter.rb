# frozen_string_literal: true

module Nomenclator
  class NameFormatter
    VALUE_NAMES = [
      *PersonName::PART_NAMES,
      :first_initial,
      :first_initials,
      :middle_initial,
      :middle_initials,
      :last_initial,
      :name_suffix_without_period,
      :fallback_title,
    ].freeze

    ALIASES = {
      **PersonName::PART_ALIASES,
      first_name_and_last_name: :standard_name,
      preferred_name_and_last_name: :informal_standard_name,
      sortable_name: :sorted_name,
      to_s: :full_name,
    }.freeze

    NON_SPACE_REGEXP = %r{[^[:space:]]}

    class << self
      def call(person_name, format_name)
        new(person_name).call(format_name)
      end
    end

    def initialize(person_name, values: {})
      @parts = person_name.to_h.merge(values.slice(*PersonName::PART_NAMES))
      @values = resolve_format_aliases(values.except(*PersonName::PART_NAMES))
      @settings = Settings.current
      @templates = @settings.formats
      @texts_by_value_name = {}
    end

    def call(format_name)
      render(@templates.fetch(format_name))
    end

    def render(template)
      unknown_name = template.value_names.find { |value_name| !known?(value_name) }
      raise KeyError, "key{#{unknown_name}} not found" if unknown_name

      template.render(self)
    end

    def text_for(value_name)
      resolved_name = ALIASES.fetch(value_name, value_name)

      @texts_by_value_name.fetch(resolved_name) do
        text = build_value(resolved_name).to_s
        @texts_by_value_name[resolved_name] = printable?(text) ? text : nil
      end
    end

    def value_included_in?(value_name)
      resolved_name = ALIASES.fetch(value_name, value_name)
      return true if @values.key?(resolved_name)
      return false if resolved_name == :fallback_title

      template = @templates[resolved_name]
      template.nil? || template.value_included?(self)
    end

    private

    def resolve_format_aliases(values)
      values.each_with_object({}) do |(name, value), resolved_values|
        format_name = ALIASES.fetch(name, name)
        raise ArgumentError, "More than one value for the format: #{format_name}" if resolved_values.key?(format_name)

        resolved_values[format_name] = value
      end
    end

    def known?(value_name)
      resolved_name = ALIASES.fetch(value_name, value_name)
      @values.key?(resolved_name) || @templates.key?(resolved_name) || VALUE_NAMES.include?(resolved_name)
    end

    def build_value(value_name)
      return @values[value_name] if @values.key?(value_name)
      return call(value_name) if @templates.key?(value_name)

      build_name_value(value_name)
    end

    def build_name_value(value_name)
      case value_name
      when :titles
        join_list(@parts[:titles], separator: " ")
      when :credentials
        join_list(@parts[:credentials], separator: ", ")
      when :first_initial
        extract_first_initial(:first_name)
      when :first_initials
        first_name = TextNormalizer.call(@parts[:first_name])
        InitialsExtractor.call(Vocabulary::Initials.separate_first_word(first_name))
      when :middle_initial
        extract_first_initial(:middle_name)
      when :middle_initials
        InitialsExtractor.call(TextNormalizer.call(@parts[:middle_name]))
      when :last_initial
        extract_first_initial(:last_name)
      when :name_suffix_without_period
        @parts[:name_suffix].to_s.delete_suffix(".")
      when :fallback_title
        @settings.fallback_title
      else
        @parts[value_name]
      end
    end

    def extract_first_initial(part_name)
      InitialsExtractor.extract_first(TextNormalizer.call(@parts[part_name]))
    end

    def join_list(values, separator:)
      texts = Array(values).map(&:to_s)
      texts.select { |text| printable?(text) }.join(separator)
    end

    def printable?(text)
      text.scrub.match?(NON_SPACE_REGEXP)
    end
  end

  private_constant :NameFormatter
end
