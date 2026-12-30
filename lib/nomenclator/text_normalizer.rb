# frozen_string_literal: true

module Nomenclator
  module TextNormalizer
    NORMALIZED_TEXT_REGEXP = %r{\A["-:<->@-Z^_a-z|~À-ſ]+(?: ["-:<->@-Z^_a-z|~À-ſ]+)*\z}
    INVISIBLE_CHARACTERS = "\\u00AD\\u200B\\u200E\\u200F\\u202A-\\u202E\\u2060\\u2066-\\u2069\\uFEFF"
    INVISIBLE_JOINER_CHARACTERS = "\\u200C\\u200D"
    INVISIBLE_CHARACTERS_REGEXP = %r{[#{INVISIBLE_CHARACTERS}]|(?<=\p{Latin}|[[:space:]])[#{INVISIBLE_JOINER_CHARACTERS}]+}
    COMPATIBILITY_CHARACTERS_REGEXP = %r{[\u2160-\u217F\uFB00-\uFB06]}
    APOSTROPHE_VARIANTS_REGEXP = %r{[\u0060\u00B4\u2018\u2019\u201B\u2032\uFF07]}
    DOUBLE_QUOTE_VARIANTS_REGEXP = %r{[\u00AB\u00BB\u201C-\u201F\u2033\u2039\u203A\uFF02]}
    HYPHEN_VARIANTS_REGEXP = %r{[\u2010-\u2015\u2212\uFE58\uFE63\uFF0D]}
    HYPHEN_CHARACTERS = "\\-#{HYPHEN_VARIANTS_REGEXP.source}".freeze
    APOSTROPHE_CHARACTERS = "'#{APOSTROPHE_VARIANTS_REGEXP.source}".freeze
    COMMA_VARIANTS_REGEXP = %r{[\u060C\u3001\uFE50\uFF0C]}
    GREEK_QUESTION_MARK = "\\u037E"
    STRAY_PUNCTUATION_REGEXP = %r{[;!?¡¿…\\\[\]{}]}
    WHITESPACE_REGEXP = %r{(?:[[:space:]]|\p{Cc})+}
    NON_WORD_CHARACTERS_REGEXP = %r{[^\p{L}\p{M}\p{N}]}
    DIACRITICS_REGEXP = %r{(?<=\p{Latin})\p{Mn}+}
    COMMON_LATIN_TEXT_REGEXP = %r{\A[\p{ASCII}À-ſ]*\z}

    ACCENTED_LETTERS_BY_LETTER = {
      "A" => "ÀÁÂÃÄÅĀĂĄ",
      "C" => "ÇĆĈĊČ",
      "D" => "Ď",
      "E" => "ÈÉÊËĒĔĖĘĚ",
      "G" => "ĜĞĠĢ",
      "H" => "Ĥ",
      "I" => "ÌÍÎÏĨĪĬĮİ",
      "J" => "Ĵ",
      "K" => "Ķ",
      "L" => "ĹĻĽ",
      "N" => "ÑŃŅŇ",
      "O" => "ÒÓÔÕÖŌŎŐ",
      "R" => "ŔŖŘ",
      "S" => "ŚŜŞŠ",
      "T" => "ŢŤ",
      "U" => "ÙÚÛÜŨŪŬŮŰŲ",
      "W" => "Ŵ",
      "Y" => "ÝŶŸ",
      "Z" => "ŹŻŽ",
      "a" => "àáâãäåāăą",
      "c" => "çćĉċč",
      "d" => "ď",
      "e" => "èéêëēĕėęě",
      "g" => "ĝğġģ",
      "h" => "ĥ",
      "i" => "ìíîïĩīĭį",
      "j" => "ĵ",
      "k" => "ķ",
      "l" => "ĺļľ",
      "n" => "ñńņň",
      "o" => "òóôõöōŏő",
      "r" => "ŕŗř",
      "s" => "śŝşš",
      "t" => "ţť",
      "u" => "ùúûüũūŭůűų",
      "w" => "ŵ",
      "y" => "ýÿŷ",
      "z" => "źżž",
    }.freeze

    LETTERS_BY_ACCENTED_LETTER = ACCENTED_LETTERS_BY_LETTER.each_with_object({}) do |(letter, accented_letters), letters|
      accented_letters.each_char { |accented_letter| letters[accented_letter] = letter }
    end.freeze

    ACCENTED_LETTERS_REGEXP = %r{[#{LETTERS_BY_ACCENTED_LETTER.keys.join}]}

    ASCII_REPLACEMENTS = {
      "Æ" => "Ae",
      "æ" => "ae",
      "Ə" => "A",
      "ə" => "a",
      "Ɓ" => "B",
      "ɓ" => "b",
      "Ð" => "D",
      "ð" => "d",
      "Đ" => "D",
      "đ" => "d",
      "Ɖ" => "D",
      "ɖ" => "d",
      "Ɗ" => "D",
      "ɗ" => "d",
      "Ɛ" => "E",
      "ɛ" => "e",
      "Ɣ" => "G",
      "ɣ" => "g",
      "Ħ" => "H",
      "ħ" => "h",
      "ı" => "i",
      "Ĳ" => "IJ",
      "ĳ" => "ij",
      "Ƙ" => "K",
      "ƙ" => "k",
      "Ł" => "L",
      "ł" => "l",
      "Ŋ" => "N",
      "ŋ" => "n",
      "Ɔ" => "O",
      "ɔ" => "o",
      "Ø" => "O",
      "ø" => "o",
      "Œ" => "Oe",
      "œ" => "oe",
      "ẞ" => "SS",
      "ß" => "ss",
      "Ŧ" => "T",
      "ŧ" => "t",
      "Þ" => "Th",
      "þ" => "th",
      "Ƴ" => "Y",
      "ƴ" => "y",
      "ʻ" => "'",
      "ʼ" => "'",
    }.freeze

    ASCII_REPLACEMENTS_REGEXP = Regexp.union(ASCII_REPLACEMENTS.keys)

    UTF8_CANDIDATE_ENCODINGS = [
      Encoding::UTF_8,
      Encoding::US_ASCII,
      Encoding::BINARY,
    ].freeze

    class << self
      def call(input)
        text = input.to_s
        return +"" if text.empty?

        text = convert_to_utf8(text)
        return String.new(text) if text.match?(NORMALIZED_TEXT_REGEXP)

        text = compose_characters(text)
        text = text.gsub(INVISIBLE_CHARACTERS_REGEXP, "")
        text = standardize_punctuation(text)
        text.gsub(WHITESPACE_REGEXP, " ").strip
      end

      def normalize_for_comparison(text)
        ascii_text = convert_to_ascii(text)
        lowercase_text = ascii_text.downcase(:fold)
        return lowercase_text.delete("^a-z0-9") if lowercase_text.ascii_only?

        lowercase_text.gsub(NON_WORD_CHARACTERS_REGEXP, "")
      end

      def convert_to_ascii(text)
        return text if text.ascii_only?

        text_without_diacritics = remove_diacritics(text)
        text_without_diacritics.gsub(ASCII_REPLACEMENTS_REGEXP, ASCII_REPLACEMENTS)
      end

      def remove_diacritics(text)
        return text if text.ascii_only?
        return text.gsub(ACCENTED_LETTERS_REGEXP, LETTERS_BY_ACCENTED_LETTER) if text.match?(COMMON_LATIN_TEXT_REGEXP)

        decomposed_text = text.unicode_normalize(:nfd)
        text_without_diacritics = decomposed_text.gsub(DIACRITICS_REGEXP, "")
        text_without_diacritics.unicode_normalize(:nfc)
      end

      def convert_to_utf8(text)
        return decode_bytes(text) if UTF8_CANDIDATE_ENCODINGS.include?(text.encoding)

        text.encode(Encoding::UTF_8, invalid: :replace, undef: :replace, replace: "")
      rescue EncodingError
        decode_bytes(text)
      end

      private

      def compose_characters(text)
        composed_text = text.unicode_normalize(:nfc)
        composed_text.gsub(COMPATIBILITY_CHARACTERS_REGEXP) { |character| character.unicode_normalize(:nfkc) }
      end

      def standardize_punctuation(text)
        text
          .gsub(APOSTROPHE_VARIANTS_REGEXP, "'")
          .gsub(DOUBLE_QUOTE_VARIANTS_REGEXP, '"')
          .gsub(HYPHEN_VARIANTS_REGEXP, "-")
          .gsub(COMMA_VARIANTS_REGEXP, ",")
          .gsub(STRAY_PUNCTUATION_REGEXP, " ")
      end

      def decode_bytes(text)
        utf8_text = text.dup.force_encoding(Encoding::UTF_8)
        return utf8_text if utf8_text.valid_encoding?

        text_without_invalid_bytes = utf8_text.scrub("")
        return text_without_invalid_bytes unless text_without_invalid_bytes.ascii_only?

        windows_text = text.dup.force_encoding(Encoding::Windows_1252)
        windows_text.encode(Encoding::UTF_8, invalid: :replace, undef: :replace, replace: "")
      end
    end
  end

  private_constant :TextNormalizer
end
