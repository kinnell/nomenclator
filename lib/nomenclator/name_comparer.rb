# frozen_string_literal: true

module Nomenclator
  class NameComparer
    HIGHEST_INEXACT_SCORE = 0.99
    MARGIN_BELOW_THRESHOLD = 0.01
    SCORE_PRECISION = 4
    UNCERTAIN_SPELLING_REASONS = %i[
      similar_last_name
      truncated_first_name
      truncated_last_name
    ].freeze

    NO_MATCH = Comparison.new(level: :none, score: 0.0)

    class << self
      def call(person_name1, person_name2)
        new(person_name1, person_name2).call
      end

      def match?(person_name1, person_name2, minimum_level:, minimum_score:)
        name_comparer = new(person_name1, person_name2)
        ruled_out = name_comparer.ruled_out_by_last_names?(minimum_level: minimum_level)
        comparison = ruled_out ? NO_MATCH : name_comparer.call

        comparison.qualifies?(minimum_level: minimum_level, minimum_score: minimum_score)
      end
    end

    def initialize(person_name1, person_name2)
      @person_names = [person_name1, person_name2]
      @weights = Settings.current.weights
      @thresholds = Settings.current.thresholds
    end

    def call
      return Comparison.new(level: :not_comparable, reasons: find_unmatchable_issues) unless @person_names.all?(&:matchable?)

      score = calculate_score

      Comparison.new({
        level: find_level_for(score),
        score: score,
        reasons: all_comparisons.filter_map(&:reason),
        part_scores: part_comparisons.transform_values(&:score),
      })
    end

    def ruled_out_by_last_names?(minimum_level:)
      return false unless @person_names.all?(&:matchable?)

      name1, name2 = unjoined_names
      return false if name1.last_name == name2.last_name

      if minimum_level == :possible
        PartComparer.compare_last_names(name1, name2).highest_level == :none
      else
        true
      end
    end

    private

    def find_unmatchable_issues
      issues = @person_names.flat_map(&:issues).uniq
      unmatchable_issues = issues.select { |issue| IssueDetector.unmatchable?([issue]) }
      unmatchable_issues.sort
    end

    ############################################################################
    ## Score and level
    ############################################################################

    def calculate_score
      return 1.0 if all_comparisons.all?(&:agreement?)
      return 0.0 if part_comparisons[:name_suffix] == PartComparer::NAME_SUFFIX_CONFLICT

      score = [calculate_weighted_average, highest_allowed_score].min
      score.round(SCORE_PRECISION)
    end

    def calculate_weighted_average
      total_weight = part_comparisons.keys.sum { |part_name| @weights.fetch(part_name) }

      weighted_score = part_comparisons.sum do |part_name, part_comparison|
        weight = @weights.fetch(part_name)
        weight * part_comparison.score
      end

      weighted_score / total_weight.to_f
    end

    def highest_allowed_score
      highest_levels = all_comparisons.map(&:highest_level)

      if highest_levels.include?(:none) || uncertain_spelling_with_another_difference?
        calculate_score_below(@thresholds.fetch(:possible), lowest_score: 0.0)
      elsif highest_levels.include?(:possible)
        calculate_score_below(@thresholds.fetch(:likely), lowest_score: @thresholds.fetch(:possible))
      else
        HIGHEST_INEXACT_SCORE
      end
    end

    def uncertain_spelling_with_another_difference?
      uncertain_spelling_included = all_comparisons.any? { |comparison| UNCERTAIN_SPELLING_REASONS.include?(comparison.reason) }
      return false unless uncertain_spelling_included

      difference_count = all_comparisons.count { |comparison| comparison.highest_level == :possible }
      difference_count > 1
    end

    def calculate_score_below(threshold, lowest_score:)
      score_with_margin = threshold - MARGIN_BELOW_THRESHOLD
      midpoint_score = (threshold + lowest_score) / 2.0

      [score_with_margin, midpoint_score].max
    end

    def find_level_for(score)
      if score >= 1.0
        :exact
      elsif score >= @thresholds.fetch(:likely)
        :likely
      elsif score >= @thresholds.fetch(:possible)
        :possible
      else
        :none
      end
    end

    ############################################################################
    ## Compared parts
    ############################################################################

    def all_comparisons
      @all_comparisons ||= begin
        title_comparison = PartComparer.compare_titles(*comparable_names)
        [*part_comparisons.values, title_comparison].compact
      end
    end

    def part_comparisons
      @part_comparisons ||= begin
        name1, name2 = comparable_names

        {
          last_name: PartComparer.compare_last_names(name1, name2),
          first_name: PartComparer.compare_first_names(name1, name2),
          middle_name: PartComparer.compare_middle_names(name1, name2),
          name_suffix: PartComparer.compare_suffixes(name1, name2),
        }.compact
      end
    end

    def comparable_names
      @comparable_names ||= begin
        name1, name2 = unjoined_names
        joined_name1 = name1.join_first_name_words_like(name2)
        joined_name2 = name2.join_first_name_words_like(name1)

        [joined_name1, joined_name2]
      end
    end

    def unjoined_names
      @unjoined_names ||= @person_names.map { |person_name| ComparableName.new(person_name) }
    end
  end

  private_constant :NameComparer
end
