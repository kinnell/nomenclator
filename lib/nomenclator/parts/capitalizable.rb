# frozen_string_literal: true

module Nomenclator
  module Parts
    module Capitalizable
      def capitalize(text)
        return nil if text.nil?

        written_text = TextNormalizer.convert_to_utf8(text.to_s)
        name_text = NameText.new(TextNormalizer.call(written_text), written_text: written_text)

        NameCapitalizer.new(name_text, part_class: self).call
      end
    end
  end
end
