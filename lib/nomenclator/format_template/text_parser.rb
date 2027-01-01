# frozen_string_literal: true

module Nomenclator
  module FormatTemplate
    class TextParser
      TOKEN_REGEXP = %r{%\{(?:"[^"]*"|[^{}"])*\}\.?|%\{[^{}]*\}|[^%]+|%}
      BRACE_REGEXP = %r{[{}]}
      VALUE_NAME_REGEXP = %r{[^{}"|[:space:]](?:[^{}"|]*[^{}"|[:space:]])?}
      SEPARATOR_REGEXP = %r{ *\|\| *}
      PLACEHOLDER_REGEXP = %r{\A%\{ *(?<value_names>#{VALUE_NAME_REGEXP}(?:#{SEPARATOR_REGEXP}#{VALUE_NAME_REGEXP})*)(?:#{SEPARATOR_REGEXP}"(?<fallback_text>[^"]+)")? *\}(?<period>\.?)\z}

      class << self
        def call(text)
          new(text).call
        end
      end

      def initialize(text)
        @text = text
        @tokens = text.scan(TOKEN_REGEXP)
      end

      def call
        elements = @tokens.map { |token| placeholder?(token) ? parse_placeholder(token) : token }
        raise ArgumentError, "Unmatched brace in the format: #{@text}" if incomplete_placeholder_included? || !braces_paired?

        Text.new(elements: elements.freeze)
      end

      private

      def placeholder?(token)
        token.start_with?("%{")
      end

      def parse_placeholder(token)
        placeholder_match = token.match(PLACEHOLDER_REGEXP)
        raise ArgumentError, "Invalid placeholder #{token.delete_suffix('.')} in the format: #{@text}" if placeholder_match.nil?

        value_names = placeholder_match[:value_names].split(SEPARATOR_REGEXP).map(&:to_sym)
        Placeholder.new(value_names: value_names, fallback_text: placeholder_match[:fallback_text], period: placeholder_match[:period])
      end

      def incomplete_placeholder_included?
        @tokens.each_cons(2).any? { |token, next_token| token == "%" && next_token.start_with?("{") }
      end

      def braces_paired?
        plain_tokens = @tokens.reject { |token| placeholder?(token) }
        unclosed_braces = 0

        plain_tokens.join.scan(BRACE_REGEXP) do |brace|
          unclosed_braces += brace == "{" ? 1 : -1
          return false if unclosed_braces.negative?
        end

        unclosed_braces.zero?
      end
    end
  end
end
