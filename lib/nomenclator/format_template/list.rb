# frozen_string_literal: true

module Nomenclator
  module FormatTemplate
    Piece = Data.define(:separator, :text)

    List = Data.define(:pieces) do
      def value_names
        pieces.flat_map { |piece| piece.text.value_names }.uniq
      end

      def value_included?(values)
        pieces.any? { |piece| piece.text.complete?(values) && piece.text.value_included?(values) }
      end

      def render(values)
        return +"" unless value_included?(values)

        output = +""
        separators = []
        value_printed = false

        pieces.each do |piece|
          text = piece.text
          separators.clear if text.fixed?
          separators << piece.separator
          next unless text.complete?(values)

          separator = value_printed ? select_separator(separators) : separators.first
          output << remove_repeated_period(separator, after: output) unless output.empty?
          output << text.render(values)

          value_printed ||= text.value_included?(values)
          separators.clear
        end

        output
      end

      private

      def select_separator(separators)
        separators.find { |separator| separator.match?(%r{[^[:space:]]}) } || separators.max_by(&:length)
      end

      def remove_repeated_period(separator, after:)
        after.end_with?(".") ? separator.delete_prefix(".") : separator
      end
    end
  end
end
