# frozen_string_literal: true

module Nomenclator
  module Model
    class IssueValidator < ActiveModel::EachValidator
      def check_validity!
        unknown_issues = also_rejected_issues - self.class::ISSUES
        raise ArgumentError, "Unknown issues: #{unknown_issues.join(', ')}. Expected any of: #{self.class::ISSUES.join(', ')}" if unknown_issues.any?
      end

      def validate_each(record, attribute, value)
        rejected_issues = IssueDetector::REJECTABLE_ISSUES | also_rejected_issues
        issues = find_issues(attribute, value) & rejected_issues
        error_options = options.except(:also_reject, :as)

        issues.each { |issue| record.errors.add(attribute, issue, **error_options) }
      end

      private

      def also_rejected_issues
        Array(options[:also_reject])
      end
    end

    private_constant :IssueValidator
  end
end
