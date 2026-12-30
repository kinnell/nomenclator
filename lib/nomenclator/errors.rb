# frozen_string_literal: true

module Nomenclator
  class Error < StandardError; end

  class InvalidNameError < Error
    attr_reader :issues

    def initialize(issues)
      @issues = issues
      super("Name is invalid: #{issues.join(', ')}")
    end
  end
end
