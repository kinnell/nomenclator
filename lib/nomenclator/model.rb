# frozen_string_literal: true

require "active_model"

require_relative "model/person_name_cache"
require_relative "model/issue_validator"
require_relative "model/person_name_validator"
require_relative "model/name_part_validator"

module Nomenclator
  module Model
    LOCALE_FILE_PATH = File.expand_path("locales/en.yml", __dir__).freeze

    private_constant :LOCALE_FILE_PATH

    module ClassMethods
      def nomenclates(attribute_name, mapping: CompositionBuilder::DEFAULT_OPTIONS.fetch(:mapping), allow_nil: true)
        raise ArgumentError, "Expected an Active Record class, because nomenclates uses composed_of, got: #{self}" unless respond_to?(:composed_of)

        parts_by_column = ColumnMapping.reverse(mapping)
        options = Nomenclator.composition_options(mapping: parts_by_column, allow_nil: allow_nil)
        composed_of attribute_name.to_sym, options

        include PersonNameCache

        define_person_name_reader(attribute_name.to_s, options)
        define_person_name_writer(attribute_name.to_s, options)
      end

      private

      def define_person_name_reader(attribute_name, options)
        columns = options.fetch(:mapping).keys
        constructor, allow_nil = options.values_at(:constructor, :allow_nil)

        remove_method attribute_name

        define_method(attribute_name) do
          column_values = columns.map { |column| read_attribute(column).dup }

          fetch_person_name(attribute_name, column_values: column_values) do
            constructor.call(*column_values) unless allow_nil && column_values.all?(&:nil?)
          end
        end
      end

      def define_person_name_writer(attribute_name, options)
        part_names = options.fetch(:mapping).values
        converter = options.fetch(:converter)
        composed_writer = instance_method("#{attribute_name}=")

        remove_method "#{attribute_name}="

        define_method("#{attribute_name}=") do |value|
          person_name = value.nil? ? nil : converter.call(value)
          composed_writer.bind_call(self, person_name)

          column_values = part_names.map { |part_name| person_name&.public_send(part_name) }
          store_person_name(person_name, attribute_name: attribute_name, column_values: column_values)
        end
      end
    end

    class << self
      def included(base)
        super
        base.extend(ClassMethods)
      end
    end

    I18n.load_path = [LOCALE_FILE_PATH, *I18n.load_path]
  end
end
