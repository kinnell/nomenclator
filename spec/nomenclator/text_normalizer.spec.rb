# frozen_string_literal: true

RSpec.describe Nomenclator.const_get(:TextNormalizer) do
  let(:output) { described_class.call(input) }

  describe "Cleaning whitespace" do
    context "with repeated spaces" do
      let(:input) { "  Mary   Smith " }

      it "trims and collapses them" do
        expect(output).to eq("Mary Smith")
      end
    end

    context "with a non-breaking space" do
      let(:input) { "Mary\u00A0Smith" }

      it "becomes an ordinary space" do
        expect(output).to eq("Mary Smith")
      end
    end

    context "with a tab" do
      let(:input) { "Mary\tSmith" }

      it "becomes an ordinary space" do
        expect(output).to eq("Mary Smith")
      end
    end

    context "with a zero-width space" do
      let(:input) { "Mary \u200BSmith" }

      it "is removed" do
        expect(output).to eq("Mary Smith")
      end
    end

    context "with a control character" do
      let(:input) { "Mary\u0000Smith" }

      it "becomes an ordinary space" do
        expect(output).to eq("Mary Smith")
      end
    end
  end

  describe "Removing invisible characters" do
    context "with a soft hyphen" do
      let(:input) { "Mary Smi\u00ADth" }

      it "removes it" do
        expect(output).to eq("Mary Smith")
      end
    end

    context "with direction marks" do
      let(:input) { "\u200EMary Smith\u200F" }

      it "removes them" do
        expect(output).to eq("Mary Smith")
      end
    end

    context "with direction embeddings" do
      let(:input) { "\u202AMary\u202C \u202ESmith\u202C" }

      it "removes them" do
        expect(output).to eq("Mary Smith")
      end
    end

    context "with direction isolates" do
      let(:input) { "\u2066Mary\u2069 \u2068Smith\u2069" }

      it "removes them" do
        expect(output).to eq("Mary Smith")
      end
    end

    context "with a word joiner" do
      let(:input) { "Mary\u2060 Smith" }

      it "removes it" do
        expect(output).to eq("Mary Smith")
      end
    end

    context "with a byte order mark" do
      let(:input) { "\uFEFFMary Smith" }

      it "removes it" do
        expect(output).to eq("Mary Smith")
      end
    end

    context "with a zero-width joiner after a Latin letter" do
      let(:input) { "Mary\u200D Smith" }

      it "removes it" do
        expect(output).to eq("Mary Smith")
      end
    end

    context "with a zero-width non-joiner after a Latin letter" do
      let(:input) { "Mary Sm\u200Cith" }

      it "removes it" do
        expect(output).to eq("Mary Smith")
      end
    end

    context "with a zero-width joiner after a space" do
      let(:input) { "Mary \u200DSmith" }

      it "removes it" do
        expect(output).to eq("Mary Smith")
      end
    end

    context "with a zero-width non-joiner in a Persian name" do
      let(:input) { "علی\u200Cرضا" }

      it "keeps it" do
        expect(output).to eq("علی\u200Cرضا")
      end
    end
  end

  describe "Handling blank input" do
    context "with nil" do
      let(:input) { nil }

      it "returns empty text" do
        expect(output).to eq("")
      end

      it "returns UTF-8" do
        expect(output.encoding).to eq(Encoding::UTF_8)
      end
    end

    context "with empty text" do
      let(:input) { "" }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end

    context "with empty text in UTF-16" do
      let(:input) { "".encode(Encoding::UTF_16LE) }

      it "returns UTF-8" do
        expect(output.encoding).to eq(Encoding::UTF_8)
      end
    end

    context "with only spaces" do
      let(:input) { "   " }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end
  end

  describe "Composing Unicode" do
    context "with a letter followed by a combining accent" do
      let(:input) { "Jose\u0301" }

      it "returns the composed form" do
        expect(output).to eq("Jos\u00E9")
      end
    end

    context "with letters that are already composed" do
      let(:input) { "Jos\u00E9 N\u00FA\u00F1ez" }

      it "returns the same text" do
        expect(output).to eq("Jos\u00E9 N\u00FA\u00F1ez")
      end
    end

    context "with a composed letter and a combining accent" do
      let(:input) { "Jos\u00E9 Nu\u0301n\u0303ez" }

      it "returns the composed form" do
        expect(output).to eq("Jos\u00E9 N\u00FA\u00F1ez")
      end
    end
  end

  describe ".remove_diacritics" do
    let(:output) { described_class.remove_diacritics(input) }

    context "with accented letters" do
      let(:input) { "José Núñez" }

      it "returns the letters without accents" do
        expect(output).to eq("Jose Nunez")
      end
    end

    context "with accented capital letters" do
      let(:input) { "ŠÁRKA ČERNÝ" }

      it "keeps the capitals" do
        expect(output).to eq("SARKA CERNY")
      end
    end

    context "with a combining accent" do
      let(:input) { "Jose\u0301" }

      it "removes the accent" do
        expect(output).to eq("Jose")
      end
    end

    context "with a letter that has two accents" do
      let(:input) { "Nguyễn" }

      it "removes both accents" do
        expect(output).to eq("Nguyen")
      end
    end

    context "with special letters that have no accent" do
      let(:input) { "Søren Weiß" }

      it "returns the same text" do
        expect(output).to eq("Søren Weiß")
      end
    end

    context "with an accented letter in another script" do
      let(:input) { "Σίσυφος" }

      it "returns the same text" do
        expect(output).to eq("Σίσυφος")
      end
    end

    context "with every accented Latin capital letter" do
      let(:input) { "ÀÁÂÃÄÅĀĂĄ ÇĆĈĊČ Ď ÈÉÊËĒĔĖĘĚ ĜĞĠĢ Ĥ ÌÍÎÏĨĪĬĮİ Ĵ Ķ ĹĻĽ ÑŃŅŇ ÒÓÔÕÖŌŎŐ ŔŖŘ ŚŜŞŠ ŢŤ ÙÚÛÜŨŪŬŮŰŲ Ŵ ÝŶŸ ŹŻŽ" }

      it "returns the letters without accents" do
        expect(output).to eq("AAAAAAAAA CCCCC D EEEEEEEEE GGGG H IIIIIIIII J K LLL NNNN OOOOOOOO RRR SSSS TT UUUUUUUUUU W YYY ZZZ")
      end
    end

    context "with every accented Latin lowercase letter" do
      let(:input) { "àáâãäåāăą çćĉċč ď èéêëēĕėęě ĝğġģ ĥ ìíîïĩīĭį ĵ ķ ĺļľ ñńņň òóôõöōŏő ŕŗř śŝşš ţť ùúûüũūŭůűų ŵ ýÿŷ źżž" }

      it "returns the letters without accents" do
        expect(output).to eq("aaaaaaaaa ccccc d eeeeeeeee gggg h iiiiiiii j k lll nnnn oooooooo rrr ssss tt uuuuuuuuuu w yyy zzz")
      end
    end
  end

  describe ".convert_to_ascii" do
    let(:output) { described_class.convert_to_ascii(input) }

    context "with special capital letters" do
      let(:input) { "Æ Ə Ɓ Ð Đ Ɖ Ɗ Ɛ Ɣ Ħ Ĳ Ƙ Ł Ŋ Ɔ Ø Œ ẞ Ŧ Þ Ƴ" }

      it "spells them with ASCII letters" do
        expect(output).to eq("Ae A B D D D D E G H IJ K L N O O Oe SS T Th Y")
      end
    end

    context "with special lowercase letters" do
      let(:input) { "æ ə ɓ ð đ ɖ ɗ ɛ ɣ ħ ı ĳ ƙ ł ŋ ɔ ø œ ß ŧ þ ƴ" }

      it "spells them with ASCII letters" do
        expect(output).to eq("ae a b d d d d e g h i ij k l n o o oe ss t th y")
      end
    end

    context "with letters that look like apostrophes" do
      let(:input) { "Kaʻiulani Kaʼiulani" }

      it "turns them into apostrophes" do
        expect(output).to eq("Ka'iulani Ka'iulani")
      end
    end

    context "with a script that has no ASCII form" do
      let(:input) { "鈴木" }

      it "returns the same text" do
        expect(output).to eq("鈴木")
      end
    end
  end

  describe "Separating combined characters" do
    context "with a ligature" do
      let(:input) { "\uFB02orence" }

      it "becomes separate letters" do
        expect(output).to eq("florence")
      end
    end

    context "with a Roman numeral character" do
      let(:input) { "John Smith \u2162" }

      it "becomes separate letters" do
        expect(output).to eq("John Smith III")
      end
    end
  end

  describe "Converting encodings" do
    context "with ISO-8859-1 text" do
      let(:input) { "Zoé".encode(Encoding::ISO_8859_1) }

      it "returns the same text" do
        expect(output).to eq("Zoé")
      end

      it "returns UTF-8" do
        expect(output.encoding).to eq(Encoding::UTF_8)
      end
    end

    context "with ISO-8859-1 bytes labeled as UTF-8" do
      let(:input) { "Jos\xE9 Smith" }

      it "recovers the accent" do
        expect(output).to eq("José Smith")
      end
    end

    context "with an encoding that Ruby cannot convert" do
      let(:input) { "John Smith".dup.force_encoding(Encoding::UTF_7) }

      it "reads the bytes as UTF-8" do
        expect(output).to eq("John Smith")
      end
    end

    context "with an invalid byte in UTF-8 text" do
      let(:input) { "José Smith\xE9" }

      it "removes the invalid byte" do
        expect(output).to eq("José Smith")
      end
    end

    context "with UTF-16 text" do
      let(:input) { "Zoé Smith".encode(Encoding::UTF_16LE) }

      it "returns the same text" do
        expect(output).to eq("Zoé Smith")
      end
    end
  end

  describe "Replacing punctuation that is never part of a name with a space" do
    context "with square brackets" do
      let(:input) { "JOHN [BOB] SMITH" }

      it "removes them" do
        expect(output).to eq("JOHN BOB SMITH")
      end
    end

    context "with curly brackets" do
      let(:input) { "JOHN {BOB} SMITH" }

      it "removes them" do
        expect(output).to eq("JOHN BOB SMITH")
      end
    end

    context "with a semicolon between words" do
      let(:input) { "SMITH;JOHN" }

      it "separates the words" do
        expect(output).to eq("SMITH JOHN")
      end
    end

    context "with a backslash" do
      let(:input) { "JOHN\\SMITH" }

      it "separates the words" do
        expect(output).to eq("JOHN SMITH")
      end
    end

    context "with an exclamation mark" do
      let(:input) { "John Smith!" }

      it "removes it" do
        expect(output).to eq("John Smith")
      end
    end

    context "with a question mark" do
      let(:input) { "John Smith?" }

      it "removes it" do
        expect(output).to eq("John Smith")
      end
    end

    context "with inverted marks" do
      let(:input) { "¡John ¿Smith" }

      it "removes them" do
        expect(output).to eq("John Smith")
      end
    end

    context "with an ellipsis" do
      let(:input) { "John…Smith" }

      it "separates the words" do
        expect(output).to eq("John Smith")
      end
    end

    context "with only brackets" do
      let(:input) { "[]" }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end

    context "with a symbol that marks a bad entry" do
      let(:input) { "JOHN *SMITH" }

      it "keeps it" do
        expect(output).to eq("JOHN *SMITH")
      end
    end
  end

  describe "Unifying quotes and dashes" do
    context "with angle quotes" do
      let(:input) { "JOHN «BOB» SMITH" }

      it "become straight quotes" do
        expect(output).to eq('JOHN "BOB" SMITH')
      end
    end

    context "with single angle quotes" do
      let(:input) { "JOHN ‹BOB› SMITH" }

      it "become straight quotes" do
        expect(output).to eq('JOHN "BOB" SMITH')
      end
    end

    context "with a right curly quote" do
      let(:input) { "O\u2019Brien" }

      it "becomes a straight apostrophe" do
        expect(output).to eq("O'Brien")
      end
    end

    context "with a left curly quote" do
      let(:input) { "O\u2018Brien" }

      it "becomes a straight apostrophe" do
        expect(output).to eq("O'Brien")
      end
    end

    context "with a backtick" do
      let(:input) { "O`Brien" }

      it "becomes a straight apostrophe" do
        expect(output).to eq("O'Brien")
      end
    end

    context "with a Unicode hyphen" do
      let(:input) { "Smith\u2010Jones" }

      it "becomes an ordinary hyphen" do
        expect(output).to eq("Smith-Jones")
      end
    end

    context "with an acute accent" do
      let(:input) { "O\u00B4Brien" }

      it "becomes a straight apostrophe" do
        expect(output).to eq("O'Brien")
      end
    end

    context "with a reversed curly quote" do
      let(:input) { "O\u201BBrien" }

      it "becomes a straight apostrophe" do
        expect(output).to eq("O'Brien")
      end
    end

    context "with a prime" do
      let(:input) { "O\u2032Brien" }

      it "becomes a straight apostrophe" do
        expect(output).to eq("O'Brien")
      end
    end

    context "with a full-width apostrophe" do
      let(:input) { "O\uFF07Brien" }

      it "becomes a straight apostrophe" do
        expect(output).to eq("O'Brien")
      end
    end

    context "with curly double quotes" do
      let(:input) { "JOHN \u201CBOB\u201D SMITH" }

      it "become straight quotes" do
        expect(output).to eq("JOHN \"BOB\" SMITH")
      end
    end

    context "with low and reversed double quotes" do
      let(:input) { "JOHN \u201EBOB\u201F SMITH" }

      it "become straight quotes" do
        expect(output).to eq("JOHN \"BOB\" SMITH")
      end
    end

    context "with double primes" do
      let(:input) { "JOHN \u2033BOB\u2033 SMITH" }

      it "become straight quotes" do
        expect(output).to eq("JOHN \"BOB\" SMITH")
      end
    end

    context "with full-width double quotes" do
      let(:input) { "JOHN \uFF02BOB\uFF02 SMITH" }

      it "become straight quotes" do
        expect(output).to eq("JOHN \"BOB\" SMITH")
      end
    end

    context "with an em dash" do
      let(:input) { "Smith\u2014Jones" }

      it "becomes an ordinary hyphen" do
        expect(output).to eq("Smith-Jones")
      end
    end

    context "with a minus sign" do
      let(:input) { "Smith\u2212Jones" }

      it "becomes an ordinary hyphen" do
        expect(output).to eq("Smith-Jones")
      end
    end

    context "with a small em dash" do
      let(:input) { "Smith\uFE58Jones" }

      it "becomes an ordinary hyphen" do
        expect(output).to eq("Smith-Jones")
      end
    end

    context "with a small hyphen" do
      let(:input) { "Smith\uFE63Jones" }

      it "becomes an ordinary hyphen" do
        expect(output).to eq("Smith-Jones")
      end
    end

    context "with a full-width hyphen" do
      let(:input) { "Smith\uFF0DJones" }

      it "becomes an ordinary hyphen" do
        expect(output).to eq("Smith-Jones")
      end
    end
  end

  describe "Unifying commas" do
    context "with an Arabic comma" do
      let(:input) { "Smith\u060C John" }

      it "becomes an ordinary comma" do
        expect(output).to eq("Smith, John")
      end
    end

    context "with an ideographic comma" do
      let(:input) { "Smith\u3001John" }

      it "becomes an ordinary comma" do
        expect(output).to eq("Smith,John")
      end
    end

    context "with a small comma" do
      let(:input) { "Smith\uFE50John" }

      it "becomes an ordinary comma" do
        expect(output).to eq("Smith,John")
      end
    end

    context "with a full-width comma" do
      let(:input) { "Smith\uFF0CJohn" }

      it "becomes an ordinary comma" do
        expect(output).to eq("Smith,John")
      end
    end
  end
end
