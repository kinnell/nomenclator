# frozen_string_literal: true

module Nomenclator
  module WordCapitalizers
    class LastName < Name
      class << self
        private

        def inner_capital_expected?(mac_name)
          super || Vocabulary::NameWords.last_name_with_mac_prefix?(mac_name)
        end
      end
    end
  end
end
