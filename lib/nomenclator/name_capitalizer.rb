# frozen_string_literal: true

module Nomenclator
  class NameCapitalizer
    def initialize(name_text, part_class:)
      @name_text = name_text
      @part_class = part_class
    end

    def call
      part = @part_class.new(@name_text.words, name_text: @name_text)

      @name_text.replace_words(part.capitalize_words)
    end
  end

  private_constant :NameCapitalizer
end
