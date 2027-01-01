# frozen_string_literal: true

module Nomenclator
  module FormatTemplate
    Placeholder = Data.define(:value_names, :fallback_text, :period) do
      def render(values)
        text = find_text(values).to_s
        text.end_with?(".") ? text : "#{text}#{period}"
      end

      def missing?(values)
        find_text(values).nil?
      end

      def value_included?(values)
        present_name = find_present_name(values)
        !present_name.nil? && values.value_included_in?(present_name)
      end

      private

      def find_text(values)
        present_name = find_present_name(values)
        present_name ? values.text_for(present_name) : fallback_text
      end

      def find_present_name(values)
        value_names.find { |value_name| values.text_for(value_name) }
      end
    end
  end
end
