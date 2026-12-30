# frozen_string_literal: true

module Nomenclator
  class Comparison
    LEVELS = %i[
      none
      possible
      likely
      exact
    ].freeze

    MINIMUM_LEVELS = LEVELS.drop(1).freeze
    DEFAULT_MINIMUM_LEVEL = :likely

    attr_reader :level
    attr_reader :score
    attr_reader :reasons
    attr_reader :part_scores

    def initialize(args = {})
      @level = args.fetch(:level)
      @score = args[:score]
      @reasons = args.fetch(:reasons, []).freeze
      @part_scores = args.fetch(:part_scores, {}).freeze

      freeze
    end

    def qualifies?(minimum_level: nil, minimum_score: nil)
      minimum_level = DEFAULT_MINIMUM_LEVEL if minimum_level.nil?
      validate_minimum_level!(minimum_level)
      validate_minimum_score!(minimum_score) unless minimum_score.nil?

      comparable? && reaches_level?(minimum_level) && reaches_score?(minimum_score)
    end

    def comparable?
      @level != :not_comparable
    end

    def ==(other)
      other.is_a?(Comparison) && to_h == other.to_h
    end

    alias_method :eql?, :==

    def hash
      [self.class, to_h].hash
    end

    def to_h
      {
        level: @level,
        score: @score,
        reasons: @reasons,
        part_scores: @part_scores,
      }
    end

    private

    def reaches_level?(minimum_level)
      LEVELS.index(@level) >= LEVELS.index(minimum_level)
    end

    def reaches_score?(minimum_score)
      minimum_score.nil? || @score >= minimum_score
    end

    def validate_minimum_level!(minimum_level)
      return if MINIMUM_LEVELS.include?(minimum_level)

      expected_levels = MINIMUM_LEVELS.map(&:inspect).join(", ")
      raise ArgumentError, "Expected :minimum_level to be one of #{expected_levels}, got: #{minimum_level.inspect}"
    end

    def validate_minimum_score!(minimum_score)
      return if minimum_score.is_a?(Numeric) && minimum_score.between?(0, 1)

      raise ArgumentError, "Expected :minimum_score to be a number from 0 to 1, got: #{minimum_score.inspect}"
    end
  end
end
