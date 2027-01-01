# frozen_string_literal: true

module Nomenclator
  module FormatTemplate
    class ListParser
      SEPARATOR_REGEXP = %r{\A[[:space:],.;:&/|·•\p{Pd}]*}

      class << self
        def call(texts)
          new(texts).call
        end
      end

      def initialize(texts)
        @texts = texts
      end

      def call
        first_text, *later_texts = join_separators_to_next_text
        first_piece = Piece.new(separator: "", text: TextParser.call(first_text.to_s))
        later_pieces = later_texts.map { |text| parse_piece(text) }

        List.new(pieces: [first_piece, *later_pieces].freeze)
      end

      private

      def join_separators_to_next_text
        groups = @texts.slice_when { |text, _next_text| !only_separator?(text) }
        groups.map(&:join)
      end

      def only_separator?(text)
        text[SEPARATOR_REGEXP] == text
      end

      def parse_piece(text)
        separator = text[SEPARATOR_REGEXP]
        Piece.new(separator: separator, text: TextParser.call(text.delete_prefix(separator)))
      end
    end
  end
end
