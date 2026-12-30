# frozen_string_literal: true

module Nomenclator
  module Extractors
    class PreferredName
      PARENTHESES_REGEXP = %r{\(([^()]*)\)}

      DOUBLE_QUOTES_REGEXP = %r{"([^"]*)"}
      SINGLE_QUOTES_REGEXP = %r{(?<=\A|[ ,])'([^']+)'(?=[ ,]|\z)}
      ANY_ENCLOSING_CHARACTER_REGEXP = %r{["'()]}
      UNCLOSED_PARENTHESIS_REGEXP = %r{\([^()]*\z}
      LEFTOVER_ENCLOSING_CHARACTERS_REGEXP = %r{["()]}
      ENCLOSING_CHARACTERS_REGEXP = %r{\A[ "'(]+|[ "')]+\z}

      NOTES_REGEXP = %r{\A(?:born|confidential|dcd|dcsd|dec|dec'd|decd|deceased|died|dnc|dni|dnr|do not|dob|dod|dup|duplicate|estate|ex|expired|female|formerly|hoh|hospice|inactive|interpreter|late|legal|maiden|male|married|minor|mrn|nee|née|nmi|nmn|none|poa|power of attorney|resident|ret|retired|significant other|single|spanish|the late|transgender|triplet|twin|unknown|veteran|vip)\b}i
      OTHER_NAME_REGEXP = %r{\A(?:[afn]\.?k\.?a|[afn]/k/a)\b}i
      PRONOUNS_REGEXP = %r{\A(?:he|she|they)/}i
      RELATIONSHIPS_REGEXP = %r{\A(?:(?:ex|step)[- ]?)?(?:aunt|brother|caregiver|child|cousin|dad|daughter|father|fiance|fiancé|fiancee|fiancée|friend|(?:grand|great[- ]?grand)(?:child|daughter|father|mother|parent|son)|guardian|husband|mom|mother|neighbor|nephew|niece|parent|partner|sister|son|spouse|uncle|widow|widower|wife)\b}i
      TRUST_REGEXP = %r{\btrust\b}i
      DATE_OF_DEATH_REGEXP = %r{\Ad\.? ?[[:digit:]]}i

      NOTE_REGEXPS = [
        DATE_OF_DEATH_REGEXP,
        NOTES_REGEXP,
        OTHER_NAME_REGEXP,
        PRONOUNS_REGEXP,
        RELATIONSHIPS_REGEXP,
      ].freeze

      EnclosedText = Data.define(:text, :byte_range)

      attr_reader :preferred_name
      attr_reader :preferred_name_byte_range
      attr_reader :text_without_preferred_name

      class << self
        def remove_organizations(text)
          enclosed_text_regexps = [PARENTHESES_REGEXP, DOUBLE_QUOTES_REGEXP, SINGLE_QUOTES_REGEXP, UNCLOSED_PARENTHESIS_REGEXP]

          enclosed_text_regexps.reduce(text) do |current_text, regexp|
            current_text.gsub(regexp) do |enclosed_text|
              organization_or_trust_included?(enclosed_text) ? " " : enclosed_text
            end
          end
        end

        def organization_or_trust_included?(text)
          text.match?(TRUST_REGEXP) || Settings.current.phrase_index.organization_name_included?(text)
        end
      end

      def initialize(text)
        @text_without_preferred_name = text
        @enclosed_texts_by_style = []
        return unless text.match?(ANY_ENCLOSING_CHARACTER_REGEXP)

        text_without_parentheses, parenthesized_texts = extract_enclosed_texts(text, PARENTHESES_REGEXP)
        text_without_double_quotes, double_quoted_texts = extract_enclosed_texts(text_without_parentheses, DOUBLE_QUOTES_REGEXP)
        remaining_text, single_quoted_texts = extract_enclosed_texts(text_without_double_quotes, SINGLE_QUOTES_REGEXP)
        @enclosed_texts_by_style = [parenthesized_texts, double_quoted_texts, single_quoted_texts]

        enclosed_preferred_name = find_preferred_name(double_quoted_texts) || find_preferred_name(single_quoted_texts) || find_preferred_name(parenthesized_texts)
        @preferred_name = enclosed_preferred_name&.text
        @preferred_name_byte_range = enclosed_preferred_name&.byte_range

        text_without_unclosed_parenthesis = remaining_text.sub(UNCLOSED_PARENTHESIS_REGEXP) { |unclosed_text| build_blank_text(unclosed_text) }
        @text_without_preferred_name = text_without_unclosed_parenthesis.gsub(LEFTOVER_ENCLOSING_CHARACTERS_REGEXP, " ")
      end

      def enclosed_byte_range_for(byte_position)
        byte_ranges = @enclosed_texts_by_style.filter_map do |enclosed_texts|
          enclosed_texts.bsearch { |enclosed_text| enclosed_text.byte_range.end > byte_position }&.byte_range
        end

        byte_ranges.find { |byte_range| byte_range.cover?(byte_position) }
      end

      private

      def extract_enclosed_texts(text, regexp)
        enclosed_texts = []

        remaining_text = text.gsub(regexp) do |text_with_enclosing_characters|
          match = Regexp.last_match
          enclosed_text = remove_enclosing_characters(match[1])
          next text_with_enclosing_characters.gsub(ANY_ENCLOSING_CHARACTER_REGEXP, " ") if Vocabulary::Suffixes.unmistakable?(enclosed_text)

          start_offset, end_offset = match.byteoffset(0)
          enclosed_texts << EnclosedText.new(text: enclosed_text, byte_range: start_offset...end_offset)

          build_blank_text(text_with_enclosing_characters)
        end

        [remaining_text, enclosed_texts]
      end

      def build_blank_text(text)
        " " * text.bytesize
      end

      def remove_enclosing_characters(text)
        text.gsub(ENCLOSING_CHARACTERS_REGEXP, "")
      end

      def find_preferred_name(enclosed_texts)
        enclosed_texts.find do |enclosed_text|
          text = enclosed_text.text
          !IssueDetector.blank?(text) && !note?(text)
        end
      end

      def note?(text)
        return true if Vocabulary::Initials.single?(text) || self.class.organization_or_trust_included?(text)

        NOTE_REGEXPS.any? { |regexp| text.match?(regexp) }
      end
    end
  end
end
