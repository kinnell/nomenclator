# frozen_string_literal: true

module Nomenclator
  module Model
    module PersonNameCache
      def reload(*)
        @cached_person_names = nil
        super
      end

      private

      def fetch_person_name(attribute_name, column_values:)
        cached_column_values, person_name = @cached_person_names&.fetch(attribute_name, nil)
        return person_name if cached_column_values == column_values

        new_person_name = yield
        store_person_name(new_person_name, attribute_name: attribute_name, column_values: column_values)
      end

      def store_person_name(person_name, attribute_name:, column_values:)
        @cached_person_names = { **@cached_person_names.to_h, attribute_name => [column_values, person_name] }
        person_name
      end
    end

    private_constant :PersonNameCache
  end
end
