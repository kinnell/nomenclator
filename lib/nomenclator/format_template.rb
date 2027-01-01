# frozen_string_literal: true

require_relative "format_template/placeholder"
require_relative "format_template/text"
require_relative "format_template/list"
require_relative "format_template/text_parser"
require_relative "format_template/list_parser"

module Nomenclator
  module FormatTemplate
    class << self
      def parse(template)
        text_list = template.is_a?(Array) && template.all?(String)
        raise ArgumentError, "Expected a format as text or a list of texts, got: #{template.inspect}" unless template.is_a?(String) || text_list

        parsed_template = text_list ? ListParser.call(template) : TextParser.call(template)
        raise ArgumentError, "Expected a placeholder such as %{first_name} in the format: #{template}" if parsed_template.value_names.empty?

        parsed_template
      end
    end
  end

  private_constant :FormatTemplate
end
