# frozen_string_literal: true

module Nomenclator
  module Parts
    class LastName < Name
      private

      def uppercase?(word)
        return true if word.unmistakable_numeral?

        word.numeral? && word.single_case? && !leading?(word)
      end
    end
  end
end
