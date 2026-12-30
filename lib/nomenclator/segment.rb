# frozen_string_literal: true

module Nomenclator
  class Segment < WordSequence
    def without(removed_words)
      removed_words.empty? ? self : Segment.new(@words - removed_words)
    end
  end

  private_constant :Segment
end
