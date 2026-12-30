# frozen_string_literal: true

module Nomenclator
  class NameText
    SEPARATOR_CHARACTERS = ' ,()"'
    WORD_REGEXP = %r{[#{TextNormalizer::INVISIBLE_JOINER_CHARACTERS}]*[^#{SEPARATOR_CHARACTERS}#{TextNormalizer::INVISIBLE_JOINER_CHARACTERS}][^#{SEPARATOR_CHARACTERS}]*}
    WORD_WITH_ENCLOSING_CHARACTERS_REGEXP = %r{[^ ,]+}

    WRITTEN_SEPARATOR_CHARACTERS = [
      "\\p{Z}\\p{Cc}()\",",
      TextNormalizer::DOUBLE_QUOTE_VARIANTS_REGEXP.source,
      TextNormalizer::COMMA_VARIANTS_REGEXP.source,
      TextNormalizer::STRAY_PUNCTUATION_REGEXP.source,
      TextNormalizer::GREEK_QUESTION_MARK,
    ].join.freeze

    INVISIBLE_CHARACTERS = "#{TextNormalizer::INVISIBLE_CHARACTERS}#{TextNormalizer::INVISIBLE_JOINER_CHARACTERS}".freeze
    WRITTEN_WORD_REGEXP = %r{[#{INVISIBLE_CHARACTERS}]*[^#{WRITTEN_SEPARATOR_CHARACTERS}#{INVISIBLE_CHARACTERS}][^#{WRITTEN_SEPARATOR_CHARACTERS}]*}

    SPACE_INSIDE_PHD_REGEXP = %r{(?<=\b[Pp][Hh]\.) (?=[Dd]\b)}
    SPACE_BESIDE_SLASH_REGEXP = %r{(?<=\p{L}{2}) (?=/ ?\p{L}{2})|(?<=\p{L}{2}/|\p{L}{2} /) (?=\p{L}{2})}
    SPACE_INSIDE_WORD_REGEXP = Regexp.union(SPACE_INSIDE_PHD_REGEXP, SPACE_BESIDE_SLASH_REGEXP)

    Token = Data.define(:word, :byte_range, :enclosed)

    attr_reader :text

    def initialize(text, written_text: text, enclosed_text_kept: false)
      @text = text
      @written_text = written_text
      @enclosed_text_kept = enclosed_text_kept
      @preferred_name_extractor = Extractors::PreferredName.new(text)
    end

    def preferred_name
      @preferred_name_extractor.preferred_name
    end

    def single_cased?
      return @single_cased if defined?(@single_cased)

      @single_cased = LetterCase.single_cased?(@text)
    end

    def sentence_cased?
      LetterCase.sentence_cased?(@text)
    end

    def organization_name_included?
      return @organization_name_included if defined?(@organization_name_included)

      @organization_name_included = begin
        if IssueDetector.blank?(unenclosed_text)
          Extractors::PreferredName.organization_or_trust_included?(@text)
        else
          Settings.current.phrase_index.organization_name_included?(unenclosed_text)
        end
      end
    end

    def replace_words(replacements_by_word)
      sorted_replacements = replacements_by_word.sort_by { |word, _replacement| word.written_byte_start }
      byte_position = 0

      replaced_texts = sorted_replacements.map do |word, replacement|
        text_before_word = @written_text.byteslice(byte_position...word.written_byte_start)
        byte_position = word.written_byte_end

        "#{text_before_word}#{replacement}"
      end

      text_after_last_word = @written_text.byteslice(byte_position..)

      [*replaced_texts, text_after_last_word].join
    end

    ############################################################################
    ## Words
    ############################################################################

    def words
      tokens.flat_map { |token| token.word.separate_joined_words }
    end

    def preferred_name_words
      preferred_name_tokens = tokens.select { |token| inside_preferred_name?(token) }
      preferred_name_tokens.flat_map { |token| token.word.separate_joined_words }
    end

    def words_by_note
      note_tokens = tokens.select { |token| token.enclosed && !inside_preferred_name?(token) }
      tokens_by_byte_range = note_tokens.group_by { |token| @preferred_name_extractor.enclosed_byte_range_for(token.byte_range.begin) }

      tokens_by_byte_range.values.map do |tokens_in_note|
        tokens_in_note.flat_map { |token| token.word.separate_joined_words }
      end
    end

    def segments
      segments = group_tokens_by_segment.map do |segment_tokens|
        words = combine_tokens(segment_tokens)
        Segment.new(words.reject(&:punctuation_only?))
      end

      segments.reject(&:empty?)
    end

    private

    def inside_preferred_name?(token)
      @preferred_name_extractor.preferred_name_byte_range&.cover?(token.byte_range.begin)
    end

    def group_tokens_by_segment
      unenclosed_tokens = tokens.reject(&:enclosed)
      return [unenclosed_tokens] unless unenclosed_text.include?(",")

      unenclosed_tokens.slice_when { |token, next_token| comma_between?(token, next_token) }
    end

    def tokens
      @tokens ||= begin
        word_regexp = @enclosed_text_kept ? WORD_WITH_ENCLOSING_CHARACTERS_REGEXP : WORD_REGEXP
        byte_ranges = find_byte_ranges(@text, word_regexp)
        written_byte_ranges = @text.equal?(@written_text) ? byte_ranges : find_byte_ranges(@written_text, WRITTEN_WORD_REGEXP)

        byte_ranges.zip(written_byte_ranges).map do |byte_range, written_byte_range|
          word_text = @text.byteslice(byte_range)
          written_word_text = @written_text.byteslice(written_byte_range)
          word = Word.new(word_text, written_text: written_word_text, written_byte_start: written_byte_range.begin, quoted: double_quoted?(word_text, byte_range: byte_range))

          build_token(word, byte_range: byte_range)
        end
      end
    end

    def double_quoted?(word_text, byte_range:)
      @text.byteslice(byte_range.begin - 1, word_text.bytesize + 2) == "\"#{word_text}\""
    end

    def build_token(word, byte_range:)
      return Token.new(word: word, byte_range: byte_range, enclosed: false) if unenclosed_text.equal?(@text)

      unenclosed_word_text = unenclosed_text.byteslice(byte_range)
      enclosed = unenclosed_word_text.strip.empty?
      quotes_removable = unenclosed_word_text != word.text && (!enclosed || word.single_quoted?)
      unquoted_word = quotes_removable ? word.without_quotes : word

      Token.new(word: unquoted_word, byte_range: byte_range, enclosed: enclosed)
    end

    def comma_between?(token, next_token)
      text_between_tokens = unenclosed_text.byteslice(token.byte_range.end...next_token.byte_range.begin)
      text_between_tokens.include?(",")
    end

    def combine_tokens(segment_tokens)
      return segment_tokens.flat_map { |token| token.word.separate_joined_words } if offsets_of_spaces_inside_words.empty?

      tokens_by_word = segment_tokens.chunk_while do |_token, next_token|
        offset_before_next_token = next_token.byte_range.begin - 1
        offsets_of_spaces_inside_words.include?(offset_before_next_token)
      end

      tokens_by_word.flat_map { |word_tokens| join_tokens(word_tokens) }
    end

    def join_tokens(word_tokens)
      first_token, *joined_tokens = word_tokens
      word_groups = first_token.word.separate_joined_words.map { |word| [word] }

      joined_tokens.each do |joined_token|
        joined_word, *following_words = joined_token.word.separate_initial
        word_groups.last << joined_word
        following_words.each { |following_word| word_groups << [following_word] }
      end

      word_groups.map { |first_word, *joined_words| first_word.join(joined_words) }
    end

    def offsets_of_spaces_inside_words
      @offsets_of_spaces_inside_words ||= begin
        byte_ranges = find_byte_ranges(unenclosed_text, SPACE_INSIDE_WORD_REGEXP)
        byte_ranges.to_set(&:begin)
      end
    end

    def find_byte_ranges(searched_text, regexp)
      byte_ranges = []

      searched_text.scan(regexp) do
        start_offset, end_offset = Regexp.last_match.byteoffset(0)
        byte_ranges << (start_offset...end_offset)
      end

      byte_ranges
    end

    def unenclosed_text
      @enclosed_text_kept ? @text : @preferred_name_extractor.text_without_preferred_name
    end
  end

  private_constant :NameText
end
