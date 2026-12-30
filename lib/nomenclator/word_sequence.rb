# frozen_string_literal: true

module Nomenclator
  class WordSequence
    attr_reader :words

    def initialize(words)
      @words = words
    end

    def size
      @words.size
    end

    def empty?
      @words.empty?
    end

    def one?
      @words.one?
    end

    def first?(word)
      word.equal?(first)
    end

    def first
      @words.first
    end

    def last?(word)
      word.equal?(last)
    end

    def last
      @words.last
    end

    def word_before(word)
      position = position_of(word)
      @words[position - 1] if position.positive?
    end

    def word_after(word)
      position = position_of(word)
      @words[position + 1]
    end

    def words_after(word)
      position = position_of(word)
      @words.drop(position + 1)
    end

    def position_of(word)
      positions_by_word[word]
    end

    def single_cased?
      text = @words.map(&:text).join
      LetterCase.single_cased?(text)
    end

    def sentence_cased?
      text = @words.map(&:text).join(" ")
      LetterCase.sentence_cased?(text)
    end

    def only_unmistakable_suffixes?
      @words.any? && @words.all?(&:unmistakable_suffix?)
    end

    private

    def positions_by_word
      @positions_by_word ||= @words.each_with_index.to_h
    end
  end

  private_constant :WordSequence
end
