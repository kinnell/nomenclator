# frozen_string_literal: true

module Nomenclator
  module Parts
    class FullName < Base
      extend Capitalizable
      extend Normalizable

      def capitalize_words
        parts.each_with_object({}) { |part, capitalized_words| capitalized_words.merge!(part.capitalize_words) }
      end

      private

      def parts
        return [LastName.new(@words, name_text: @name_text)] if @name_text.organization_name_included?

        name_reader = NameReader.new(@name_text)

        [
          build_part(Titles, name_reader.title_words),
          build_part(FirstName, name_reader.first_name_words),
          build_part(LastName, name_reader.last_name_words),
          build_part(NameSuffix, name_reader.suffix_words),
          build_part(Credentials, name_reader.credential_words),
          build_part(PreferredName, @name_text.preferred_name_words),
          *@name_text.words_by_note.map { |note_words| build_part(Note, note_words) },
        ]
      end

      def build_part(part_class, words)
        written_words = words.flat_map(&:pieces).reject(&:symbols_only?)
        part_class.new(written_words, name_text: @name_text)
      end
    end
  end
end
