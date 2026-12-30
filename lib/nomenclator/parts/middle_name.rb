# frozen_string_literal: true

module Nomenclator
  module Parts
    class MiddleName < Name
      private

      def leading?(_word)
        false
      end
    end
  end
end
