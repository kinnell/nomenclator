# frozen_string_literal: true

module Nomenclator
  module Parts
    module Normalizable
      def normalize(value)
        text = TextNormalizer.call(value)
        return nil if text.empty?

        name_text = NameText.new(text)
        name_text.organization_name_included? ? text : standardize(name_text)
      end

      private

      def standardize(name_text)
        NameCapitalizer.new(name_text, part_class: self).call
      end
    end
  end
end
