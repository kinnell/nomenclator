# frozen_string_literal: true

module Nomenclator
  module FormatTemplate
    Text = Data.define(:elements) do
      def value_names
        placeholders.flat_map(&:value_names).uniq
      end

      def render(values)
        texts = elements.map { |element| element.is_a?(Placeholder) ? element.render(values) : element }
        texts.join
      end

      def fixed?
        placeholders.empty?
      end

      def complete?(values)
        placeholders.none? { |placeholder| placeholder.missing?(values) }
      end

      def value_included?(values)
        placeholders.any? { |placeholder| placeholder.value_included?(values) }
      end

      private

      def placeholders
        elements.grep(Placeholder)
      end
    end
  end
end
