# frozen_string_literal: true

module Nomenclator
  class Configuration
    SINGLE_WORD_REGEXP = %r{\A[^[:space:],]+\z}
    FORMAT_NAME_REGEXP = %r{\A[a-z][a-z0-9_]*\z}

    private_constant :SINGLE_WORD_REGEXP
    private_constant :FORMAT_NAME_REGEXP

    def initialize(settings)
      @settings = settings
    end

    ############################################################################
    ## Parts
    ############################################################################

    def add_titles(*titles)
      normalize_single_words(titles).each do |title|
        key = Vocabulary::Titles.normalize_for_lookup(title)
        @settings.titles[key] = title.freeze
        @settings.removed_titles.delete(key)
      end
    end

    def remove_titles(*titles)
      normalize_single_words(titles).each do |title|
        key = Vocabulary::Titles.normalize_for_lookup(title)
        @settings.titles.delete(key)
        @settings.removed_titles << key
      end
    end

    def add_suffixes(*suffixes)
      normalize_single_words(suffixes).each do |suffix|
        key = Vocabulary::Suffixes.normalize_for_lookup(suffix)
        @settings.suffixes[key] = suffix.freeze
        @settings.removed_suffixes.delete(key)
      end
    end

    def remove_suffixes(*suffixes)
      normalize_single_words(suffixes).each do |suffix|
        key = Vocabulary::Suffixes.normalize_for_lookup(suffix)
        @settings.suffixes.delete(key)
        @settings.removed_suffixes << key
      end
    end

    def add_credentials(*credentials)
      normalize_single_words(credentials).each do |credential|
        key = Vocabulary::Credentials.normalize_for_lookup(credential)
        @settings.credentials[key] = credential.freeze
        @settings.removed_credentials.delete(key)
      end
    end

    def remove_credentials(*credentials)
      normalize_single_words(credentials).each do |credential|
        key = Vocabulary::Credentials.normalize_for_lookup(credential)
        @settings.credentials.delete(key)
        @settings.removed_credentials << key
      end
    end

    def add_particles(*particles)
      normalize_single_words(particles).each do |particle|
        key = Vocabulary::NameWords.normalize_for_lookup(particle)
        @settings.particles << key
        @settings.removed_particles.delete(key)
      end
    end

    def remove_particles(*particles)
      normalize_single_words(particles).each do |particle|
        key = Vocabulary::NameWords.normalize_for_lookup(particle)
        @settings.particles.delete(key)
        @settings.removed_particles << key
      end
    end

    ############################################################################
    ## Formats
    ############################################################################

    def add_formats(templates_by_name)
      raise ArgumentError, "Expected a hash of formats, got: #{templates_by_name.class}" unless templates_by_name.respond_to?(:to_hash)

      added_formats = templates_by_name.to_hash.to_h do |format_name, template|
        validate_format_name!(format_name)
        [format_name.to_sym, FormatTemplate.parse(template)]
      end

      formats = @settings.formats.merge(added_formats)
      validator = FormatValidator.new(formats)
      added_formats.each_key { |format_name| validator.validate!(format_name) }

      @settings.formats = formats.freeze
    end

    def fallback_title
      @settings.fallback_title
    end

    def fallback_title=(title)
      raise ArgumentError, "Expected :fallback_title to be text or nil, got: #{title.inspect}" unless title.nil? || title.is_a?(String)

      text = TextNormalizer.call(title)
      @settings.fallback_title = text.empty? ? nil : text.freeze
    end

    ############################################################################
    ## Privacy
    ############################################################################

    def filter_inspection
      @settings.filter_inspection
    end

    def filter_inspection=(filtered)
      raise ArgumentError, "Expected :filter_inspection to be true or false, got: #{filtered.inspect}" unless [true, false].include?(filtered)

      @settings.filter_inspection = filtered
    end

    ############################################################################
    ## Issues
    ############################################################################

    def add_flagged_phrases(*phrases, issue:)
      normalized_phrases = normalize_phrases(phrases, issue: issue)
      @settings.added_phrases[issue] = @settings.added_phrases_for(issue) | normalized_phrases
      @settings.removed_phrases[issue] = @settings.removed_phrases_for(issue) - normalized_phrases
    end

    def remove_flagged_phrases(*phrases, issue:)
      normalized_phrases = normalize_phrases(phrases, issue: issue)
      @settings.added_phrases[issue] = @settings.added_phrases_for(issue) - normalized_phrases
      @settings.removed_phrases[issue] = @settings.removed_phrases_for(issue) | normalized_phrases
    end

    ############################################################################
    ## Comparison
    ############################################################################

    def add_preferred_names(preferred_names_by_formal_name)
      current_names = @settings.added_formal_names_by_preferred_name
      added_names = Vocabulary::PreferredNames.index_by_preferred_name(preferred_names_by_formal_name)

      @settings.added_formal_names_by_preferred_name = current_names.merge(added_names) do |_preferred_name, formal_names, added_formal_names|
        formal_names | added_formal_names
      end
    end

    def remove_preferred_names(preferred_names_by_formal_name)
      removed_names = Vocabulary::PreferredNames.index_by_preferred_name(preferred_names_by_formal_name)

      @settings.formal_names_by_preferred_name = subtract_formal_names(removed_names, from: @settings.formal_names_by_preferred_name)
      @settings.less_common_formal_names_by_preferred_name = subtract_formal_names(removed_names, from: @settings.less_common_formal_names_by_preferred_name)
      @settings.added_formal_names_by_preferred_name = subtract_formal_names(removed_names, from: @settings.added_formal_names_by_preferred_name)
    end

    def replace_preferred_names(preferred_names_by_formal_name)
      @settings.formal_names_by_preferred_name = Vocabulary::PreferredNames.index_by_preferred_name(preferred_names_by_formal_name)
      @settings.less_common_formal_names_by_preferred_name = {}
      @settings.added_formal_names_by_preferred_name = {}
    end

    def weights
      @settings.weights
    end

    def weights=(weights)
      weights = PartAliases.resolve(weights)
      validate_keys!(weights, expected_keys: Settings::DEFAULT_WEIGHTS.keys)
      validate_finite_numbers!(weights.values)

      negative_weight_included = weights.values.any?(&:negative?)
      required_weights = weights.values_at(:last_name, :first_name)
      raise ArgumentError, "Weights cannot be negative, and :last_name and :first_name must be above 0" if negative_weight_included || !required_weights.all?(&:positive?)

      @settings.weights = weights.freeze
    end

    def thresholds
      @settings.thresholds
    end

    def thresholds=(thresholds)
      validate_keys!(thresholds, expected_keys: Settings::DEFAULT_THRESHOLDS.keys)
      validate_finite_numbers!(thresholds.values)

      possible, likely = thresholds.values_at(:possible, :likely)
      thresholds_ordered = possible.positive? && possible < likely && likely <= 1
      raise ArgumentError, "Expected 0 < :possible < :likely <= 1" unless thresholds_ordered

      @settings.thresholds = thresholds.dup.freeze
    end

    private

    def validate_format_name!(format_name)
      raise ArgumentError, "Expected a format name such as badge_name, got: #{format_name.inspect}" unless format_name.to_s.match?(FORMAT_NAME_REGEXP)
      return if Settings::DEFAULT_FORMATS.key?(format_name.to_sym)

      name_taken = PersonName.method_defined?(format_name) || PersonName.private_method_defined?(format_name) || NameFormatter::VALUE_NAMES.include?(format_name.to_sym)
      raise ArgumentError, "The format name is already used by PersonName: #{format_name}" if name_taken
    end

    def subtract_formal_names(removed_names, from:)
      formal_names_by_preferred_name = from

      formal_names_by_preferred_name.to_h do |preferred_name, formal_names|
        removed_formal_names = removed_names.fetch(preferred_name, [])
        [preferred_name, formal_names - removed_formal_names]
      end
    end

    def validate_keys!(values, expected_keys:)
      return if values.keys.sort == expected_keys.sort

      raise ArgumentError, "Expected the keys #{expected_keys.join(', ')}, got: #{values.keys.join(', ')}"
    end

    def validate_finite_numbers!(values)
      invalid_values = values.reject { |value| value.is_a?(Numeric) && value.finite? }
      raise ArgumentError, "Expected finite numbers, got: #{invalid_values.map(&:inspect).join(', ')}" unless invalid_values.empty?
    end

    def normalize_single_words(words)
      invalid_words = words.reject { |word| single_word?(word) }
      raise ArgumentError, "Expected single words, got: #{invalid_words.join(', ')}" unless invalid_words.empty?

      words.map { |word| TextNormalizer.call(word) }
    end

    def single_word?(word)
      return false unless word.is_a?(String) || word.is_a?(Symbol)

      text = TextNormalizer.call(word)
      text.match?(SINGLE_WORD_REGEXP)
    end

    def normalize_phrases(phrases, issue:)
      raise ArgumentError, "Unknown issue: #{issue}" unless Vocabulary::Issues::ISSUES_WITH_PHRASES.include?(issue)

      validate_phrases!(phrases)

      normalized_phrases = phrases.map do |phrase|
        text = TextNormalizer.call(phrase)
        Vocabulary::Issues.normalize_for_lookup(text)
      end

      normalized_phrases.reject(&:empty?).each(&:freeze)
    end

    def validate_phrases!(phrases)
      invalid_phrases = phrases.reject { |phrase| phrase.is_a?(String) || phrase.is_a?(Symbol) }
      raise ArgumentError, "Expected phrases as text, got: #{invalid_phrases.map(&:inspect).join(', ')}" unless invalid_phrases.empty?
    end
  end

  class << self
    attr_reader :configuration

    def configure
      settings = Settings.current.dup
      yield(Configuration.new(settings))
      apply_settings(settings)
    end

    def reset_configuration!
      apply_settings(Settings.new)
    end

    private

    def apply_settings(settings)
      Settings.current = settings.freeze
      @configuration = Configuration.new(settings).freeze
    end
  end

  reset_configuration!
end
