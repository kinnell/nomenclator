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
    end
  end

  describe "#to_s" do
    it "returns the same text as #full_name" do
      expect(name.to_s).to eq("John Andrew Smith Jr.")
    end
  end

  describe "#formal_name" do
    let(:output) { name.formal_name }

    it "adds the titles and credentials" do
      expect(output).to eq("Dr. John Andrew Smith Jr., MD")
    end

    context "with several credentials" do
      let(:name) { described_class.new(first_name: "Ann", last_name: "Lee", credentials: %w[MD PhD]) }

      it "separates them with commas" do
        expect(output).to eq("Ann Lee, MD, PhD")
      end
    end

    context "with only a last name" do
      let(:name) { described_class.new(last_name: "Smith") }

      it "leaves no stray punctuation" do
        expect(output).to eq("Smith")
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
    let(:output) { name.salutation(style) }

    context "when :style is 'formal'" do
      let(:style) { :formal }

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
      let(:style) { :informal }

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
      let(:style) { :casual }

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

    context "with a missing part and no fallback" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{first_name} %{last_name}") }

      it "leaves it empty" do
        expect(output).to eq("John ")
      end
    end

    context "with a missing part and a fallback" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{first_name} %{last_name}", last_name: "Unknown") }

      it "uses the fallback" do
        expect(output).to eq("John Unknown")
      end
    end

    context "with a missing part and a fallback for its alias" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{first_name} %{last_name}", surname: "Unknown") }

      it "uses the fallback" do
        expect(output).to eq("John Unknown")
      end
    end

    context "with a missing part's alias in the template and a fallback for the part" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{first} %{surname}", last_name: "Unknown") }

      it "uses the fallback" do
        expect(output).to eq("John Unknown")
      end
    end

    context "with missing :titles and a fallback" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{titles} %{first_name}", titles: "Friend") }

      it "uses the fallback" do
        expect(output).to eq("Friend John")
      end
    end

    context "with missing :credentials and a fallback" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{first_name}, %{credentials}", credentials: "Guest") }

      it "uses the fallback" do
        expect(output).to eq("John, Guest")
      end
    end

    context "with missing :titles and :credentials and no fallback" do
      let(:name) { described_class.new(first_name: "John") }
      let(:output) { name.format_as("%{titles}%{first_name}%{credentials}") }

      it "leaves them empty" do
        expect(output).to eq("John")
      end
    end

    context "with a fallback for a part that is present" do
      let(:output) { name.format_as("%{first_name} %{last_name}", last_name: "Unknown") }

      it "uses the part" do
        expect(output).to eq("John Smith")
      end
    end

    context "with a value that is not a part" do
      let(:output) { name.format_as("%{first_name} <%{email}>", email: "j%ohn@example.com") }

      it "uses the :fallback_values" do
        expect(output).to eq("John <j%ohn@example.com>")
      end
    end

    context "with an unknown name in the template" do
      let(:output) { name.format_as("%{maiden_name}") }

      it "raises a KeyError exception" do
        expect { output }.to raise_error(KeyError, "key{maiden_name} not found")
      end
    end

    context "with a fallback for a part and its alias" do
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
    it "hides the name" do
      expect(name.inspect).to eq("#<PersonName [FILTERED]>")
    end
  end

  describe "Reporting an invalid name" do
    let(:output) { Nomenclator.parse!("Smith 12345") }

    it "hides the input from the exception message" do
      expect { output }.to raise_error(Nomenclator::InvalidNameError, "Name is invalid: non_name_content")
    end
  end
end
