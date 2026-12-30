# frozen_string_literal: true

module Nomenclator
  PartComparison = Data.define(:score, :reason, :highest_level) do
    def initialize(score:, reason: nil, highest_level: :exact)
      super
    end

    def agreement?
      reason.nil?
    end
  end

  private_constant :PartComparison
end
