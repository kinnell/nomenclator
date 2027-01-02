# frozen_string_literal: true

module Nomenclator
  class Word
    LETTER_REGEXP = %r{\p{L}}
    JOINED_INITIAL_REGEXP = %r{\A\p{L}\.(?=\p{L}{2})}
    JOINED_TITLE_REGEXP = %r{\A\p{L}{2,}\.(?=\p{L})}
    START_OF_PHD_REGEXP = %r{\bPh\.\z}i
    PUNCTUATION_ONLY_REGEXP = %r{\A[\p{P}&&[^@#*_:&]]+\z}
    SINGLE_QUOTED_TEXT_REGEXP = %r{\A'.+'\z}
    SURROUNDING_QUOTE_CHARACTERS = "#{TextNormalizer::INVISIBLE_CHARACTERS}#{TextNormalizer::INVISIBLE_JOINER_CHARACTERS}#{TextNormalizer::APOSTROPHE_CHARACTERS}".freeze
    TEXT_INSIDE_QUOTES_REGEXP = %r{\A[#{SURROUNDING_QUOTE_CHARACTERS}]*(.*?)[#{SURROUNDING_QUOTE_CHARACTERS}]*\z}

    attr_reader :text
    attr_reader :written_text
    attr_reader :written_byte_start

    def initialize(text, written_text: text, written_byte_start: nil, pieces: nil, quoted: false)
      @text = text
      @written_text = written_text
      @written_byte_start = written_byte_start
      @pieces = pieces
      @quoted = quoted
    end

    def pieces
      @pieces || [self]
    end

    def written_byte_end
      @written_byte_start + @written_text.bytesize
    end

    ############################################################################
    ## Capitalization
    ############################################################################

    def lowercased
      @written_text.downcase
    end

    def capitalized_like(standard_form)
      return single_cased? ? uppercased : capitalized if Vocabulary::Initials.punctuated?(@text)

      normalized_standard_form = TextNormalizer.normalize_for_comparison(standard_form)
      normalized_text = TextNormalizer.normalize_for_comparison(@text)
      return capitalized unless normalized_standard_form == normalized_text

      LetterCase.copy(from: standard_form, to: @written_text)
    end

    def uppercased
      LetterCase.capitalize_every_letter(@written_text)
    end

    def capitalized(with: WordCapitalizers::Name)
      with.call(@written_text)
    end

    ############################################################################
    ## Separating and joining
    ############################################################################

    def separate_joined_words
      return [self] unless @text.include?(".")

      separate_initial.flat_map(&:separate_title)
    end

    def separate_initials
      return [self] unless initials?

      letters = @text.scan(LETTER_REGEXP)
      letters.map { |letter| Word.new("#{letter.capitalize}.") }
    end

    def separate_initial
      @text.match?(JOINED_INITIAL_REGEXP) ? split_after_period : [self]
    end

    def separate_title
      joined_title = @text[JOINED_TITLE_REGEXP]
      title_included = joined_title && Vocabulary::Titles.recognized?(joined_title)

      title_included ? split_after_period : [self]
    end

    def join(words)
      return self if words.empty?

      joined_texts = words.each_with_object([@text]) do |word, texts|
        if texts.last.match?(START_OF_PHD_REGEXP)
          texts[-1] = texts.last.sub(START_OF_PHD_REGEXP, "Ph.")
          texts << word.text.sub(LETTER_REGEXP, &:upcase)
        else
          texts << word.text
        end
      end

      Word.new(joined_texts.join, pieces: [self, *words.flat_map(&:separate_title)])
    end

    def without_quotes
      text_inside_quotes = @text[TEXT_INSIDE_QUOTES_REGEXP, 1]
      match = @written_text.match(TEXT_INSIDE_QUOTES_REGEXP)
      written_text_inside_quotes = match[1]
      written_byte_start = @written_byte_start + match.byteoffset(1).first

      Word.new(text_inside_quotes, written_text: written_text_inside_quotes, written_byte_start: written_byte_start, quoted: true)
    end

    ############################################################################
    ## Classification
    ############################################################################

    def title?
      return @title if defined?(@title)

      @title = Vocabulary::Titles.recognized?(@text)
    end

    def unmistakable_title?
      Vocabulary::Titles.unmistakable?(@text)
    end

    def credential?
      return @credential if defined?(@credential)

      @credential = Vocabulary::Credentials.recognized?(@text)
    end

    def unmistakable_numeral?
      numeral? && unmistakable_suffix?
    end

    def unmistakable_suffix?
      suffix? && Vocabulary::Suffixes.unmistakable?(@text)
    end

    def numeral?
      suffix? && Vocabulary::Suffixes.standardize(@text) == @text.upcase
    end

    def suffix?
      return @suffix if defined?(@suffix)

      @suffix = Vocabulary::Suffixes.recognized?(@text)
    end

    def particle?
      Vocabulary::NameWords.particle?(@text)
    end

    def ends_with_particle?
      last_piece = @text.rpartition("-").last
      Vocabulary::NameWords.particle?(last_piece)
    end

    def hyphenated?
      @text.include?("-")
    end

    def conjunction?(name_single_cased:)
      return false unless Vocabulary::NameWords.conjunction?(@text)

      name_single_cased ? @text.casecmp?("y") : lowercase?
    end

    def capitalized_particle?
      Vocabulary::NameWords.capitalized_particle?(@text)
    end

    def connects_titles?
      Vocabulary::Titles.connecting_word?(@text)
    end

    def korean_name_syllable?
      Vocabulary::NameWords.korean_name_syllable?(@text)
    end

    def missing_middle_name_code?
      Vocabulary::NameWords.missing_middle_name_code?(@text)
    end

    def first_name_resembling_initials?
      Vocabulary::NameWords.first_name_resembling_initials?(@text)
    end

    def initials?
      Vocabulary::Initials.recognized?(@text)
    end

    def single_initial?
      Vocabulary::Initials.single?(@text)
    end

    def unpunctuated_initials?
      Vocabulary::Initials.unpunctuated?(@text)
    end

    def initials_used_as_first_name?
      Vocabulary::Initials.used_as_first_name?(@text)
    end

    def vowel_then_consonant?
      Vocabulary::Initials.vowel_then_consonant?(@text)
    end

    def single_cased?
      LetterCase.single_cased?(@text)
    end

    def lowercase?
      @text == @text.downcase
    end

    def uppercase?
      @text == @text.upcase
    end

    def quoted?
      @quoted
    end

    def single_quoted?
      @text.match?(SINGLE_QUOTED_TEXT_REGEXP)
    end

    def punctuation_only?
      @text.match?(PUNCTUATION_ONLY_REGEXP)
    end

    def stands_for?(word)
      normalized_text = TextNormalizer.normalize_for_comparison(@text)
      normalized_word = TextNormalizer.normalize_for_comparison(word.text)

      single_initial? ? normalized_word.start_with?(normalized_text) : normalized_word == normalized_text
    end

    def symbols_only?
      TextNormalizer.normalize_for_comparison(@text).empty?
    end

    private

    def split_after_period
      text_before, period, text_after = @text.partition(".")
      written_text_before, _period, written_text_after = @written_text.partition(".")
      word_before = Word.new("#{text_before}#{period}", written_text: "#{written_text_before}#{period}", written_byte_start: @written_byte_start)
      word_after = Word.new(text_after, written_text: written_text_after, written_byte_start: word_before.written_byte_end)

      [word_before, word_after]
    end
  end

  private_constant :Word
end
