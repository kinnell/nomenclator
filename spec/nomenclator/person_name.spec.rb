# frozen_string_literal: true

RSpec.describe Nomenclator::PersonName do
  let(:name) do
    described_class.new({
      titles: ["Dr."],
      first_name: "John",
      preferred_name: "Jack",
      middle_name: "Andrew",
      last_name: "Smith",
      name_suffix: "Jr.",
      credentials: ["MD"],
    })
  end

  ##############################################################################
  ## Building from separate fields
  ##############################################################################

  describe "#initialize" do
    let(:output) { described_class.new(parts) }

    context "with several words in a part" do
      let(:parts) { { first_name: "Mary Ann", last_name: "Smith Jones" } }

      it "does not split them" do
        expect(output).to have_attributes(first_name: "Mary Ann", middle_name: nil, last_name: "Smith Jones")
      end
    end

    context "with untidy text" do
      let(:parts) { { first_name: " Jose\u0301 ", middle_name: " ", last_name: "O\u2019Brien", name_suffix: "JR" } }

      it "cleans every part" do
        expect(output).to have_attributes(first_name: "José", middle_name: nil, last_name: "O'Brien", name_suffix: "Jr.")
      end
    end

    context "with string keys" do
      let(:parts) { { "first_name" => "John", "surname" => "Smith" } }

      it "reads every part" do
        expect(output).to have_attributes(first_name: "John", last_name: "Smith")
      end
    end

    context "with nil" do
      let(:parts) { nil }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected a hash of name parts, got: NilClass")
      end
    end

    context "with an unknown part" do
      let(:parts) { { maiden_name: "Smith" } }

      it "raises an ArgumentError exception without the value" do
        expect { output }.to raise_error(ArgumentError, "Unknown name parts: maiden_name")
      end
    end

    context "with blank text in the lists" do
      let(:parts) { { titles: ["", " ", "Dr."], last_name: "Smith", credentials: [nil, " MD "] } }

      it "keeps only the values" do
        expect(output).to have_attributes(titles: ["Dr."], credentials: ["MD"])
      end
    end
  end

  ##############################################################################
  ## Part aliases
  ##############################################################################

  describe "#first" do
    it "returns the :first_name" do
      expect(name.first).to eq("John")
    end
  end

  describe "#given" do
    it "returns the :first_name" do
      expect(name.given).to eq("John")
    end
  end

  describe "#given_name" do
    it "returns the :first_name" do
      expect(name.given_name).to eq("John")
    end
  end

  describe "#forename" do
    it "returns the :first_name" do
      expect(name.forename).to eq("John")
    end
  end

  describe "#middle" do
    it "returns the :middle_name" do
      expect(name.middle).to eq("Andrew")
    end
  end

  describe "#preferred" do
    it "returns the :preferred_name" do
      expect(name.preferred).to eq("Jack")
    end
  end

  describe "#nickname" do
    it "returns the :preferred_name" do
      expect(name.nickname).to eq("Jack")
    end
  end

  describe "#given_informal" do
    it "returns the :preferred_name" do
      expect(name.given_informal).to eq("Jack")
    end
  end

  describe "#given2" do
    it "returns the :middle_name" do
      expect(name.given2).to eq("Andrew")
    end
  end

  describe "#last" do
    it "returns the :last_name" do
      expect(name.last).to eq("Smith")
    end
  end

  describe "#surname" do
    it "returns the :last_name" do
      expect(name.surname).to eq("Smith")
    end
  end

  describe "#suffix" do
    it "returns the :name_suffix" do
      expect(name.suffix).to eq("Jr.")
    end
  end

  describe "#generation" do
    it "returns the :name_suffix" do
      expect(name.generation).to eq("Jr.")
    end
  end

  describe "#title_suffix" do
    let(:name) { described_class.new(first_name: "John", last_name: "Smith", credentials: %w[MD PhD]) }

    it "returns the :credentials" do
      expect(name.title_suffix).to eq(%w[MD PhD])
    end
  end

  describe "#preferred_name" do
    let(:output) { name.preferred_name }

    it "returns only the :preferred_name part" do
      expect(output).to eq("Jack")
    end

    context "without a preferred name" do
      let(:name) { described_class.new(first_name: "John", last_name: "Smith") }

      it "returns nil" do
        expect(output).to be_nil
      end
    end
  end

  describe "Building a Person Name with part aliases" do
    let(:output) { described_class.new(parts) }

    context "with :first and :last" do
      let(:parts) { { first: "John", last: "Smith" } }

      it "sets the parts" do
        expect(output).to have_attributes(first_name: "John", last_name: "Smith")
      end
    end

    context "with :given, :preferred, :middle, :surname and :suffix" do
      let(:parts) { { given: "John", preferred: "Jack", middle: "Andrew", surname: "Smith", suffix: "Jr." } }

      it "sets the parts" do
        expect(output).to have_attributes(first_name: "John", preferred_name: "Jack", middle_name: "Andrew", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with :nickname" do
      let(:parts) { { first_name: "John", nickname: "Jack", last_name: "Smith" } }

      it "sets the :preferred_name" do
        expect(output).to have_attributes(first_name: "John", preferred_name: "Jack", last_name: "Smith")
      end
    end

    context "with :given_name" do
      let(:parts) { { given_name: "John", last_name: "Smith" } }

      it "sets the parts" do
        expect(output).to have_attributes(first_name: "John", last_name: "Smith")
      end
    end

    context "with :forename" do
      let(:parts) { { forename: "John", last_name: "Smith" } }

      it "sets the parts" do
        expect(output).to have_attributes(first_name: "John", last_name: "Smith")
      end
    end

    context "with :given_informal, :given2, :generation and :title_suffix" do
      let(:parts) { { given: "John", given_informal: "Jack", given2: "Andrew", surname: "Smith", generation: "Jr.", title_suffix: ["MD"] } }

      it "sets the parts" do
        expect(output).to have_attributes(first_name: "John", preferred_name: "Jack", middle_name: "Andrew", last_name: "Smith", name_suffix: "Jr.", credentials: ["MD"])
      end
    end

    context "with a part and its alias" do
      let(:parts) { { first_name: "John", given: "Jack" } }

      it "raises an ArgumentError exception without the values" do
        expect { output }.to raise_error(ArgumentError, "More than one value for the name part: first_name")
      end
    end
  end

  ##############################################################################
  ## Initials
  ##############################################################################

  describe "#initials" do
    let(:output) { name.initials }

    it "returns the first letter of each name" do
      expect(output).to eq("JAS")
    end

    context "when :delimiter is 'none'" do
      let(:output) { name.initials(delimiter: :none) }

      it "joins the letters" do
        expect(output).to eq("JAS")
      end
    end

    context "when :delimiter is 'dots'" do
      let(:output) { name.initials(delimiter: :dots) }

      it "adds a period after each letter" do
        expect(output).to eq("J.A.S.")
      end
    end

    context "when :delimiter is 'spaces'" do
      let(:output) { name.initials(delimiter: :spaces) }

      it "adds a space between the letters" do
        expect(output).to eq("J A S")
      end
    end

    context "when :delimiter is 'dots_and_spaces'" do
      let(:output) { name.initials(delimiter: :dots_and_spaces) }

      it "adds a period after each letter and a space between them" do
        expect(output).to eq("J. A. S.")
      end
    end

    context "when :delimiter is text" do
      let(:output) { name.initials(delimiter: "-") }

      it "adds the text between the letters" do
        expect(output).to eq("J-A-S")
      end
    end

    context "when :delimiter is unknown" do
      let(:output) { name.initials(delimiter: :commas) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected text or one of :none, :dots, :spaces, :dots_and_spaces, got: :commas")
      end
    end

    context "with a first name of two words" do
      let(:name) { described_class.new(first_name: "Mary Ann", last_name: "Smith") }

      it "returns a letter for each word" do
        expect(output).to eq("MAS")
      end
    end

    context "with a hyphenated first name" do
      let(:name) { described_class.new(first_name: "Mary-Ann", last_name: "Smith") }

      it "returns a letter for each side of the hyphen" do
        expect(output).to eq("MAS")
      end
    end

    context "with a hyphenated middle name" do
      let(:name) { described_class.new(first_name: "Mary", middle_name: "Anne-Marie", last_name: "Smith") }

      it "returns a letter for each side of the hyphen" do
        expect(output).to eq("MAMS")
      end
    end

    context "with a hyphenated last name" do
      let(:name) { described_class.new(first_name: "Mary", last_name: "Smith-Jones") }

      it "returns only its first letter" do
        expect(output).to eq("MS")
      end
    end

    context "without any names" do
      let(:name) { described_class.new(titles: ["Dr."]) }

      it "returns nil" do
        expect(output).to be_nil
      end
    end

    context "with lowercase names" do
      let(:name) { described_class.new(first_name: "john", last_name: "smith") }

      it "returns capital letters" do
        expect(output).to eq("JS")
      end
    end

    context "with accented names" do
      let(:name) { described_class.new(first_name: "Élodie", last_name: "Ñunez") }

      it "removes the accents" do
        expect(output).to eq("EN")
      end
    end

    context "with unbroken initials as the first name" do
      let(:name) { Nomenclator.parse_fields(first_name: "TJ", last_name: "Smith") }

      it "returns each of them" do
        expect(output).to eq("TJS")
      end
    end

    context "with unbroken initials before another first name" do
      let(:name) { Nomenclator.parse_fields(first_name: "DJ MARIE", last_name: "Smith") }

      it "returns each of them" do
        expect(output).to eq("DJMS")
      end
    end

    context "with initials that are also a title" do
      let(:name) { Nomenclator.parse_fields(first_name: "LT", last_name: "Smith") }

      it "returns each of them" do
        expect(output).to eq("LTS")
      end
    end

    context "with 'MD' as the first name" do
      let(:name) { described_class.new(first_name: "MD", last_name: "Smith") }

      it "returns one letter for it" do
        expect(output).to eq("MS")
      end
    end

    context "with a title as the first name" do
      let(:name) { described_class.new(first_name: "MR", last_name: "Smith") }

      it "returns one letter for it" do
        expect(output).to eq("MS")
      end
    end
  end

  describe "Keeping each initial in one piece" do
    context "with a Greek letter that keeps its accents as a capital" do
      let(:name) { described_class.new(first_name: "ΐωάννα", middle_name: "ΐωάννα", last_name: "ΐωάννα") }

      it "keeps the accents in :initials" do
        expect(name.initials).to eq("\u0399\u0308\u0301\u0399\u0308\u0301\u0399\u0308\u0301")
      end

      it "adds the periods after the accents" do
        expect(name.initials(delimiter: :dots)).to eq("\u0399\u0308\u0301.\u0399\u0308\u0301.\u0399\u0308\u0301.")
      end

      it "keeps the accents in single initials" do
        expect(name).to have_attributes(first_initial: "\u0399\u0308\u0301", middle_initial: "\u0399\u0308\u0301", last_initial: "\u0399\u0308\u0301")
      end

      it "keeps the accents in formats" do
        expect(name.format_as("%{first_initial} %{middle_initial} %{last_initial}")).to eq("\u0399\u0308\u0301 \u0399\u0308\u0301 \u0399\u0308\u0301")
      end
    end

    context "with an accent that is a separate character" do
      let(:name) { described_class.new(first_name: "\u0399\u0308\u0301\u03A9\u0386\u039D\u039D\u0391", last_name: "Smith") }

      it "keeps the accent in single initials" do
        expect(name.first_initial).to eq("\u03AA\u0301")
      end

      it "adds the period after the accent" do
        expect(name.initials(delimiter: :dots)).to eq("\u03AA\u0301.S.")
      end
    end

    context "with an accent that is a separate character on a Latin letter" do
      let(:name) { described_class.new(first_name: "J\u030Cane", last_name: "Smith") }

      it "removes the accent" do
        expect(name.initials(delimiter: :dots)).to eq("J.S.")
      end
    end

    context "with a letter that is two letters as a capital" do
      let(:name) { described_class.new(first_name: "ßeta", last_name: "Carter") }

      it "returns only the first one in :initials" do
        expect(name.initials).to eq("SC")
      end

      it "adds one period for it" do
        expect(name.initials(delimiter: :dots)).to eq("S.C.")
      end
    end

    context "with a vowel sign after the first letter" do
      let(:name) { described_class.new(first_name: "किरण", last_name: "शर्मा") }

      it "returns only the letter" do
        expect(name.initials(delimiter: :dots)).to eq("क.श.")
      end
    end
  end

  describe "#first_initial" do
    let(:output) { name.first_initial }

    it "returns the first letter of the first name" do
      expect(output).to eq("J")
    end

    context "with a first name of two words" do
      let(:name) { described_class.new(first_name: "Mary Ann", last_name: "Smith") }

      it "returns only the first letter" do
        expect(output).to eq("M")
      end
    end

    context "without a first name" do
      let(:name) { described_class.new(last_name: "Smith") }

      it "returns nil" do
        expect(output).to be_nil
      end
    end
  end

  describe "#first_initials" do
    let(:output) { name.first_initials }

    context "with a first name of two words" do
      let(:name) { described_class.new(first_name: "Mary Ann", last_name: "Smith") }

      it "returns a letter for each word" do
        expect(output).to eq("MA")
      end
    end

    context "with a hyphenated first name" do
      let(:name) { described_class.new(first_name: "Mary-Kate", last_name: "Smith") }

      it "returns a letter for each side of the hyphen" do
        expect(output).to eq("MK")
      end
    end

    context "without a first name" do
      let(:name) { described_class.new(last_name: "Smith") }

      it "returns nil" do
        expect(output).to be_nil
      end
    end

    context "with unbroken initials" do
      let(:name) { Nomenclator.parse_fields(first_name: "TJ", last_name: "Smith") }

      it "returns each of them" do
        expect(output).to eq("TJ")
      end
    end

    context "with unbroken initials passed to #format_as" do
      let(:output) { described_class.new(last_name: "Smith").format_as("%{first_initials}", first_name: " TJ ") }

      it "returns each of them" do
        expect(output).to eq("TJ")
      end
    end

    context "with a zero-width space before unbroken initials passed to #format_as" do
      let(:output) { described_class.new(last_name: "Smith").format_as("%{first_initials}", first_name: "\u200BTJ") }

      it "returns each of them" do
        expect(output).to eq("TJ")
      end
    end
  end

  describe "#last_initial" do
    let(:output) { name.last_initial }

    it "returns the first letter of the last name" do
      expect(output).to eq("S")
    end

    context "with a last name of several words" do
      let(:name) { described_class.new(first_name: "Maria", last_name: "de la Cruz") }

      it "returns only the first letter as a capital" do
        expect(output).to eq("D")
      end
    end

    context "without a last name" do
      let(:name) { described_class.new(first_name: "John") }

      it "returns nil" do
        expect(output).to be_nil
      end
    end
  end

  describe "#middle_initial" do
    let(:output) { name.middle_initial }

    context "with a middle name" do
      let(:name) { described_class.new(first_name: "John", middle_name: "Andrew", last_name: "Smith") }

      it "returns its first letter" do
        expect(output).to eq("A")
      end
    end

    context "with a middle name and an initial" do
      let(:name) { described_class.new(first_name: "Mary", middle_name: "Ann B.", last_name: "Smith") }

      it "returns only the first letter" do
        expect(output).to eq("A")
      end
    end

    context "with a hyphenated first name and a middle name" do
      let(:name) { described_class.new(first_name: "Mary-Kate", middle_name: "Ann", last_name: "Smith") }

      it "ignores the first name" do
        expect(output).to eq("A")
      end
    end

    context "without a middle name" do
      let(:name) { described_class.new(first_name: "John", last_name: "Smith") }

      it "returns nil" do
        expect(output).to be_nil
      end
    end
  end

  describe "#middle_initials" do
    let(:output) { name.middle_initials }

    context "with a middle name" do
      let(:name) { described_class.new(first_name: "John", middle_name: "Andrew", last_name: "Smith") }

      it "returns its first letter" do
        expect(output).to eq("A")
      end
    end

    context "with a middle name and an initial" do
      let(:name) { described_class.new(first_name: "Mary", middle_name: "Ann B.", last_name: "Smith") }

      it "returns both letters" do
        expect(output).to eq("AB")
      end
    end

    context "with a particle in the middle name" do
      let(:name) { described_class.new(first_name: "Elena", middle_name: "Maria de Souza", last_name: "Medeiros") }

      it "includes the particle" do
        expect(output).to eq("MDS")
      end
    end

    context "with an accented middle name" do
      let(:name) { described_class.new(first_name: "Ana", middle_name: "Élise", last_name: "Smith") }

      it "removes the accent" do
        expect(output).to eq("E")
      end
    end

    context "with a hyphenated middle name" do
      let(:name) { described_class.new(first_name: "Mary", middle_name: "Anne-Marie", last_name: "Smith") }

      it "returns a letter for each side of the hyphen" do
        expect(output).to eq("AM")
      end
    end

    context "with a hyphenated first name and a middle name" do
      let(:name) { described_class.new(first_name: "Mary-Kate", middle_name: "Ann", last_name: "Smith") }

      it "ignores the first name" do
        expect(output).to eq("A")
      end
    end

    context "with a hyphenated first name and no middle name" do
      let(:name) { described_class.new(first_name: "Mary-Kate", last_name: "Smith") }

      it "returns nil" do
        expect(output).to be_nil
      end
    end

    context "without a middle name" do
      let(:name) { described_class.new(first_name: "John", last_name: "Smith") }

      it "returns nil" do
        expect(output).to be_nil
      end
    end
  end

  ##############################################################################
  ## Validity and review
  ##############################################################################

  describe "Deciding whether a name can be stored and matched" do
    context "with an ordinary name" do
      let(:name) { Nomenclator.parse("John Smith") }

      it "is valid" do
        expect(name).to be_valid
      end

      it "is not rejected" do
        expect(name).not_to be_rejected
      end

      it "does not require review" do
        expect(name).to have_attributes(review_required?: false)
      end

      it "is matchable" do
        expect(name).to be_matchable
      end
    end

    context "with a newborn placeholder" do
      let(:name) { Nomenclator.parse("Baby Boy Smith") }

      it "is valid" do
        expect(name).to be_valid
      end

      it "is not rejected" do
        expect(name).not_to be_rejected
      end

      it "requires review" do
        expect(name).to have_attributes(review_required?: true)
      end

      it "is not matchable" do
        expect(name).not_to be_matchable
      end
    end

    context "with a possible placeholder" do
      let(:name) { Nomenclator.parse("John Doe") }

      it "is valid" do
        expect(name).to be_valid
      end

      it "is not rejected" do
        expect(name).not_to be_rejected
      end

      it "requires review" do
        expect(name).to have_attributes(review_required?: true)
      end

      it "is matchable" do
        expect(name).to be_matchable
      end
    end

    context "with an incomplete name" do
      let(:name) { Nomenclator.parse("Smith") }

      it "is valid" do
        expect(name).to be_valid
      end

      it "is not rejected" do
        expect(name).not_to be_rejected
      end

      it "requires review" do
        expect(name).to have_attributes(review_required?: true)
      end

      it "is not matchable" do
        expect(name).not_to be_matchable
      end
    end

    context "with an organization" do
      let(:name) { Nomenclator.parse("Acme LLC") }

      it "is not valid" do
        expect(name).not_to be_valid
      end

      it "is rejected" do
        expect(name).to be_rejected
      end

      it "does not require review" do
        expect(name).to have_attributes(review_required?: false)
      end

      it "is not matchable" do
        expect(name).not_to be_matchable
      end
    end

    context "with a test record" do
      let(:name) { Nomenclator.parse("Test Person") }

      it "is not valid" do
        expect(name).not_to be_valid
      end

      it "is rejected" do
        expect(name).to be_rejected
      end

      it "does not require review" do
        expect(name).to have_attributes(review_required?: false)
      end

      it "is not matchable" do
        expect(name).not_to be_matchable
      end
    end

    context "with blank text" do
      let(:name) { Nomenclator.parse("") }

      it "is not valid" do
        expect(name).not_to be_valid
      end

      it "is rejected" do
        expect(name).to be_rejected
      end

      it "does not require review" do
        expect(name).to have_attributes(review_required?: false)
      end

      it "is not matchable" do
        expect(name).not_to be_matchable
      end
    end
  end

  describe "#blank?" do
    context "without any parts" do
      let(:name) { described_class.new }

      it "is true" do
        expect(name).to be_blank
      end
    end

    context "with 'N/A' as the last name" do
      let(:name) { described_class.new(last_name: "N/A") }

      it "is true" do
        expect(name).to be_blank
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Smith") }

      it "is false" do
        expect(name).not_to be_blank
      end
    end

    context "with only a title, a suffix and a credential" do
      let(:name) { described_class.new(titles: ["Dr."], name_suffix: "Jr.", credentials: ["MD"]) }

      it "is true" do
        expect(name).to be_blank
      end
    end
  end

  describe "#present?" do
    context "without any parts" do
      let(:name) { described_class.new }

      it "is false" do
        expect(name).not_to be_present
      end
    end

    context "with nil for every part" do
      let(:name) do
        described_class.new({
          titles: nil,
          first_name: nil,
          preferred_name: nil,
          middle_name: nil,
          last_name: nil,
          name_suffix: nil,
          credentials: nil,
        })
      end

      it "is false" do
        expect(name).not_to be_present
      end
    end

    context "with 'N/A' as the last name" do
      let(:name) { described_class.new(last_name: "N/A") }

      it "is false" do
        expect(name).not_to be_present
      end
    end

    context "with only a title, a suffix and a credential" do
      let(:name) { described_class.new(titles: ["Dr."], name_suffix: "Jr.", credentials: ["MD"]) }

      it "is false" do
        expect(name).not_to be_present
      end
    end

    context "with only a first name" do
      let(:name) { described_class.new(first_name: "John") }

      it "is true" do
        expect(name).to be_present
      end
    end

    context "with only a preferred name" do
      let(:name) { described_class.new(preferred_name: "Bob") }

      it "is true" do
        expect(name).to be_present
      end
    end

    context "with only a middle name" do
      let(:name) { described_class.new(middle_name: "Andrew") }

      it "is true" do
        expect(name).to be_present
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Smith") }

      it "is true" do
        expect(name).to be_present
      end
    end

    context "with a usable name" do
      let(:name) { Nomenclator.parse("John Smith") }

      it "is true for a valid name" do
        expect(name).to be_present.and be_valid
      end
    end

    context "with a placeholder" do
      let(:name) { Nomenclator.parse("Unknown") }

      it "is true for a name that is not valid" do
        expect(name).to have_attributes(present?: true, valid?: false)
      end
    end

    context "with only digits" do
      let(:name) { Nomenclator.parse("12345") }

      it "is true for a name that is not valid" do
        expect(name).to have_attributes(present?: true, valid?: false)
      end
    end

    context "with empty text" do
      let(:name) { Nomenclator.parse("") }

      it "is false for a name that is not valid" do
        expect(name).to have_attributes(present?: false, valid?: false)
      end
    end

    context "with the text 'N/A'" do
      let(:name) { Nomenclator.parse("N/A") }

      it "is false for a name that is not valid" do
        expect(name).to have_attributes(present?: false, valid?: false)
      end
    end

    context "without Active Support" do
      let(:script) do
        <<~RUBY
          require "nomenclator"

          blank_name = Nomenclator::PersonName.new
          name = Nomenclator::PersonName.new(last_name: "Smith")
          print [defined?(ActiveSupport), blank_name.present?, name.present?].inspect
        RUBY
      end

      it "is false without any parts and true with a last name" do
        expect(script).to print_in_a_new_process("[nil, false, true]")
      end
    end
  end

  describe "#organization_name_included?" do
    let(:output) { name.organization_name_included? }

    context "with an organization" do
      let(:name) { Nomenclator.parse("Acme LLC") }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "with a person" do
      let(:name) { Nomenclator.parse("John Smith") }

      it "is false" do
        expect(output).to be(false)
      end
    end
  end

  ##############################################################################
  ## Formats
  ##############################################################################

  describe "#full_name" do
    it "joins the name parts" do
      expect(name.full_name).to eq("John Andrew Smith Jr.")
    end

    context "without any parts" do
      let(:name) { described_class.new }

      it "returns empty text in UTF-8" do
        expect(name.full_name).to eq("").and have_attributes(encoding: Encoding::UTF_8)
      end

      it "returns text that can be changed" do
        expect(name.full_name).not_to be_frozen
      end
    end
  end

  describe "#to_s" do
    it "returns the same text as #full_name" do
      expect(name.to_s).to eq("John Andrew Smith Jr.")
    end
  end

  describe "#formal_name" do
    let(:output) { name.formal_name }

    it "adds the titles without the credentials" do
      expect(output).to eq("Dr. John Andrew Smith Jr.")
    end

    context "with several titles" do
      let(:name) { described_class.new(titles: ["Prof.", "Dr."], first_name: "Ann", last_name: "Lee") }

      it "separates them with spaces" do
        expect(output).to eq("Prof. Dr. Ann Lee")
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Smith") }

      it "leaves no stray punctuation" do
        expect(output).to eq("Smith")
      end
    end
  end

  describe "#informal_first_name" do
    let(:output) { name.informal_first_name }

    context "with every part" do
      let(:name) do
        described_class.new({
          titles: ["Dr."],
          first_name: "William",
          preferred_name: "Bill",
          middle_name: "James",
          last_name: "Carter",
          name_suffix: "Jr.",
          credentials: ["MD"],
        })
      end

      it "uses the preferred name" do
        expect(output).to eq("Bill")
      end
    end

    context "without a preferred name" do
      let(:name) { described_class.new(first_name: "William", last_name: "Carter") }

      it "uses the first name" do
        expect(output).to eq("William")
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Carter") }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end

    context "without any parts" do
      let(:name) { described_class.new }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end
  end

  describe "#informal_short_name" do
    let(:output) { name.informal_short_name }

    context "with every part" do
      let(:name) do
        described_class.new({
          titles: ["Dr."],
          first_name: "William",
          preferred_name: "Bill",
          middle_name: "James",
          last_name: "Carter",
          name_suffix: "Jr.",
          credentials: ["MD"],
        })
      end

      it "uses the preferred name and the last initial" do
        expect(output).to eq("Bill C.")
      end
    end

    context "without a preferred name" do
      let(:name) { described_class.new(first_name: "William", last_name: "Carter") }

      it "uses the first name" do
        expect(output).to eq("William C.")
      end
    end

    context "without a last name" do
      let(:name) { described_class.new(first_name: "William") }

      it "leaves out the period" do
        expect(output).to eq("William")
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Carter") }

      it "uses only the last initial" do
        expect(output).to eq("C.")
      end
    end

    context "without any parts" do
      let(:name) { described_class.new }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end
  end

  describe "#informal_standard_name" do
    let(:output) { name.informal_standard_name }

    context "with every part" do
      let(:name) do
        described_class.new({
          titles: ["Dr."],
          first_name: "William",
          preferred_name: "Bill",
          middle_name: "James",
          last_name: "Carter",
          name_suffix: "Jr.",
          credentials: ["MD"],
        })
      end

      it "uses the preferred name and last name" do
        expect(output).to eq("Bill Carter")
      end
    end

    context "without a preferred name" do
      let(:name) { described_class.new(first_name: "William", last_name: "Carter") }

      it "uses the first name" do
        expect(output).to eq("William Carter")
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Carter") }

      it "leaves no stray space or punctuation" do
        expect(output).to eq("Carter")
      end
    end

    context "without any parts" do
      let(:name) { described_class.new }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end
  end

  describe "#standard_name" do
    let(:output) { name.standard_name }

    context "with every part" do
      let(:name) do
        described_class.new({
          titles: ["Dr."],
          first_name: "William",
          preferred_name: "Bill",
          middle_name: "James",
          last_name: "Carter",
          name_suffix: "Jr.",
          credentials: ["MD"],
        })
      end

      it "uses the first name and last name" do
        expect(output).to eq("William Carter")
      end
    end

    context "with a first name of two words" do
      let(:name) { described_class.new(first_name: "Mary Ann", last_name: "Smith") }

      it "uses the whole first name" do
        expect(output).to eq("Mary Ann Smith")
      end
    end

    context "with two words parsed from the :first_name field" do
      let(:name) { Nomenclator.parse(first_name: "MARY ANN", last_name: "SMITH") }

      it "uses the whole first name" do
        expect(output).to eq("Mary Ann Smith")
      end
    end

    context "with two words and a middle initial parsed from the :first_name field" do
      let(:name) { Nomenclator.parse(first_name: "MARY ANN B", last_name: "SMITH") }

      it "leaves out only the middle initial" do
        expect(output).to eq("Mary Ann Smith")
      end
    end

    context "without a last name" do
      let(:name) { described_class.new(first_name: "William") }

      it "leaves no stray space" do
        expect(output).to eq("William")
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Carter") }

      it "leaves no stray space or punctuation" do
        expect(output).to eq("Carter")
      end
    end

    context "without any parts" do
      let(:name) { described_class.new }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end
  end

  describe "#full_name_with_middle_initial" do
    let(:output) { name.full_name_with_middle_initial }

    context "with every part" do
      let(:name) do
        described_class.new({
          titles: ["Dr."],
          first_name: "William",
          preferred_name: "Bill",
          middle_name: "James",
          last_name: "Carter",
          name_suffix: "Jr.",
          credentials: ["MD"],
        })
      end

      it "shortens the middle name" do
        expect(output).to eq("William J. Carter Jr.")
      end
    end

    context "without a middle name" do
      let(:name) { described_class.new(first_name: "William", last_name: "Carter") }

      it "leaves out the period" do
        expect(output).to eq("William Carter")
      end
    end

    context "with two middle names" do
      let(:name) { described_class.new(first_name: "John", middle_name: "Andrew B.", last_name: "Smith") }

      it "uses only the first middle initial" do
        expect(output).to eq("John A. Smith")
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Carter") }

      it "leaves no stray space or punctuation" do
        expect(output).to eq("Carter")
      end
    end

    context "without any parts" do
      let(:name) { described_class.new }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end
  end

  describe "#professional_name" do
    let(:output) { name.professional_name }

    context "with every part" do
      let(:name) do
        described_class.new({
          titles: ["Dr."],
          first_name: "William",
          preferred_name: "Bill",
          middle_name: "James",
          last_name: "Carter",
          name_suffix: "Jr.",
          credentials: ["MD"],
        })
      end

      it "adds the titles and credentials" do
        expect(output).to eq("Dr. William James Carter Jr., MD")
      end
    end

    context "with several titles and credentials" do
      let(:name) { described_class.new(titles: ["Prof.", "Dr."], first_name: "Ann", last_name: "Lee", credentials: %w[MD PhD]) }

      it "separates the credentials with commas" do
        expect(output).to eq("Prof. Dr. Ann Lee, MD, PhD")
      end
    end

    context "without credentials" do
      let(:name) { described_class.new(first_name: "William", last_name: "Carter") }

      it "leaves out the comma" do
        expect(output).to eq("William Carter")
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Carter") }

      it "leaves no stray space or punctuation" do
        expect(output).to eq("Carter")
      end
    end

    context "without any parts" do
      let(:name) { described_class.new }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end
  end

  describe "#abbreviated_name" do
    let(:output) { name.abbreviated_name }

    context "with every part" do
      let(:name) do
        described_class.new({
          titles: ["Dr."],
          first_name: "William",
          preferred_name: "Bill",
          middle_name: "James",
          last_name: "Carter",
          name_suffix: "Jr.",
          credentials: ["MD"],
        })
      end

      it "shortens the first name" do
        expect(output).to eq("W. Carter")
      end
    end

    context "with a first name of two words" do
      let(:name) { described_class.new(first_name: "Mary Ann", last_name: "Smith") }

      it "uses only the first letter" do
        expect(output).to eq("M. Smith")
      end
    end

    context "with an accented first name" do
      let(:name) { described_class.new(first_name: "Élodie", last_name: "Smith") }

      it "removes the accent from the initial" do
        expect(output).to eq("E. Smith")
      end
    end

    context "without a last name" do
      let(:name) { described_class.new(first_name: "William") }

      it "keeps the period" do
        expect(output).to eq("W.")
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Carter") }

      it "leaves no stray space or punctuation" do
        expect(output).to eq("Carter")
      end
    end

    context "without any parts" do
      let(:name) { described_class.new }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end
  end

  describe "#citation_name" do
    let(:output) { name.citation_name }

    context "with every part" do
      let(:name) do
        described_class.new({
          titles: ["Dr."],
          first_name: "William",
          preferred_name: "Bill",
          middle_name: "James",
          last_name: "Carter",
          name_suffix: "Jr.",
          credentials: ["MD"],
        })
      end

      it "puts the last name first and leaves out periods" do
        expect(output).to eq("Carter WJ Jr")
      end
    end

    context "without a middle name" do
      let(:name) { described_class.new(first_name: "William", last_name: "Carter", name_suffix: "Jr.") }

      it "leaves no stray space" do
        expect(output).to eq("Carter W Jr")
      end
    end

    context "without a first name" do
      let(:name) { described_class.new(middle_name: "James", last_name: "Carter") }

      it "keeps the space before the middle initial" do
        expect(output).to eq("Carter J")
      end
    end

    context "with a numeral as the suffix" do
      let(:name) { described_class.new(first_name: "William", last_name: "Carter", name_suffix: "III") }

      it "keeps the suffix as it is" do
        expect(output).to eq("Carter W III")
      end
    end

    context "with only a last name and suffix" do
      let(:name) { described_class.new(last_name: "Carter", name_suffix: "Jr.") }

      it "keeps one space between them" do
        expect(output).to eq("Carter Jr")
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Carter") }

      it "leaves no stray space or punctuation" do
        expect(output).to eq("Carter")
      end
    end

    context "without any parts" do
      let(:name) { described_class.new }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end

    context "with unbroken initials as the first name" do
      let(:name) { Nomenclator.parse_fields(first_name: "TJ", last_name: "Smith") }

      it "uses only the first one" do
        expect(output).to eq("Smith T")
      end
    end

    context "with initials and periods in the :first_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "T.J.", last_name: "Smith") }

      it "uses only the first one" do
        expect(output).to eq("Smith T")
      end
    end

    context "with initials and a space in the :first_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "T J", last_name: "Smith") }

      it "uses only the first one" do
        expect(output).to eq("Smith T")
      end
    end
  end

  describe "#sorted_name" do
    let(:output) { name.sorted_name }

    context "with every part" do
      let(:name) do
        described_class.new({
          titles: ["Dr."],
          first_name: "William",
          preferred_name: "Bill",
          middle_name: "James",
          last_name: "Carter",
          name_suffix: "Jr.",
          credentials: ["MD"],
        })
      end

      it "puts the last name first and the suffix last" do
        expect(output).to eq("Carter, William James, Jr.")
      end
    end

    context "without a first name" do
      let(:name) { described_class.new(middle_name: "James", last_name: "Carter") }

      it "keeps the comma before the middle name" do
        expect(output).to eq("Carter, James")
      end
    end

    context "without a middle name" do
      let(:name) { described_class.new(first_name: "William", last_name: "Carter", name_suffix: "Jr.") }

      it "keeps both commas" do
        expect(output).to eq("Carter, William, Jr.")
      end
    end

    context "with only a last name and suffix" do
      let(:name) { described_class.new(last_name: "Carter", name_suffix: "Jr.") }

      it "keeps one comma" do
        expect(output).to eq("Carter, Jr.")
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Carter") }

      it "leaves no stray space or punctuation" do
        expect(output).to eq("Carter")
      end
    end

    context "without any parts" do
      let(:name) { described_class.new }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end
  end

  describe "#informal_sorted_name" do
    let(:output) { name.informal_sorted_name }

    context "with every part" do
      let(:name) do
        described_class.new({
          titles: ["Dr."],
          first_name: "William",
          preferred_name: "Bill",
          middle_name: "James",
          last_name: "Carter",
          name_suffix: "Jr.",
          credentials: ["MD"],
        })
      end

      it "puts the last name before the preferred name" do
        expect(output).to eq("Carter, Bill")
      end
    end

    context "without a preferred name" do
      let(:name) { described_class.new(first_name: "William", last_name: "Carter") }

      it "uses the first name" do
        expect(output).to eq("Carter, William")
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Carter") }

      it "leaves no stray space or punctuation" do
        expect(output).to eq("Carter")
      end
    end

    context "without any parts" do
      let(:name) { described_class.new }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end
  end

  describe "#informal_sorted_name_with_suffix" do
    let(:output) { name.informal_sorted_name_with_suffix }

    context "with every part" do
      let(:name) do
        described_class.new({
          titles: ["Dr."],
          first_name: "William",
          preferred_name: "Bill",
          middle_name: "James",
          last_name: "Carter",
          name_suffix: "Jr.",
          credentials: ["MD"],
        })
      end

      it "adds the suffix last" do
        expect(output).to eq("Carter, Bill, Jr.")
      end
    end

    context "without a preferred name" do
      let(:name) { described_class.new(first_name: "William", last_name: "Carter", name_suffix: "Jr.") }

      it "uses the first name" do
        expect(output).to eq("Carter, William, Jr.")
      end
    end

    context "without a suffix" do
      let(:name) { described_class.new(first_name: "William", last_name: "Carter") }

      it "leaves no stray comma" do
        expect(output).to eq("Carter, William")
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Carter") }

      it "leaves no stray space or punctuation" do
        expect(output).to eq("Carter")
      end
    end

    context "without any parts" do
      let(:name) { described_class.new }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end
  end

  describe "#preferred_name_and_last_name" do
    let(:output) { name.preferred_name_and_last_name }

    it "uses the preferred name" do
      expect(output).to eq("Jack Smith")
    end

    context "without a preferred name" do
      let(:name) { described_class.new(first_name: "John", last_name: "Smith") }

      it "uses the first name" do
        expect(output).to eq("John Smith")
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Smith") }

      it "leaves no stray space" do
        expect(output).to eq("Smith")
      end
    end
  end

  describe "#salutation" do
    context "without a :style" do
      let(:output) { name.salutation }

      it "uses the title and last name" do
        expect(output).to eq("Dr. Smith")
      end

      context "with several titles" do
        let(:name) { described_class.new(titles: ["Prof.", "Dr."], last_name: "Smith") }

        it "uses every title" do
          expect(output).to eq("Prof. Dr. Smith")
        end
      end

      context "without a title" do
        let(:name) { described_class.new(first_name: "William", last_name: "Carter") }

        it "uses 'Mx.'" do
          expect(output).to eq("Mx. Carter")
        end
      end

      context "with a title and no last name" do
        let(:name) { described_class.new(titles: ["Dr."], first_name: "William") }

        it "keeps the real title instead of returning empty text or the full name" do
          expect(output).to eq("Dr.")
        end
      end

      context "without a title or a last name" do
        let(:name) { described_class.new(first_name: "William") }

        it "does not return 'Mx.' alone" do
          expect(output).to eq("")
        end
      end

      context "without any parts" do
        let(:name) { described_class.new }

        it "returns empty text" do
          expect(output).to eq("")
        end
      end
    end

    context "when :style is 'formal'" do
      let(:output) { name.salutation(:formal) }

      it "uses the title and last name" do
        expect(output).to eq("Dr. Smith")
      end

      context "without a title" do
        let(:name) { described_class.new(first_name: "John", last_name: "Smith") }

        it "uses the full name without guessing a title" do
          expect(output).to eq("John Smith")
        end
      end

      context "without a last name" do
        let(:name) { described_class.new(titles: ["Dr."], first_name: "John") }

        it "uses the full name" do
          expect(output).to eq("John")
        end
      end
    end

    context "when :style is 'informal'" do
      let(:output) { name.salutation(:informal) }

      it "uses the preferred name" do
        expect(output).to eq("Jack")
      end

      context "without a preferred name" do
        let(:name) { described_class.new(first_name: "John", last_name: "Smith") }

        it "uses the first name" do
          expect(output).to eq("John")
        end
      end

      context "without a preferred name or a first name" do
        let(:name) { described_class.new(last_name: "Smith") }

        it "uses the full name" do
          expect(output).to eq("Smith")
        end
      end
    end

    context "when :style is unknown" do
      let(:output) { name.salutation(:casual) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unknown salutation style: :casual")
      end
    end
  end

  describe "#format_as" do
    context "with part names" do
      let(:output) { name.format_as("%{last_name}, %{first_name}") }

      it "fills in the parts" do
        expect(output).to eq("Smith, John")
      end
    end

    context "with part aliases" do
      let(:output) { name.format_as("%{last}, %{given}") }

      it "fills in the parts" do
        expect(output).to eq("Smith, John")
      end
    end

    context "with :title_suffix" do
      let(:name) { described_class.new(last_name: "Smith", credentials: %w[MD PhD]) }
      let(:output) { name.format_as("%{surname}, %{title_suffix}") }

      it "joins the :credentials" do
        expect(output).to eq("Smith, MD, PhD")
      end
    end

    context "with :titles and :credentials" do
      let(:name) { described_class.new(titles: ["Dr.", "Prof."], last_name: "Smith", credentials: %w[MD PhD]) }
      let(:output) { name.format_as("%{titles} %{last_name}, %{credentials}") }

      it "joins each list" do
        expect(output).to eq("Dr. Prof. Smith, MD, PhD")
      end
    end

    context "with a missing part" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{first_name} %{last_name}") }

      it "leaves only the part blank" do
        expect(output).to eq("John ")
      end
    end

    context "with a missing part in a list" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as(["%{first_name}", " %{last_name}"]) }

      it "leaves out the piece with the part" do
        expect(output).to eq("John")
      end
    end

    context "with the first part of a list missing" do
      let(:name) { described_class.new(last_name: "Smith") }
      let(:output) { name.format_as(["%{first_name}", " %{last_name}"]) }

      it "leaves out the space before the next one" do
        expect(output).to eq("Smith")
      end
    end

    context "with a missing part and a value for it" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{first_name} %{last_name}", last_name: "Unknown") }

      it "uses the value" do
        expect(output).to eq("John Unknown")
      end
    end

    context "with a missing part and a value for its alias" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{first_name} %{last_name}", surname: "Unknown") }

      it "uses the value" do
        expect(output).to eq("John Unknown")
      end
    end

    context "with a missing part's alias in the template and a value for the part" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{first} %{surname}", last_name: "Unknown") }

      it "uses the value" do
        expect(output).to eq("John Unknown")
      end
    end

    context "with missing :titles and a value for them" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{titles} %{first_name}", titles: "Friend") }

      it "uses the value" do
        expect(output).to eq("Friend John")
      end
    end

    context "with missing :credentials and a value for them" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{first_name}, %{credentials}", credentials: "Guest") }

      it "uses the value" do
        expect(output).to eq("John, Guest")
      end
    end

    context "with missing :titles and :credentials" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{titles}%{first_name}%{credentials}") }

      it "leaves them out" do
        expect(output).to eq("John")
      end
    end

    context "with a value for a part that is present" do
      let(:output) { name.format_as("%{first_name} %{last_name}", last_name: "Jones") }

      it "uses the value instead of the part" do
        expect(output).to eq("John Jones")
      end
    end

    context "with a string key for a part that is present" do
      let(:output) { name.format_as("%{first_name} %{last_name}", { "last_name" => "Jones" }) }

      it "uses the value instead of the part" do
        expect(output).to eq("John Jones")
      end
    end

    context "with nil for a part that is present" do
      let(:output) { name.format_as(["%{first_name}", " <%{last_name}>"], last_name: nil) }

      it "leaves out the part and the text around it" do
        expect(output).to eq("John")
      end
    end

    context "with a list for :credentials" do
      let(:output) { name.format_as("%{last_name}, %{credentials}", credentials: %w[RN PhD]) }

      it "joins the list" do
        expect(output).to eq("Smith, RN, PhD")
      end
    end

    context "with a value for a part and its initial in the template" do
      let(:output) { name.format_as("%{first_initial}. %{last_name}", first_name: "Peter") }

      it "uses the initial of the value" do
        expect(output).to eq("P. Smith")
      end
    end

    context "with brackets in a value for a part" do
      let(:output) { name.format_as("%{first_name} %{last_name}", first_name: "[REDACTED]") }

      it "prints the value as it is" do
        expect(output).to eq("[REDACTED] Smith")
      end
    end

    context "with a number for a part" do
      let(:output) { name.format_as("%{first_name} %{last_name}", last_name: 12) }

      it "fills in the number" do
        expect(output).to eq("John 12")
      end
    end

    context "with only spaces for a part that is present" do
      let(:output) { name.format_as(["%{first_name}", " (%{last_name})"], last_name: " ") }

      it "leaves out the part and the brackets around it" do
        expect(output).to eq("John")
      end
    end

    context "with blank text in a list for :titles" do
      let(:output) { name.format_as("%{titles} %{last_name}", titles: ["Prof.", nil, " ", "Dr."]) }

      it "leaves it out of the list" do
        expect(output).to eq("Prof. Dr. Smith")
      end
    end

    context "with values for the parts and every kind of initial in the template" do
      let(:output) { name.format_as("%{first_initial}/%{first_initials}/%{middle_initial}/%{middle_initials}/%{last_initial}", first_name: "Mary Ann", middle_name: "Jane Kay", last_name: "Élan") }

      it "uses the initials of the values" do
        expect(output).to eq("M/MA/J/JK/E")
      end
    end

    context "with Windows-1252 bytes in a value for a part and its initial in the template" do
      let(:output) { name.format_as("%{first_initial}. %{last_name}", first_name: "\xC9lodie") }

      it "uses the first letter without its accent" do
        expect(output).to eq("E. Smith")
      end
    end

    context "with a value for :name_suffix and :name_suffix_without_period in the template" do
      let(:output) { name.format_as("%{last_name} %{name_suffix_without_period}", name_suffix: "Sr.") }

      it "prints the value without its period" do
        expect(output).to eq("Smith Sr")
      end
    end

    context "with a value for one part and another that was read before the configuration changed" do
      let!(:name) { described_class.new(first_name: "John", last_name: "Smith", name_suffix: "Jr.") }
      let(:output) { name.format_as("%{full_name}", last_name: "Jones") }

      before { Nomenclator.configure { |config| config.add_suffixes("Jr") } }

      it "does not change the other part" do
        expect(output).to eq("John Jones Jr.")
      end
    end

    context "with a value for a part and a format in the template" do
      let(:output) { name.format_as("%{full_name}", last_name: "Jones") }

      it "uses the value in the format" do
        expect(output).to eq("John Andrew Jones Jr.")
      end
    end

    context "with a format in the template" do
      let(:output) { name.format_as("%{informal_standard_name} (%{initials})") }

      it "fills in the format" do
        expect(output).to eq("Jack Smith (JAS)")
      end
    end

    context "with the other names of formats in the template" do
      let(:output) { name.format_as("%{first_name_and_last_name} / %{preferred_name_and_last_name} / %{sortable_name} / %{to_s}") }

      it "fills in the formats" do
        expect(output).to eq("John Smith / Jack Smith / Smith, John Andrew, Jr. / John Andrew Smith Jr.")
      end
    end

    context "with a value for a format and its other name in the template" do
      let(:output) { name.format_as("%{sortable_name}", sorted_name: "XYZ") }

      it "uses the value instead of the format" do
        expect(output).to eq("XYZ")
      end
    end

    context "with a value for the other name of a format" do
      let(:output) { name.format_as("%{sorted_name} / %{sortable_name}", sortable_name: "XYZ") }

      it "uses the value under both names" do
        expect(output).to eq("XYZ / XYZ")
      end
    end

    context "with a value for a format" do
      let(:output) { name.format_as("%{initials}: %{last_name}", initials: "XYZ") }

      it "uses the value instead of the format" do
        expect(output).to eq("XYZ: Smith")
      end
    end

    context "with a value for :fallback_title" do
      let(:name) { described_class.new(last_name: "Smith") }
      let(:output) { name.format_as(["%{titles || fallback_title}", " %{last_name}"], fallback_title: "Friend") }

      it "uses the value instead of the configured title" do
        expect(output).to eq("Friend Smith")
      end
    end

    context "with a value for :fallback_title and none of the parts" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as(["%{titles || fallback_title}", " %{last_name}"], fallback_title: "Friend") }

      it "prints the value alone" do
        expect(output).to eq("Friend")
      end
    end

    context "with a value for :fallback_title and a format in the template" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{salutation}", fallback_title: "Friend") }

      it "prints the value alone" do
        expect(output).to eq("Friend")
      end
    end

    context "with a value for a format that has only text in quotes for its missing part" do
      let(:name) { described_class.new }
      let(:output) { name.format_as(["%{greeting}", " %{last_name}"], greeting: "Friend") }

      before { Nomenclator.configure { |config| config.add_formats(greeting: '%{first_name || "Guest"}') } }

      it "prints the value" do
        expect(output).to eq("Friend")
      end
    end

    context "with the other name of a format in a list" do
      let(:name) { described_class.new }
      let(:output) { name.format_as(["%{first_name_and_last_name}", " %{credentials}"]) }

      before { Nomenclator.configure { |config| config.add_formats(standard_name: '%{first_name || "Guest"}') } }

      it "does not return the text in quotes alone" do
        expect(output).to eq("")
      end
    end

    context "with only :fallback_title in the template" do
      let(:output) { name.format_as(["%{fallback_title}"]) }

      it "does not return the configured title alone" do
        expect(output).to eq("")
      end

      context "with a value for it" do
        let(:output) { name.format_as(["%{fallback_title}"], fallback_title: "Friend") }

        it "prints the value" do
          expect(output).to eq("Friend")
        end
      end

      context "with nil for it" do
        let(:output) { name.format_as(["%{fallback_title}"], fallback_title: nil) }

        it "returns empty text" do
          expect(output).to eq("")
        end
      end
    end

    context "with a value after :fallback_title that cannot be converted to text" do
      let(:name) { described_class.new(last_name: "Smith") }
      let(:email) { Class.new { def to_s = raise("The value is not used") }.new }
      let(:output) { name.format_as(["%{titles || fallback_title || email}", " %{last_name}"], email: email) }

      it "does not convert it" do
        expect(output).to eq("Mx. Smith")
      end
    end

    context "with a value after :fallback_title and none of the parts" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as(["%{titles || fallback_title || email}", " %{last_name}"], email: "john@example.com") }

      it "does not return the configured title alone" do
        expect(output).to eq("")
      end
    end

    context "with text in quotes for a part that is present" do
      let(:output) { name.format_as('%{last_name || "Unknown"}, %{first_name}') }

      it "uses the part" do
        expect(output).to eq("Smith, John")
      end
    end

    context "with text in quotes for a missing part" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as('%{last_name || "Unknown"}, %{first_name}') }

      it "uses the text" do
        expect(output).to eq("Unknown, John")
      end
    end

    context "with a value that is not a part" do
      let(:output) { name.format_as("%{first_name} <%{email}>", email: "j%ohn@example.com") }

      it "fills in the value" do
        expect(output).to eq("John <j%ohn@example.com>")
      end
    end

    context "with capital letters in the name of a value" do
      let(:output) { name.format_as("%{first_name} <%{EMAIL}> %{roomNumber}", EMAIL: "john@example.com", roomNumber: 12) }

      it "fills in the values" do
        expect(output).to eq("John <john@example.com> 12")
      end
    end

    context "with punctuation, a number or an accent in the name of a value" do
      let(:output) { name.format_as("%{email-address} %{_id} %{2nd} %{größe}", "email-address": "john@example.com", _id: 7, "2nd": "B", größe: "L") }

      it "fills in the values" do
        expect(output).to eq("john@example.com 7 B L")
      end
    end

    context "with a space in the name of a value" do
      let(:output) { name.format_as("%{ email address || first_name }", "email address" => "john@example.com") }

      it "fills in the value" do
        expect(output).to eq("john@example.com")
      end
    end

    context "with capital letters in the name of a value after a missing part" do
      let(:name) { described_class.new(last_name: "Smith") }
      let(:output) { name.format_as('%{first_name||EMAIL || "Guest"} %{last_name}', EMAIL: "john@example.com") }

      it "fills in the value" do
        expect(output).to eq("john@example.com Smith")
      end
    end

    context "with one vertical bar between two names" do
      let(:output) { name.format_as("%{first_name | last_name}") }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Invalid placeholder %{first_name | last_name} in the format: %{first_name | last_name}")
      end
    end

    context "with hundreds of brackets and quotation marks in the template" do
      let(:template) { "%{first_name} #{'("a" ' * 400}" }

      it "takes less than half a second" do
        expect { name.format_as(template) }.to finish_within_seconds(0.5)
      end
    end

    context "with thousands of pieces" do
      let(:template) { ["%{first_name}", *[" (%{middle_name})", ",", " guest"] * 2000] }

      it "takes less than half a second" do
        expect { name.format_as(template) }.to finish_within_seconds(0.5)
      end
    end

    context "with a number that is not a part" do
      let(:output) { name.format_as("%{last_name} #%{room}", room: 12) }

      it "fills in the number" do
        expect(output).to eq("Smith #12")
      end
    end

    context "with nil for a value in a single text" do
      let(:output) { name.format_as("%{first_name} <%{email}>", email: nil) }

      it "leaves only the value blank" do
        expect(output).to eq("John <>")
      end
    end

    context "with nil for a value that is not a part" do
      let(:output) { name.format_as(["%{first_name}", " <%{email}>"], email: nil) }

      it "leaves out the value and the brackets around it" do
        expect(output).to eq("John")
      end
    end

    context "with empty text for a value that is not a part" do
      let(:output) { name.format_as(["%{first_name}", " <%{email}>"], email: "") }

      it "leaves out the value and the brackets around it" do
        expect(output).to eq("John")
      end
    end

    context "with only spaces for a value that is not a part" do
      let(:output) { name.format_as(["%{first_name}", " <%{email}>"], email: " \u00A0") }

      it "leaves out the value and the brackets around it" do
        expect(output).to eq("John")
      end
    end

    context "with invalid bytes in a value that is not a part" do
      let(:output) { name.format_as("%{first_name} <%{email}>", email: "\xFF") }

      it "fills in the value as it is" do
        expect(output).to eq("John <\xFF>")
      end
    end

    context "with only a value that is not a part" do
      let(:name) { described_class.new(last_name: "Smith") }
      let(:output) { name.format_as(["%{first_name}", " <%{email}>"], email: "john@example.com") }

      it "fills in the value" do
        expect(output).to eq("<john@example.com>")
      end
    end

    context "without any of the values" do
      let(:name) { described_class.new(last_name: "Smith") }
      let(:output) { name.format_as(["%{first_name}", " <%{email}>"], email: nil) }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end

    context "with a period after a title that ends with one" do
      let(:output) { name.format_as("%{titles}. %{last_name}") }

      it "prints one period" do
        expect(output).to eq("Dr. Smith")
      end
    end

    context "with a percent sign in the template" do
      let(:output) { name.format_as("%{first_name}: 100%") }

      it "keeps it" do
        expect(output).to eq("John: 100%")
      end
    end

    context "with an unknown name in the template" do
      let(:output) { name.format_as("%{maiden_name}") }

      it "raises a KeyError exception" do
        expect { output }.to raise_error(KeyError, "key{maiden_name} not found")
      end
    end

    context "with an unknown name after a part that is present" do
      let(:output) { name.format_as("%{first_name || maiden_name}") }

      it "raises a KeyError exception" do
        expect { output }.to raise_error(KeyError, "key{maiden_name} not found")
      end
    end

    context "with a value after a part that is present" do
      let(:email) { instance_double(URI::MailTo, to_s: "mailto:john@example.com") }
      let!(:output) { name.format_as("%{first_name || email}", email: email) }

      it "uses the part" do
        expect(output).to eq("John")
      end

      it "does not convert the value to text" do
        expect(email).not_to have_received(:to_s)
      end
    end

    context "with the name of another method in the template" do
      let(:output) { name.format_as("%{inspect}") }

      it "raises a KeyError exception" do
        expect { output }.to raise_error(KeyError, "key{inspect} not found")
      end
    end

    context "without a placeholder in the template" do
      let(:output) { name.format_as("John") }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected a placeholder such as %{first_name} in the format: John")
      end
    end

    context "with a value for a format and its other name" do
      let(:output) { name.format_as("%{sorted_name}", sorted_name: "A", sortable_name: "B") }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "More than one value for the format: sorted_name")
      end
    end

    context "with a value for a part and its alias" do
      let(:output) { name.format_as("%{last_name}", last_name: "A", surname: "B") }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "More than one value for the name part: last_name")
      end
    end
  end

  describe "#to_ascii" do
    let(:output) { name.to_ascii }

    context "with accents" do
      let(:name) { described_class.new(first_name: "José", last_name: "Núñez") }

      before { name.to_ascii }

      it "removes them" do
        expect(output).to have_attributes(first_name: "Jose", last_name: "Nunez")
      end

      it "leaves the original name alone" do
        expect(name).to have_attributes(first_name: "José", last_name: "Núñez")
      end
    end

    context "with letters that have no accent to remove" do
      let(:name) { described_class.new(first_name: "Søren", last_name: "Weiß") }

      it "spells them with ASCII letters" do
        expect(output).to have_attributes(first_name: "Soren", last_name: "Weiss")
      end
    end

    context "with letters that have a stroke" do
      let(:name) { described_class.new(first_name: "Ħanna", last_name: "Ŧåhkå") }

      it "spells them with ASCII letters" do
        expect(output).to have_attributes(first_name: "Hanna", last_name: "Tahka")
      end
    end

    context "with an Azerbaijani schwa" do
      let(:name) { described_class.new(first_name: "Əli", last_name: "Məmmədov") }

      it "spells it with the letter A" do
        expect(output).to have_attributes(first_name: "Ali", last_name: "Mammadov")
      end
    end

    context "with letters from West African alphabets" do
      let(:name) { described_class.new(first_name: "Ɛkua", last_name: "Ɓaŋura") }

      it "spells them with ASCII letters" do
        expect(output).to have_attributes(first_name: "Ekua", last_name: "Banura")
      end
    end

    context "with a Dutch IJ ligature" do
      let(:name) { described_class.new(first_name: "Anna", last_name: "Ĳsbrand") }

      it "spells it with two letters" do
        expect(output).to have_attributes(first_name: "Anna", last_name: "IJsbrand")
      end
    end

    context "with a capital sharp S" do
      let(:name) { described_class.new(first_name: "Anna", last_name: "WEIẞ") }

      it "spells it with two letters" do
        expect(output).to have_attributes(first_name: "Anna", last_name: "WEISS")
      end
    end

    context "with credentials and titles" do
      let(:name) { described_class.new(titles: ["Señor"], last_name: "Lee", credentials: ["MD"]) }

      it "converts every part" do
        expect(output).to have_attributes(titles: ["Senor"], credentials: ["MD"])
      end
    end

    context "with a script that has no ASCII form" do
      let(:name) { described_class.new(first_name: "चन्द्रिका", last_name: "Smith") }

      it "leaves the text alone" do
        expect(output).to have_attributes(first_name: "चन्द्रिका", last_name: "Smith")
      end
    end

    context "with a :raw_input" do
      let(:name) { Nomenclator.parse("NÚÑEZ, JOSÉ") }

      it "keeps it as it was" do
        expect(output.raw_input).to eq("NÚÑEZ, JOSÉ")
      end
    end
  end

  describe "#first_name_and_last_name" do
    it "uses only the first name and last name" do
      expect(name.first_name_and_last_name).to eq("John Smith")
    end
  end

  describe "#sortable_name" do
    let(:output) { name.sortable_name }

    it "puts the last name first and the suffix last" do
      expect(output).to eq("Smith, John Andrew, Jr.")
    end

    context "without a first name" do
      let(:name) { described_class.new(last_name: "Smith") }

      it "leaves no stray comma" do
        expect(output).to eq("Smith")
      end
    end
  end

  describe "#to_h" do
    it "returns every part" do
      expect(name.to_h).to eq({
        titles: ["Dr."],
        first_name: "John",
        preferred_name: "Jack",
        middle_name: "Andrew",
        last_name: "Smith",
        name_suffix: "Jr.",
        credentials: ["MD"],
      })
    end
  end

  describe "#as_json" do
    it "returns every part with string keys" do
      expect(name.as_json).to eq({
        "titles" => ["Dr."],
        "first_name" => "John",
        "preferred_name" => "Jack",
        "middle_name" => "Andrew",
        "last_name" => "Smith",
        "name_suffix" => "Jr.",
        "credentials" => ["MD"],
      })
    end
  end

  ##############################################################################
  ## Equality and immutability
  ##############################################################################

  describe "#==" do
    let(:name1) { Nomenclator.parse(input1) }
    let(:name2) { Nomenclator.parse(input2) }

    context "when the same name is written differently" do
      let(:input1) { "SMITH, JOHN" }
      let(:input2) { "John Smith" }

      it "is equal" do
        expect(name1).to eq(name2)
      end
    end

    context "with an object that is not a Person Name but has the same parts" do
      let(:name) { Nomenclator.parse("John Smith") }

      it "is not equal" do
        expect(name).not_to eq(name.to_h)
      end
    end

    context "with an initial and a full first name" do
      let(:input1) { "J. Doe" }
      let(:input2) { "John Doe" }

      it "is not equal" do
        expect(name1).not_to eq(name2)
      end
    end

    context "with a preferred name and a full first name" do
      let(:input1) { "Bob Jones" }
      let(:input2) { "Robert Jones" }

      it "is not equal" do
        expect(name1).not_to eq(name2)
      end
    end

    context "when only the accents differ" do
      let(:input1) { "José García" }
      let(:input2) { "Jose Garcia" }

      it "is not equal" do
        expect(name1).not_to eq(name2)
      end
    end
  end

  describe "#compare" do
    let(:name) { Nomenclator.parse("Bob Jones") }
    let(:output) { name.compare(other_name) }

    context "with another Person Name" do
      let(:other_name) { Nomenclator.parse("Robert Jones") }

      it "returns a Comparison" do
        expect(output).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with text" do
      let(:other_name) { "Robert Jones" }

      it "raises an ArgumentError exception without the text" do
        expect { output }.to raise_error(ArgumentError, "Expected a PersonName, got: String")
      end
    end
  end

  describe "#match?" do
    context "with text" do
      let(:name) { Nomenclator.parse("Bob Jones") }
      let(:output) { name.match?("Robert Jones") }

      it "raises an ArgumentError exception without the text" do
        expect { output }.to raise_error(ArgumentError, "Expected a PersonName, got: String")
      end
    end

    context "with an exact match" do
      let(:name) { Nomenclator.parse("John Smith") }
      let(:other_name) { Nomenclator.parse("SMITH, JOHN") }
      let(:output) { name.match?(other_name) }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "with a likely match" do
      let(:name) { Nomenclator.parse("Bob Jones") }
      let(:other_name) { Nomenclator.parse("Robert Jones") }
      let(:output) { name.match?(other_name) }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "with a possible match" do
      let(:name) { Nomenclator.parse("John Smith") }
      let(:other_name) { Nomenclator.parse("J. Smith") }
      let(:output) { name.match?(other_name) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "with a possible match when :minimum_level is 'possible'" do
      let(:name) { Nomenclator.parse("John Smith") }
      let(:other_name) { Nomenclator.parse("J. Smith") }
      let(:output) { name.match?(other_name, minimum_level: :possible) }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "with a likely match when :minimum_level is 'exact'" do
      let(:name) { Nomenclator.parse("Bob Jones") }
      let(:other_name) { Nomenclator.parse("Robert Jones") }
      let(:output) { name.match?(other_name, minimum_level: :exact) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "with a missing middle initial when :minimum_score is 0.90" do
      let(:name) { Nomenclator.parse("John Smith") }
      let(:other_name) { Nomenclator.parse("John A. Smith") }
      let(:output) { name.match?(other_name, minimum_score: 0.90) }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "with a missing middle initial when :minimum_score is 0.99" do
      let(:name) { Nomenclator.parse("John Smith") }
      let(:other_name) { Nomenclator.parse("John A. Smith") }
      let(:output) { name.match?(other_name, minimum_score: 0.99) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "with a different person" do
      let(:name) { Nomenclator.parse("John Smith") }
      let(:other_name) { Nomenclator.parse("Ann Jones") }
      let(:output) { name.match?(other_name) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "with a different person when :minimum_level is 'possible'" do
      let(:name) { Nomenclator.parse("John Smith") }
      let(:other_name) { Nomenclator.parse("John Jones") }
      let(:output) { name.match?(other_name, minimum_level: :possible) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "with a last name that differs only in case, accents and punctuation" do
      let(:name) { Nomenclator.parse("Ana Núñez-O'Brien") }
      let(:other_name) { Nomenclator.parse("ANA NUNEZ-OBRIEN") }
      let(:output) { name.match?(other_name) }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "with half of a double last name" do
      let(:name) { Nomenclator.parse("Ann Smith-Jones") }
      let(:other_name) { Nomenclator.parse("Ann Jones") }
      let(:output) { name.match?(other_name) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "with half of a double last name when :minimum_level is 'possible'" do
      let(:name) { Nomenclator.parse("Ann Smith-Jones") }
      let(:other_name) { Nomenclator.parse("Ann Jones") }
      let(:output) { name.match?(other_name, minimum_level: :possible) }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "with similar last names" do
      let(:name) { Nomenclator.parse("John Smith") }
      let(:other_name) { Nomenclator.parse("John Smyth") }
      let(:output) { name.match?(other_name) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "with similar last names when :minimum_level is 'possible'" do
      let(:name) { Nomenclator.parse("John Smith") }
      let(:other_name) { Nomenclator.parse("John Smyth") }
      let(:output) { name.match?(other_name, minimum_level: :possible) }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "with different last names when :minimum_level is not a level" do
      let(:name) { Nomenclator.parse("John Smith") }
      let(:other_name) { Nomenclator.parse("John Jones") }
      let(:output) { name.match?(other_name, minimum_level: :certain) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected :minimum_level to be one of :possible, :likely, :exact, got: :certain")
      end
    end

    context "with different last names when :minimum_score is above 1" do
      let(:name) { Nomenclator.parse("John Smith") }
      let(:other_name) { Nomenclator.parse("John Jones") }
      let(:output) { name.match?(other_name, minimum_score: 90) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected :minimum_score to be a number from 0 to 1, got: 90")
      end
    end

    context "with two newborn placeholders when :minimum_score is 0.0" do
      let(:name) { Nomenclator.parse("Baby Boy Smith") }
      let(:other_name) { Nomenclator.parse("Baby Boy Smith") }
      let(:output) { name.match?(other_name, minimum_score: 0.0) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "with a possible match when :minimum_score is 0.80" do
      let(:name) { Nomenclator.parse("John Smith") }
      let(:other_name) { Nomenclator.parse("J. Smith") }
      let(:output) { name.match?(other_name, minimum_score: 0.80) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "with a possible match when :minimum_level is 'possible' and :minimum_score is 0.80" do
      let(:name) { Nomenclator.parse("John Smith") }
      let(:other_name) { Nomenclator.parse("J. Smith") }
      let(:output) { name.match?(other_name, minimum_level: :possible, minimum_score: 0.80) }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "when the other name has only a preferred name" do
      let(:name1) { Nomenclator.parse("John Smith") }
      let(:name2) { Nomenclator.parse("(Bob)") }

      it "is false" do
        expect(name1.match?(name2)).to be(false)
      end
    end
  end

  describe "#match_key" do
    let(:name1) { Nomenclator.parse(input1) }
    let(:name2) { Nomenclator.parse(input2) }

    context "with an apostrophe and an accent" do
      let(:input1) { "O'Brien, JOSÉ" }

      it "is the last name and the first name in plain lowercase letters" do
        expect(name1.match_key).to eq("obrien jose")
      end
    end

    context "when case, accents, punctuation and order differ" do
      let(:input1) { "O'Brien, JOSÉ" }
      let(:input2) { "Jose OBrien" }

      it "is the same" do
        expect(name1.match_key).to eq(name2.match_key)
      end
    end

    context "when only one name has stray capitals" do
      let(:input1) { "JOhn McDONALD" }
      let(:input2) { "John McDonald" }

      it "is the same" do
        expect(name1.match_key).to eq(name2.match_key)
      end
    end

    context "when Greek capitals and lowercase letters differ" do
      let(:input1) { "ΠΑΠΑΣ, ΓΙΩΡΓΟΣ" }
      let(:input2) { "Γιωργος Παπας" }

      it "is the same" do
        expect(name1.match_key).to eq(name2.match_key)
      end
    end

    context "when only one name has a middle name" do
      let(:input1) { "John Andrew Smith" }
      let(:input2) { "John Smith" }

      it "is the same" do
        expect(name1.match_key).to eq(name2.match_key)
      end
    end

    context "when only one name has a title and credentials" do
      let(:input1) { "Dr. Ann Lee, MD" }
      let(:input2) { "Ann Lee" }

      it "is the same" do
        expect(name1.match_key).to eq(name2.match_key)
      end
    end

    context "when a last name has a hyphen or a space" do
      let(:input1) { "Smith-Jones, Ann" }
      let(:input2) { "Smith Jones, Ann" }

      it "is the same" do
        expect(name1.match_key).to eq(name2.match_key)
      end
    end

    context "when a first name has a hyphen or is one word" do
      let(:input1) { "De-Andre Smith" }
      let(:input2) { "DeAndre Smith" }

      it "is the same" do
        expect(name1.match_key).to eq(name2.match_key)
      end
    end

    context "when the last names differ" do
      let(:input1) { "Ann Smith" }
      let(:input2) { "Ann Jones" }

      it "is different" do
        expect(name1.match_key).not_to eq(name2.match_key)
      end
    end

    context "when the first names differ" do
      let(:input1) { "Ann Smith" }
      let(:input2) { "Mary Smith" }

      it "is different" do
        expect(name1.match_key).not_to eq(name2.match_key)
      end
    end

    context "when the first name and middle name are in one part" do
      let(:name1) { described_class.new(first_name: "Mary Ann", last_name: "Smith") }
      let(:input2) { "Mary Ann Smith" }

      it "is the same" do
        expect(name1.match_key).to eq(name2.match_key)
      end
    end

    context "when different first names start with the same letter" do
      let(:input1) { "John Smith" }
      let(:input2) { "James Smith" }

      it "is different" do
        expect(name1.match_key).not_to eq(name2.match_key)
      end
    end

    context "with unbroken initials as the first name" do
      let(:name) { Nomenclator.parse_fields(first_name: "TJ", last_name: "Smith") }

      it "uses only the first one" do
        expect(name.match_key).to eq("smith t")
      end
    end

    context "with initials that are also a title" do
      let(:name) { Nomenclator.parse_fields(first_name: "LT", last_name: "Smith") }

      it "uses only the first one" do
        expect(name.match_key).to eq("smith l")
      end
    end

    context "with 'MD' as the first name" do
      let(:name) { described_class.new(first_name: "MD", last_name: "Smith") }

      it "uses the whole word" do
        expect(name.match_key).to eq("smith md")
      end
    end

    context "with a title as the first name" do
      let(:name) { described_class.new(first_name: "MR", last_name: "Smith") }

      it "uses the whole word" do
        expect(name.match_key).to eq("smith mr")
      end
    end
  end

  describe "Leaving out the :match_key of unmatchable names" do
    context "with a newborn placeholder" do
      let(:name) { Nomenclator.parse("Baby Boy Smith") }

      it "is nil" do
        expect(name.match_key).to be_nil
      end
    end

    context "with an incomplete name" do
      let(:name) { Nomenclator.parse("Smith") }

      it "is nil" do
        expect(name.match_key).to be_nil
      end
    end
  end

  describe "Behaving as an immutable value" do
    it "is frozen" do
      expect(name).to be_frozen
    end

    context "when the fields it was parsed from change" do
      let(:first_name_field) { +"John" }
      let!(:name) { Nomenclator.parse_fields(first_name: first_name_field, last_name: "Smith") }

      before { first_name_field << "ny" }

      it "keeps the original raw input" do
        expect(name.raw_input).to eq({ first_name: "John", last_name: "Smith" })
      end
    end

    context "with two equal names" do
      let(:name1) { described_class.new(first_name: "John", last_name: "Smith") }
      let(:name2) { described_class.new(first_name: "John", last_name: "Smith") }
      let(:unique_names) { [name1, name2].uniq }
      let(:values_by_name) { { name1 => "found" } }

      it "treats them as duplicates" do
        expect(unique_names).to eq([name1])
      end

      it "treats them as the same hash key" do
        expect(values_by_name).to include(name2 => "found")
      end
    end

    context "when a list it was parsed from changes" do
      let(:credentials_field) { ["MD"] }
      let!(:name) { Nomenclator.parse_fields(first_name: "John", last_name: "Smith", credentials: credentials_field) }

      before { credentials_field << "PhD" }

      it "keeps the original raw input" do
        expect(name.raw_input).to eq({ first_name: "John", last_name: "Smith", credentials: ["MD"] })
      end
    end

    context "when a value in a list it was parsed from changes" do
      let(:credential) { +"MD" }
      let!(:name) { Nomenclator.parse_fields(first_name: "John", last_name: "Smith", credentials: [credential]) }

      before { credential << "PhD" }

      it "keeps the original raw input" do
        expect(name.raw_input).to eq({ first_name: "John", last_name: "Smith", credentials: ["MD"] })
      end
    end

    context "with two different names" do
      let(:name1) { described_class.new(first_name: "John", last_name: "Smith") }
      let(:name2) { described_class.new(first_name: "Jack", last_name: "Smith") }

      it "gives them different hashes" do
        expect(name1.hash).not_to eq(name2.hash)
      end
    end
  end

  ##############################################################################
  ## Privacy
  ##############################################################################

  describe "#inspect" do
    let(:output) { name.inspect }

    it "shows every part" do
      expect(output).to eq('#<PersonName titles: ["Dr."], first_name: "John", preferred_name: "Jack", middle_name: "Andrew", last_name: "Smith", name_suffix: "Jr.", credentials: ["MD"]>')
    end

    context "with missing parts" do
      let(:name) { described_class.new(first_name: "John", last_name: "Smith") }

      it "leaves them out" do
        expect(output).to eq('#<PersonName first_name: "John", last_name: "Smith">')
      end
    end

    context "without any parts" do
      let(:name) { described_class.new }

      it "shows only the class" do
        expect(output).to eq("#<PersonName>")
      end
    end

    context "when :filter_inspection is true" do
      before { Nomenclator.configure { |config| config.filter_inspection = true } }

      it "hides the name" do
        expect(output).to eq("#<PersonName [FILTERED]>")
      end
    end
  end

  describe "Reporting an invalid name" do
    let(:output) { Nomenclator.parse!("Smith 12345") }

    it "hides the input from the exception message" do
      expect { output }.to raise_error(Nomenclator::InvalidNameError, "Name is invalid: non_name_content")
    end
  end
end
