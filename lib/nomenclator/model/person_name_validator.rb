# frozen_string_literal: true

module Nomenclator
  module Model
    class PersonNameValidator < IssueValidator
      ISSUES = IssueDetector::ISSUES

      private

      def find_issues(_attribute, value)
        return [] if value.nil?

        person_name = value.is_a?(PersonName) ? value : Nomenclator.parse_text(value)
        person_name.issues
      end
    end
  end
end
