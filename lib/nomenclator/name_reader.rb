# frozen_string_literal: true

module Nomenclator
  class NameReader
    def initialize(name_text)
      @name_text = name_text
    end

    def title_words
      title_extractor.words
    end

    def first_name_words
      @first_name_words ||= last_name_extractor.remaining_segments.flat_map(&:words)
    end

    def last_name_words
      last_name_extractor.words
    end

    def suffix_words
      suffix_extractor.words
    end

    def credential_words
      credential_extractor.words
    end

    private

    def credential_extractor
      @credential_extractor ||= Extractors::Credentials.new(@name_text.segments)
    end

    def suffix_extractor
      @suffix_extractor ||= Extractors::Suffixes.new(credential_extractor.remaining_segments)
    end

    def title_extractor
      @title_extractor ||= Extractors::Titles.new(suffix_extractor.remaining_segments)
    end

    def last_name_extractor
      @last_name_extractor ||= Extractors::LastName.new(title_extractor.remaining_segments, name_text: @name_text)
    end
  end

  private_constant :NameReader
end
