# frozen_string_literal: true

require "yaml"

module Nomenclator
  module DataFile
    DATA_DIRECTORY = File.expand_path("data", __dir__).freeze

    class << self
      def load(name)
        file_path = File.join(DATA_DIRECTORY, "#{name}.yml")
        YAML.safe_load_file(file_path, freeze: true)
      end
    end
  end

  private_constant :DataFile
end
