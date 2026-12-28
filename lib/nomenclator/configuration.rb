# frozen_string_literal: true

module Nomenclator
  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end

    def reset_configuration!
      @configuration = Configuration.new
    end
  end

  class Configuration # rubocop:disable Lint/EmptyClass
  end
end
