# frozen_string_literal: true

module Nomenclator
  class NameText
    SEPARATORS = ' ,()"'
    JOINERS = TextNormalizer::INVISIBLE_JOINERS
    WORD_REGEXP = %r{[#{JOINERS}]*[^#{SEPARATORS}#{JOINERS}][^#{SEPARATORS}]*}
    WORD_WITH_ENCLOSING_CHARACTERS_REGEXP = %r{[^ ,]+}

    WRITTEN_SEPARATORS = [
      "\\p{Z}\\p{Cc}()\",",
      TextNormalizer::DOUBLE_QUOTE_VARIANTS_REGEXP.source,
      TextNormalizer::COMMA_VARIANTS_REGEXP.source,
      TextNormalizer::STRAY_PUNCTUATION_REGEXP.source,
      TextNormalizer::GREEK_QUESTION_MARK,
    ].join.freeze

    INVISIBLE_CHARACTERS = "#{TextNormalizer::INVISIBLE_CHARACTERS}#{JOINERS}".freeze
    WRITTEN_WORD_REGEXP = %r{[#{INVISIBLE_CHARACTERS}]*[^#{WRITTEN_SEPARATORS}#{INVISIBLE_CHARACTERS}][^#{WRITTEN_SEPARATORS}]*}

    SPACE_INSIDE_PHD_REGEXP = %r{(?<=\b[Pp][Hh]\.) (?=[Dd]\b)}
    SPACE_BESIDE_SLASH_REGEXP = %r{(?<=\p{L}{2}) (?=/ ?\p{L}{2})|(?<=\p{L}{2}/|\p{L}{2} /) (?=\p{L}{2})}
    SPACE_INSIDE_WORD_REGEXP = Regexp.union(SPACE_INSIDE_PHD_REGEXP, SPACE_BESIDE_SLASH_REGEXP)

    Token = Data.define(:word, :byte_range, :enclosed)

    attr_reader :text
    attr_reader :written_text

    def initialize(text, written_text: text, enclosed_text_kept: false)
      @text = text
      @written_text = written_text
      @enclosed_text_kept = enclosed_text_kept
      @preferred_name_extractor = Extractors::PreferredName.new(text)
    end

    def preferred_name
      @preferred_name_extractor.preferred_name
    end

    def single_case?
      return @single_case if defined?(@single_case)

      @single_case = LetterCase.single?(text)
    end

    def organization_name?
      return Extractors::PreferredName.organization_or_trust?(text) if IssueDetector.blank?(unenclosed_text)

      Settings.current.phrase_index.organization_name?(unenclosed_text)
    end

    def replace_words(replacements_by_word)
      sorted_replacements = replacements_by_word.sort_by { |word, _replacement| word.written_at }
      position = 0

      replaced_texts = sorted_replacements.map do |word, replacement|
        text_before_word = written_text.byteslice(position...word.written_at)
        position = word.written_until

        "#{text_before_word}#{replacement}"
      end

      text_after_last_word = written_text.byteslice(position..)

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

    def note_words
      note_tokens = tokens.select { |token| token.enclosed && !inside_preferred_name?(token) }
      note_tokens.flat_map { |token| token.word.separate_joined_words }
    end

    def segments
      segments = group_tokens_by_segment.map do |segment_tokens|
        words = combine_tokens(segment_tokens)
        Segment.new(words.reject(&:punctuation_only?))
      end

      segments.reject(&:empty?)
    end

    private

    def unenclosed_text
      @enclosed_text_kept ? text : @preferred_name_extractor.text_without_preferred_name
    end

    def tokens
      @tokens ||= begin
        word_regexp = @enclosed_text_kept ? WORD_WITH_ENCLOSING_CHARACTERS_REGEXP : WORD_REGEXP
        byte_ranges = find_byte_ranges(text, word_regexp)
        written_byte_ranges = text.equal?(written_text) ? byte_ranges : find_byte_ranges(written_text, WRITTEN_WORD_REGEXP)

        byte_ranges.zip(written_byte_ranges).map do |byte_range, written_byte_range|
          word_text = text.byteslice(byte_range)
          written_word_text = written_text.byteslice(written_byte_range)
          word = Word.new(word_text, written_text: written_word_text, written_at: written_byte_range.begin, quoted: in_double_quotes?(word_text, byte_range: byte_range))

          build_token(word, byte_range: byte_range)
        end
      end
    end

    def build_token(word, byte_range:)
      return Token.new(word: word, byte_range: byte_range, enclosed: false) if unenclosed_text.equal?(text)

      unenclosed_word_text = unenclosed_text.byteslice(byte_range)
      enclosed = unenclosed_word_text.strip.empty?
      quotes_removed = unenclosed_word_text != word.text && (!enclosed || word.text_in_quotes?)
      unquoted_word = quotes_removed ? word.without_quotes : word

      Token.new(word: unquoted_word, byte_range: byte_range, enclosed: enclosed)
    end

    def in_double_quotes?(word_text, byte_range:)
      text.byteslice(byte_range.begin - 1, word_text.bytesize + 2) == "\"#{word_text}\""
    end

    def find_byte_ranges(searched_text, regexp)
      byte_ranges = []

      searched_text.scan(regexp) do
        start_offset, end_offset = Regexp.last_match.byteoffset(0)
        byte_ranges << (start_offset...end_offset)
      end

      byte_ranges
    end

    def inside_preferred_name?(token)
      @preferred_name_extractor.preferred_name_byte_range&.cover?(token.byte_range.begin)
    end

    def group_tokens_by_segment
      unenclosed_tokens = tokens.reject(&:enclosed)
      return [unenclosed_tokens] unless unenclosed_text.include?(",")

      unenclosed_tokens.slice_when { |token, next_token| comma_between?(token, next_token) }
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
  end

  private_constant :NameText
end
