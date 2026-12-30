# frozen_string_literal: true

require_relative "parts/capitalizable"
require_relative "parts/normalizable"
require_relative "parts/base"
require_relative "parts/titles"
require_relative "parts/name_suffix"
require_relative "parts/credentials"
require_relative "parts/name"
require_relative "parts/first_name"
require_relative "parts/preferred_name"
require_relative "parts/middle_name"
require_relative "parts/last_name"
require_relative "parts/note"
require_relative "parts/full_name"

module Nomenclator
  module Parts
    PART_CLASSES_BY_NAME = {
      full_name: FullName,
      first_name: FirstName,
      preferred_name: PreferredName,
      middle_name: MiddleName,
      last_name: LastName,
      name_suffix: NameSuffix,
    }.freeze

    class << self
      def class_for(part_name)
        resolved_part_name = PersonName::PART_ALIASES.fetch(part_name, part_name)

        PART_CLASSES_BY_NAME.fetch(resolved_part_name) do
          raise ArgumentError, "Unknown name part: #{part_name.inspect}"
        end
      end
    end
  end

  private_constant :Parts

  FullName = Parts::FullName
  FirstName = Parts::FirstName
  PreferredName = Parts::PreferredName
  MiddleName = Parts::MiddleName
  LastName = Parts::LastName
  NameSuffix = Parts::NameSuffix
end
