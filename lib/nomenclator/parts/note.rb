# frozen_string_literal: true

module Nomenclator
  module Parts
    class Note < Name
      private

      def word_capitalizer
        WordCapitalizers::LastName
      end

      def organization_name_included?
        return @organization_name_included if defined?(@organization_name_included)

        text = @words.map(&:text).join(" ")
        @organization_name_included = Extractors::PreferredName.organization_or_trust_included?(text)
      end
    end
  end
end
