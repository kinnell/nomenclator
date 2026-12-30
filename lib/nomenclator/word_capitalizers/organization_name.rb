# frozen_string_literal: true

module Nomenclator
  module WordCapitalizers
    class OrganizationName < LastName
      class << self
        private

        def repair_stray_capitals(word)
          word
        end
      end
    end
  end
end
