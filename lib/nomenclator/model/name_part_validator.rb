# frozen_string_literal: true

module Nomenclator
  module Model
    class NamePartValidator < IssueValidator
      ISSUES = (IssueDetector::ISSUES - [:incomplete_name]).freeze

      def check_validity!
        super

        part_names = attributes.map { |attribute| find_part_name(attribute) }
        unknown_part_names = part_names - PersonName::TEXT_PART_NAMES
        raise ArgumentError, "Unknown name parts: #{unknown_part_names.join(', ')}. Use :as to name the part" if unknown_part_names.any?
      end

      private

      def find_issues(attribute, value)
        part_name = find_part_name(attribute)
        IssueDetector.find_part_issues(value, as: part_name)
      end

      def find_part_name(attribute)
        name = options.fetch(:as, attribute).to_sym
        PersonName::PART_ALIASES.fetch(name, name)
      end
    end
  end
end
