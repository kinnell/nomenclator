# frozen_string_literal: true

module Nomenclator
  class Settings
    DEFAULT_WEIGHTS = {
      last_name: 0.45,
      first_name: 0.40,
      middle_name: 0.10,
      name_suffix: 0.05,
    }.freeze

    DEFAULT_THRESHOLDS = {
      likely: 0.85,
      possible: 0.75,
    }.freeze

    DEFAULT_FALLBACK_TITLE = "Mx."
    DEFAULT_FORMATS = DataFile.load("formats").to_h { |format_name, template| [format_name.to_sym, FormatTemplate.parse(template)] }.freeze

    attr_reader :titles
    attr_reader :suffixes
    attr_reader :credentials
    attr_reader :particles
    attr_reader :removed_titles
    attr_reader :removed_suffixes
    attr_reader :removed_credentials
    attr_reader :removed_particles
    attr_reader :added_phrases
    attr_reader :removed_phrases
    attr_reader :phrase_index
    attr_reader :formal_names
    attr_accessor :formal_names_by_preferred_name
    attr_accessor :less_common_formal_names_by_preferred_name
    attr_accessor :added_formal_names_by_preferred_name
    attr_accessor :weights
    attr_accessor :thresholds
    attr_accessor :formats
    attr_accessor :fallback_title
    attr_accessor :filter_inspection

    class << self
      attr_accessor :current
    end

    def initialize
      @titles = {}
      @suffixes = {}
      @credentials = {}
      @particles = Set.new
      @removed_titles = Set.new
      @removed_suffixes = Set.new
      @removed_credentials = Set.new
      @removed_particles = Set.new
      @added_phrases = {}
      @removed_phrases = {}
      @formal_names_by_preferred_name = Vocabulary::PreferredNames::DEFAULT_FORMAL_NAMES_BY_PREFERRED_NAME
      @less_common_formal_names_by_preferred_name = Vocabulary::PreferredNames::DEFAULT_LESS_COMMON_FORMAL_NAMES_BY_PREFERRED_NAME
      @added_formal_names_by_preferred_name = {}
      @weights = DEFAULT_WEIGHTS
      @thresholds = DEFAULT_THRESHOLDS
      @formats = DEFAULT_FORMATS
      @fallback_title = DEFAULT_FALLBACK_TITLE
      @filter_inspection = false
    end

    def initialize_copy(original)
      super
      @titles = @titles.dup
      @suffixes = @suffixes.dup
      @credentials = @credentials.dup
      @particles = @particles.dup
      @removed_titles = @removed_titles.dup
      @removed_suffixes = @removed_suffixes.dup
      @removed_credentials = @removed_credentials.dup
      @removed_particles = @removed_particles.dup
      @added_phrases = @added_phrases.dup
      @removed_phrases = @removed_phrases.dup
    end

    def freeze
      [@titles, @suffixes, @credentials, @particles].each(&:freeze)
      [@removed_titles, @removed_suffixes, @removed_credentials, @removed_particles].each(&:freeze)

      indexed_lists = [
        @added_phrases,
        @removed_phrases,
        @formal_names_by_preferred_name,
        @less_common_formal_names_by_preferred_name,
        @added_formal_names_by_preferred_name,
      ]

      indexed_lists.each do |lists_by_key|
        lists_by_key.each_value(&:freeze)
        lists_by_key.freeze
      end

      @phrase_index = PhraseIndex.new(added_phrases: @added_phrases, removed_phrases: @removed_phrases)
      @formal_names = Set.new([*@formal_names_by_preferred_name.values, *@added_formal_names_by_preferred_name.values].flatten).freeze

      super
    end

    def added_phrases_for(issue)
      @added_phrases.fetch(issue, [])
    end

    def removed_phrases_for(issue)
      @removed_phrases.fetch(issue, [])
    end
  end

  private_constant :Settings
end
