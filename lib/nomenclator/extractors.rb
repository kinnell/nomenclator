# frozen_string_literal: true

require_relative "extractors/preferred_name"
require_relative "extractors/base"
require_relative "extractors/titles"
require_relative "extractors/suffixes"
require_relative "extractors/credentials"
require_relative "extractors/last_name"

module Nomenclator
  private_constant :Extractors
end
