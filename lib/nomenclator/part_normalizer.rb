# frozen_string_literal: true

module Nomenclator
  PartNormalizer = Data.define(:part_class) do
    def call(value)
      part_class.normalize(value)
    end
  end

  private_constant :PartNormalizer
end
