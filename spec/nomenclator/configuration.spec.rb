# frozen_string_literal: true

RSpec.describe Nomenclator::Configuration do
  let(:name) { Nomenclator.parse(input) }

  describe "#add_titles" do
    let(:input) { "Archdeacon Ann Lee" }

    before { Nomenclator.configure { |config| config.add_titles("Archdeacon") } }

    it "recognizes the title" do
      expect(name).to have_attributes(titles: ["Archdeacon"], first_name: "Ann", last_name: "Lee")
    end

    context "with a title that is also a first name" do
      let(:input) { "Justice Marie Smith" }

      before { Nomenclator.configure { |config| config.add_titles("Justice") } }

      it "reads it as a title" do
        expect(name).to have_attributes(titles: ["Justice"], first_name: "Marie", last_name: "Smith")
      end
    end

    context "with a default title that was removed before" do
      let(:input) { "Judge John Smith" }

      before do
        Nomenclator.configure { |config| config.remove_titles("Judge") }
        Nomenclator.configure { |config| config.add_titles("Judge") }
      end

      it "reads it again" do
        expect(name.titles).to eq(["Judge"])
      end
    end
  end

  describe "#remove_titles" do
    let(:input) { "Judge Mary Jones" }

    before { Nomenclator.configure { |config| config.remove_titles("Judge") } }

    it "reads the word as a name" do
      expect(name).to have_attributes(titles: [], first_name: "Judge", middle_name: "Mary", last_name: "Jones")
    end

    context "when it is added again" do
      before { Nomenclator.configure { |config| config.add_titles("Judge") } }

      it "recognizes it" do
        expect(name).to have_attributes(titles: ["Judge"], first_name: "Mary", middle_name: nil, last_name: "Jones")
      end
    end

    context "with a custom word that was added before" do
      let(:input) { "Archdeacon Ann Lee" }

      before do
        Nomenclator.configure { |config| config.add_titles("Archdeacon") }
        Nomenclator.configure { |config| config.remove_titles("Archdeacon") }
      end

      it "reads the word as a name" do
        expect(name).to have_attributes(titles: [], first_name: "Archdeacon", middle_name: "Ann", last_name: "Lee")
      end
    end
  end

  describe "#add_suffixes" do
    before { Nomenclator.configure { |config| config.add_suffixes("Minor") } }

    context "with the suffix after the last name" do
      let(:input) { "John Smith Minor" }

      it "recognizes the suffix" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Minor")
      end
    end

    context "with the suffix after a credential" do
      let(:input) { "John Smith, MD Minor" }

      it "recognizes both" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Minor", credentials: ["MD"])
      end
    end

    context "with the suffix after only one word" do
      let(:input) { "John Minor" }

      it "reads it as the last name" do
        expect(name).to have_attributes(first_name: "John", last_name: "Minor", name_suffix: nil)
      end
    end

    context "with another form of a default suffix" do
      let(:input) { "SMITH, JR JOHN" }

      before { Nomenclator.configure { |config| config.add_suffixes("Jr") } }

      it "uses the configured spelling" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Jr")
      end
    end

    context "with a default suffix that was removed before" do
      let(:input) { "John Smith Jr" }

      before do
        Nomenclator.configure { |config| config.remove_suffixes("Jr") }
        Nomenclator.configure { |config| config.add_suffixes("Jr") }
      end

      it "reads it again" do
        expect(name).to have_attributes(last_name: "Smith", name_suffix: "Jr")
      end
    end

    context "with a word that is also a credential" do
      let(:input) { "John Smith, CPA" }

      before { Nomenclator.configure { |config| config.add_suffixes("CPA") } }

      it "still reads the credential" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: nil, credentials: ["CPA"])
      end
    end
  end

  describe "#remove_suffixes" do
    let(:input) { "Jr, John" }

    before { Nomenclator.configure { |config| config.remove_suffixes("Jr.") } }

    it "reads the word as a name" do
      expect(name).to have_attributes(first_name: "John", last_name: "Jr", name_suffix: nil)
    end

    context "when it is added again" do
      before { Nomenclator.configure { |config| config.add_suffixes("Jr.") } }

      it "recognizes it" do
        expect(name).to have_attributes(first_name: "John", last_name: nil, name_suffix: "Jr.")
      end
    end

    context "with a custom word that was added before" do
      let(:input) { "John Smith Minor" }

      before do
        Nomenclator.configure { |config| config.add_suffixes("Minor") }
        Nomenclator.configure { |config| config.remove_suffixes("Minor") }
      end

      it "reads the word as a name" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Smith", last_name: "Minor", name_suffix: nil)
      end
    end
  end

  describe "#add_credentials" do
    let(:input) { "Ann Lee, rn-bc" }

    before { Nomenclator.configure { |config| config.add_credentials("RN-BC") } }

    it "recognizes the credential and uses the configured spelling" do
      expect(name).to have_attributes(first_name: "Ann", last_name: "Lee", credentials: ["RN-BC"])
    end

    context "with a default credential that was removed before" do
      let(:input) { "John Smith, MD" }

      before do
        Nomenclator.configure { |config| config.remove_credentials("MD") }
        Nomenclator.configure { |config| config.add_credentials("MD") }
      end

      it "reads it again" do
        expect(name.credentials).to eq(["MD"])
      end
    end
  end

  describe "#remove_credentials" do
    let(:input) { "Ann Lee OT" }

    before { Nomenclator.configure { |config| config.remove_credentials("OT") } }

    it "reads the word as a name" do
      expect(name).to have_attributes(first_name: "Ann", middle_name: "Lee", last_name: "Ot", credentials: [])
    end

    context "when it is added again" do
      before { Nomenclator.configure { |config| config.add_credentials("OT") } }

      it "recognizes it" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", credentials: ["OT"])
      end
    end

    context "with a custom word that was added before" do
      let(:input) { "Ann Lee RN-BC" }

      before do
        Nomenclator.configure { |config| config.add_credentials("RN-BC") }
        Nomenclator.configure { |config| config.remove_credentials("RN-BC") }
      end

      it "reads the word as a name" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: "Lee", last_name: "Rn-Bc", credentials: [])
      end
    end
  end

  describe "#add_particles" do
    let(:input) { "Ann zorp Lee" }

    before { Nomenclator.configure { |config| config.add_particles("zorp") } }

    it "keeps the particle with the last name" do
      expect(name).to have_attributes(first_name: "Ann", last_name: "zorp Lee")
    end

    context "with a default particle that was removed before" do
      let(:input) { "John van Smith" }

      before do
        Nomenclator.configure { |config| config.remove_particles("van") }
        Nomenclator.configure { |config| config.add_particles("van") }
      end

      it "reads it again" do
        expect(name.last_name).to eq("van Smith")
      end
    end
  end

  describe "#remove_particles" do
    let(:input) { "Ann del Rey" }

    before { Nomenclator.configure { |config| config.remove_particles("del") } }

    it "reads the word as a middle name" do
      expect(name).to have_attributes(first_name: "Ann", middle_name: "Del", last_name: "Rey")
    end

    context "when it is added again" do
      before { Nomenclator.configure { |config| config.add_particles("del") } }

      it "recognizes it" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "del Rey")
      end
    end

    context "with a custom word that was added before" do
      let(:input) { "Ann zorp Lee" }

      before do
        Nomenclator.configure { |config| config.add_particles("zorp") }
        Nomenclator.configure { |config| config.remove_particles("zorp") }
      end

      it "reads the word as a name" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: "Zorp", last_name: "Lee")
      end
    end
  end

  describe "#add_flagged_phrases" do
    context "with a new test record word" do
      let(:input) { "QATEAM Smith" }

      before { Nomenclator.configure { |config| config.add_flagged_phrases("QATEAM", issue: :test_record) } }

      it "has the 'test_record' issue" do
        expect(name.issues).to eq([:test_record])
      end
    end

    context "with a phrase of several words" do
      let(:input) { "Smith Training Record" }

      before { Nomenclator.configure { |config| config.add_flagged_phrases("Training Record", issue: :test_record) } }

      it "has the 'test_record' issue" do
        expect(name.issues).to eq([:test_record])
      end
    end

    context "with several phrases" do
      let(:input) { "Demo Account" }

      before { Nomenclator.configure { |config| config.add_flagged_phrases("QATEAM", "Demo Account", issue: :test_record) } }

      it "has the 'test_record' issue" do
        expect(name.issues).to eq([:test_record])
      end
    end

    context "when :issue is 'placeholder_name'" do
      let(:input) { "Qateam Smith" }

      before { Nomenclator.configure { |config| config.add_flagged_phrases("Qateam", issue: :placeholder_name) } }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "when :issue is 'newborn_placeholder'" do
      let(:input) { "Qateam Smith" }

      before { Nomenclator.configure { |config| config.add_flagged_phrases("Qateam", issue: :newborn_placeholder) } }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "when :issue is 'possible_placeholder'" do
      let(:input) { "Qateam Smith" }

      before { Nomenclator.configure { |config| config.add_flagged_phrases("Qateam", issue: :possible_placeholder) } }

      it "has the 'possible_placeholder' issue" do
        expect(name.issues).to eq([:possible_placeholder])
      end
    end

    context "when :issue is 'organization_name'" do
      let(:input) { "Qateam Smith" }

      before { Nomenclator.configure { |config| config.add_flagged_phrases("Qateam", issue: :organization_name) } }

      it "has the 'organization_name' issue" do
        expect(name.issues).to eq([:organization_name])
      end
    end
  end

  describe "#remove_flagged_phrases" do
    let(:input) { "Smith, None" }

    before { Nomenclator.configure { |config| config.remove_flagged_phrases("None", issue: :placeholder_name) } }

    it "stops flagging the word" do
      expect(name.issues).to be_empty
    end

    context "with a custom phrase that was added before" do
      let(:input) { "QATEAM Smith" }

      before do
        Nomenclator.configure { |config| config.add_flagged_phrases("QATEAM", issue: :test_record) }
        Nomenclator.configure { |config| config.remove_flagged_phrases("QATEAM", issue: :test_record) }
      end

      it "stops flagging the phrase" do
        expect(name.issues).to be_empty
      end
    end

    context "with a default phrase that is added again" do
      let(:input) { "Smith Clinic" }

      before do
        Nomenclator.configure { |config| config.remove_flagged_phrases("Clinic", issue: :organization_name) }
        Nomenclator.configure { |config| config.add_flagged_phrases("Clinic", issue: :organization_name) }
      end

      it "flags the phrase" do
        expect(name.issues).to eq([:organization_name])
      end
    end

    context "with a word that is only flagged at the start of the first name" do
      let(:input) { "Twin Smith" }

      before { Nomenclator.configure { |config| config.remove_flagged_phrases("Twin", issue: :newborn_placeholder) } }

      it "stops flagging the word" do
        expect(name.issues).to be_empty
      end
    end
  end

  ##############################################################################
  ## Comparison
  ##############################################################################

  describe "#add_preferred_names" do
    let(:name1) { Nomenclator.parse(input1) }
    let(:name2) { Nomenclator.parse(input2) }
    let(:comparison) { name1.compare(name2) }

    before { Nomenclator.configure { |config| config.add_preferred_names("Elizabeth" => ["Zibby"]) } }

    context "with the new preferred name" do
      let(:input1) { "Zibby Jones" }
      let(:input2) { "Elizabeth Jones" }

      it "matches it" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with two capitals at the start of an added preferred name" do
      let(:output) { Nomenclator.capitalize("DRixie", as: :first_name) }

      before { Nomenclator.configure { |config| config.add_preferred_names("Beatrix" => ["Drixie"]) } }

      it "uses title case" do
        expect(output).to eq("Drixie")
      end
    end

    context "with another spelling of the formal name" do
      let(:input1) { "Zibby Jones" }
      let(:input2) { "Elisabeth Jones" }

      it "matches it" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with a default preferred name" do
      let(:input1) { "Bob Jones" }
      let(:input2) { "Robert Jones" }

      it "still matches it" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "when the preferred name already belongs to another name" do
      before { Nomenclator.configure { |config| config.add_preferred_names("Jefferson" => ["Jeff"]) } }

      context "with the added first name" do
        let(:input1) { "Jeff Jones" }
        let(:input2) { "Jefferson Jones" }

        it "matches it" do
          expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
        end
      end

      context "with the first name it already belongs to" do
        let(:input1) { "Jeff Jones" }
        let(:input2) { "Jeffrey Jones" }

        it "still matches it" do
          expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
        end
      end
    end

    context "when the preferred name was only 'possible' before" do
      before { Nomenclator.configure { |config| config.add_preferred_names("Kimberly" => ["Kim"]) } }

      context "with the added first name" do
        let(:input1) { "Kim Jones" }
        let(:input2) { "Kimberly Jones" }

        it "matches it" do
          expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
        end
      end

      context "with another preferred name for the same first name" do
        let(:input1) { "Kim Jones" }
        let(:input2) { "Kym Jones" }

        it "stays 'possible'" do
          expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
        end
      end
    end

    context "when the preferred name is shared by several first names" do
      before { Nomenclator.configure { |config| config.add_preferred_names("Patience" => ["Pat"]) } }

      context "with the added first name" do
        let(:input1) { "Patience Jones" }
        let(:input2) { "Pat Jones" }

        it "matches it" do
          expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
        end
      end

      context "with the added first name in the second name" do
        let(:input1) { "Pat Jones" }
        let(:input2) { "Patience Jones" }

        it "matches it" do
          expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
        end
      end

      context "with another first name" do
        let(:input1) { "Pat Jones" }
        let(:input2) { "Patrick Jones" }

        it "stays ambiguous" do
          expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
        end
      end
    end

    context "with two preferred names added for the same first name" do
      let(:input1) { "Zibby Jones" }
      let(:input2) { "Zib Jones" }

      before { Nomenclator.configure { |config| config.add_preferred_names("Elizabeth" => ["Zib"]) } }

      it "is only 'possible'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "when the preferred name is removed again" do
      let(:input1) { "Zibby Jones" }
      let(:input2) { "Elizabeth Jones" }

      before { Nomenclator.configure { |config| config.remove_preferred_names("Elizabeth" => ["Zibby"]) } }

      it "stops matching it" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the added first name is the start of a longer one" do
      let(:input1) { "Christophe Jones" }
      let(:input2) { "Christopher Jones" }

      before { Nomenclator.configure { |config| config.add_preferred_names("Christophe" => ["Toph"]) } }

      it "does not read it as truncated" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the added preferred name is the start of a longer first name" do
      let(:input1) { "Nicolet Jones" }
      let(:input2) { "Nicolett Jones" }

      before { Nomenclator.configure { |config| config.add_preferred_names("Nicole" => ["Nicolet"]) } }

      it "does not read it as truncated" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the added first name is the start of a longer one and is removed again" do
      let(:input1) { "Christophe Jones" }
      let(:input2) { "Christopher Jones" }

      before do
        Nomenclator.configure { |config| config.add_preferred_names("Christophe" => ["Toph"]) }
        Nomenclator.configure { |config| config.remove_preferred_names("Christophe" => ["Toph"]) }
      end

      it "reads it as truncated" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:truncated_first_name])
      end
    end

    context "when the same preferred name is added for two first names" do
      before do
        Nomenclator.configure { |config| config.add_preferred_names("Elizabeth" => ["Zib"]) }
        Nomenclator.configure { |config| config.add_preferred_names("Zibiah" => ["Zib"]) }
      end

      context "with the first name that was added first" do
        let(:input1) { "Zib Jones" }
        let(:input2) { "Elizabeth Jones" }

        it "still matches it" do
          expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
        end
      end

      context "with the first name that was added last" do
        let(:input1) { "Zib Jones" }
        let(:input2) { "Zibiah Jones" }

        it "matches it" do
          expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
        end
      end
    end
  end

  describe "#remove_preferred_names" do
    let(:name1) { Nomenclator.parse(input1) }
    let(:name2) { Nomenclator.parse(input2) }
    let(:comparison) { name1.compare(name2) }

    before { Nomenclator.configure { |config| config.remove_preferred_names("Robert" => ["Bob"], "Patrick" => ["Pat"], "Jefferson" => ["Jeff"]) } }

    context "with the removed preferred name" do
      let(:input1) { "Bob Jones" }
      let(:input2) { "Robert Jones" }

      it "no longer matches it" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with another preferred name for the same first name" do
      let(:input1) { "Rob Jones" }
      let(:input2) { "Robert Jones" }

      it "still matches it" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "when the preferred name now belongs to one first name" do
      let(:input1) { "Pat Jones" }
      let(:input2) { "Patricia Jones" }

      it "is no longer ambiguous" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with a removed preferred name that is less common" do
      let(:input1) { "Jeff Jones" }
      let(:input2) { "Jefferson Jones" }

      it "no longer matches it" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with the most common first name for that preferred name" do
      let(:input1) { "Jeff Jones" }
      let(:input2) { "Jeffrey Jones" }

      it "still matches it" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end
  end

  describe "#replace_preferred_names" do
    let(:name1) { Nomenclator.parse(input1) }
    let(:name2) { Nomenclator.parse(input2) }
    let(:comparison) { name1.compare(name2) }

    before { Nomenclator.configure { |config| config.replace_preferred_names("Elizabeth" => ["Zibby"]) } }

    context "with the new preferred name" do
      let(:input1) { "Zibby Jones" }
      let(:input2) { "Elizabeth Jones" }

      it "matches it" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with a default preferred name" do
      let(:input1) { "Bob Jones" }
      let(:input2) { "Robert Jones" }

      it "no longer matches it" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with a default preferred name that is less common" do
      let(:input1) { "Jeff Jones" }
      let(:input2) { "Jefferson Jones" }

      it "no longer matches it" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the new first name is the start of a longer one" do
      let(:input1) { "Christophe Jones" }
      let(:input2) { "Christopher Jones" }

      before { Nomenclator.configure { |config| config.replace_preferred_names("Christophe" => ["Toph"]) } }

      it "does not read it as truncated" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with a preferred name that was added before" do
      let(:input1) { "Bobo Jones" }
      let(:input2) { "Robert Jones" }

      before do
        Nomenclator.configure { |config| config.add_preferred_names("Robert" => ["Bobo"]) }
        Nomenclator.configure { |config| config.replace_preferred_names("Elizabeth" => ["Zibby"]) }
      end

      it "no longer matches it" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the new preferred name is the start of a longer first name" do
      let(:input1) { "Christophe Jones" }
      let(:input2) { "Christopher Jones" }

      before { Nomenclator.configure { |config| config.replace_preferred_names("Theodore" => ["Christophe"]) } }

      it "does not read it as truncated" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with two capitals at the start of a built-in preferred name" do
      let(:output) { Nomenclator.capitalize("ABraham", as: :first_name) }

      before { Nomenclator.configure { |config| config.replace_preferred_names("Beatrix" => ["Drixie"]) } }

      it "uses title case" do
        expect(output).to eq("Abraham")
      end
    end
  end

  describe "#weights=" do
    let(:name1) { Nomenclator.parse(input1) }
    let(:name2) { Nomenclator.parse(input2) }
    let(:comparison) { name1.compare(name2) }

    context "without any configuration" do
      it "uses the default weights" do
        expect(Nomenclator.configuration.weights).to eq({ last_name: 0.45, first_name: 0.40, middle_name: 0.10, name_suffix: 0.05 })
      end
    end

    context "with a higher weight for the middle name" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John Smith" }

      before { Nomenclator.configure { |config| config.weights = { last_name: 0.35, first_name: 0.30, middle_name: 0.30, name_suffix: 0.05 } } }

      it "lowers the score for a missing middle name" do
        expect(comparison.score).to be_within(0.01).of(0.84)
      end
    end

    context "when the suffix has no weight and the suffixes differ" do
      let(:input1) { "John Smith Jr." }
      let(:input2) { "John Smith Sr." }

      before { Nomenclator.configure { |config| config.weights = { last_name: 0.50, first_name: 0.50, middle_name: 0.0, name_suffix: 0.0 } } }

      it "still scores 0.0" do
        expect(comparison.score).to eq(0.0)
      end
    end

    context "when the middle name has no weight and the middle initials differ" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John B. Smith" }

      before { Nomenclator.configure { |config| config.weights = { last_name: 0.50, first_name: 0.50, middle_name: 0.0, name_suffix: 0.0 } } }

      it "is still 'possible'" do
        expect(comparison.level).to eq(:possible)
      end
    end

    context "when the middle name has no weight and one is missing" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John Smith" }

      before { Nomenclator.configure { |config| config.weights = { last_name: 0.50, first_name: 0.50, middle_name: 0.0, name_suffix: 0.0 } } }

      it "stays below 1.0" do
        expect(comparison).to have_attributes(level: :likely, score: 0.99)
      end
    end

    context "with part aliases" do
      before { Nomenclator.configure { |config| config.weights = { surname: 0.35, given: 0.30, middle: 0.30, suffix: 0.05 } } }

      it "sets the weights of the parts they stand for" do
        expect(Nomenclator.configuration.weights).to eq({ last_name: 0.35, first_name: 0.30, middle_name: 0.30, name_suffix: 0.05 })
      end
    end

    context "with a missing key" do
      let(:output) { Nomenclator.configure { |config| config.weights = { last_name: 1.0, first_name: 1.0 } } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected the keys last_name, first_name, middle_name, name_suffix, got: last_name, first_name")
      end
    end

    context "with a negative weight" do
      let(:output) { Nomenclator.configure { |config| config.weights = { last_name: 1.0, first_name: 1.0, middle_name: -0.1, name_suffix: 0.0 } } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Weights cannot be negative, and :last_name and :first_name must be above 0")
      end
    end

    context "with a nil weight" do
      let(:output) { Nomenclator.configure { |config| config.weights = { last_name: 1.0, first_name: 1.0, middle_name: nil, name_suffix: 0.0 } } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected finite numbers, got: nil")
      end
    end

    context "with a weight that is not a number" do
      let(:output) { Nomenclator.configure { |config| config.weights = { last_name: 1.0, first_name: 1.0, middle_name: Float::NAN, name_suffix: 0.0 } } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected finite numbers, got: NaN")
      end
    end

    context "when the last name has no weight" do
      let(:output) { Nomenclator.configure { |config| config.weights = { last_name: 0.0, first_name: 1.0, middle_name: 0.0, name_suffix: 0.0 } } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Weights cannot be negative, and :last_name and :first_name must be above 0")
      end
    end

    context "when the hash is changed later" do
      let(:weights) { { last_name: 0.50, first_name: 0.50, middle_name: 0.0, name_suffix: 0.0 } }

      before do
        Nomenclator.configure { |config| config.weights = weights }
        weights[:last_name] = 0.10
      end

      it "keeps the original weights" do
        expect(Nomenclator.configuration.weights).to eq({ last_name: 0.50, first_name: 0.50, middle_name: 0.0, name_suffix: 0.0 })
      end

      it "freezes the weights" do
        expect(Nomenclator.configuration.weights).to be_frozen
      end
    end
  end

  describe "#thresholds=" do
    let(:name1) { Nomenclator.parse(input1) }
    let(:name2) { Nomenclator.parse(input2) }
    let(:comparison) { name1.compare(name2) }

    context "with a higher threshold for 'likely'" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John Smith" }

      before { Nomenclator.configure { |config| config.thresholds = { likely: 0.99, possible: 0.75 } } }

      it "lowers the level" do
        expect(comparison.level).to eq(:possible)
      end
    end

    context "with close thresholds and different middle initials" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John B. Smith" }

      before { Nomenclator.configure { |config| config.thresholds = { likely: 0.805, possible: 0.80 } } }

      it "is still 'possible'" do
        expect(comparison.level).to eq(:possible)
      end
    end

    context "with a low threshold for 'possible' and different last names" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John A. Jones" }

      before { Nomenclator.configure { |config| config.thresholds = { likely: 0.85, possible: 0.10 } } }

      it "is still 'none'" do
        expect(comparison.level).to eq(:none)
      end
    end

    context "with text as a threshold" do
      let(:output) { Nomenclator.configure { |config| config.thresholds = { likely: "0.85", possible: 0.75 } } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected finite numbers, got: \"0.85\"")
      end
    end

    context "when 'possible' is above 'likely'" do
      let(:output) { Nomenclator.configure { |config| config.thresholds = { likely: 0.70, possible: 0.80 } } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected 0 < :possible < :likely <= 1")
      end
    end

    context "without any configuration" do
      it "uses the default thresholds" do
        expect(Nomenclator.configuration.thresholds).to eq({ likely: 0.85, possible: 0.75 })
      end
    end

    context "when the score is the same as the threshold for 'likely'" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John Smith" }

      before { Nomenclator.configure { |config| config.thresholds = { likely: 0.9474, possible: 0.75 } } }

      it "is 'likely'" do
        expect(comparison).to have_attributes(level: :likely, score: 0.9474)
      end
    end

    context "when the score is the same as the threshold for 'possible'" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John Smith" }

      before { Nomenclator.configure { |config| config.thresholds = { likely: 0.99, possible: 0.9474 } } }

      it "is 'possible'" do
        expect(comparison).to have_attributes(level: :possible, score: 0.9474)
      end
    end

    context "when 'likely' is 1" do
      before { Nomenclator.configure { |config| config.thresholds = { likely: 1, possible: 0.75 } } }

      it "sets the thresholds" do
        expect(Nomenclator.configuration.thresholds).to eq({ likely: 1, possible: 0.75 })
      end
    end

    context "when the hash is changed later" do
      let(:thresholds) { { likely: 0.90, possible: 0.80 } }

      before do
        Nomenclator.configure { |config| config.thresholds = thresholds }
        thresholds[:likely] = 0.10
      end

      it "keeps the original thresholds" do
        expect(Nomenclator.configuration.thresholds).to eq({ likely: 0.90, possible: 0.80 })
      end

      it "freezes the thresholds" do
        expect(Nomenclator.configuration.thresholds).to be_frozen
      end
    end

    context "when 'possible' is 0" do
      let(:output) { Nomenclator.configure { |config| config.thresholds = { likely: 0.85, possible: 0 } } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected 0 < :possible < :likely <= 1")
      end
    end

    context "when 'possible' is the same as 'likely'" do
      let(:output) { Nomenclator.configure { |config| config.thresholds = { likely: 0.80, possible: 0.80 } } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected 0 < :possible < :likely <= 1")
      end
    end

    context "when 'likely' is above 1" do
      let(:output) { Nomenclator.configure { |config| config.thresholds = { likely: 1.01, possible: 0.75 } } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected 0 < :possible < :likely <= 1")
      end
    end

    context "with a missing key" do
      let(:output) { Nomenclator.configure { |config| config.thresholds = { likely: 0.85 } } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected the keys likely, possible, got: likely")
      end
    end
  end

  ##############################################################################
  ## Configuration lifecycle
  ##############################################################################

  describe "Configuring more than once" do
    let(:input) { "Archdeacon Ann Lee, RN-BC" }

    before do
      Nomenclator.configure { |config| config.add_titles("Archdeacon") }
      Nomenclator.configure { |config| config.add_credentials("RN-BC") }
    end

    it "keeps the earlier words" do
      expect(name).to have_attributes(titles: ["Archdeacon"], credentials: ["RN-BC"])
    end
  end

  describe "Normalizing configured words" do
    context "with a title in decomposed Unicode" do
      let(:input) { "Señor Juan Garcia" }

      before { Nomenclator.configure { |config| config.add_titles("Señor".unicode_normalize(:nfd)) } }

      it "recognizes the title" do
        expect(name).to have_attributes(titles: ["Señor"], first_name: "Juan", last_name: "Garcia")
      end
    end

    context "with a symbol" do
      let(:input) { "Archdeacon Ann Lee" }

      before { Nomenclator.configure { |config| config.add_titles(:Archdeacon) } }

      it "recognizes the title" do
        expect(name).to have_attributes(titles: ["Archdeacon"], first_name: "Ann", last_name: "Lee")
      end
    end

    context "with a curly apostrophe in a flagged phrase" do
      let(:input) { "Children's Fund" }

      before { Nomenclator.configure { |config| config.add_flagged_phrases("Children\u2019s Fund", issue: :organization_name) } }

      it "has the 'organization_name' issue" do
        expect(name.issues).to eq([:organization_name])
      end
    end

    context "with a symbol as a flagged word" do
      let(:input) { "QATEAM Smith" }

      before { Nomenclator.configure { |config| config.add_flagged_phrases(:qateam, issue: :test_record) } }

      it "has the 'test_record' issue" do
        expect(name.issues).to eq([:test_record])
      end
    end

    context "with symbols as preferred names" do
      let(:name1) { Nomenclator.parse("Zibby Jones") }
      let(:name2) { Nomenclator.parse("Elizabeth Jones") }
      let(:comparison) { name1.compare(name2) }

      before { Nomenclator.configure { |config| config.add_preferred_names(Elizabeth: [:Zibby]) } }

      it "matches the preferred name" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with a flagged phrase in another script" do
      before { Nomenclator.configure { |config| config.add_flagged_phrases("Тестовый Пациент", issue: :test_record) } }

      context "with the same phrase" do
        let(:input) { "Тестовый Пациент" }

        it "has the 'test_record' issue" do
          expect(name.issues).to eq([:test_record])
        end
      end

      context "with a hyphen and capital letters" do
        let(:input) { "ТЕСТОВЫЙ-ПАЦИЕНТ" }

        it "has the 'test_record' issue" do
          expect(name.issues).to eq([:test_record])
        end
      end

      context "with only one of the words" do
        let(:input) { "Тестовый Иванов" }

        it "has no :issues" do
          expect(name.issues).to be_empty
        end
      end
    end
  end

  describe "Rejecting invalid words" do
    context "with an array of titles" do
      let(:output) { Nomenclator.configure { |config| config.add_titles(["Archdeacon"]) } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected single words, got: Archdeacon")
      end
    end

    context "with a title of several words" do
      let(:output) { Nomenclator.configure { |config| config.add_titles("Rear Admiral") } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected single words, got: Rear Admiral")
      end
    end

    context "with an array of flagged phrases" do
      let(:output) { Nomenclator.configure { |config| config.add_flagged_phrases(["QATEAM"], issue: :test_record) } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected phrases as text, got: [\"QATEAM\"]")
      end
    end

    context "with an unknown issue" do
      let(:output) { Nomenclator.configure { |config| config.add_flagged_phrases("Smith", issue: :typo) } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unknown issue: typo")
      end
    end

    context "with empty text as a title" do
      let(:output) { Nomenclator.configure { |config| config.add_titles("") } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected single words, got: ")
      end
    end

    context "with a number as a title" do
      let(:output) { Nomenclator.configure { |config| config.add_titles(5) } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected single words, got: 5")
      end
    end

    context "with a comma in a title" do
      let(:output) { Nomenclator.configure { |config| config.add_titles("Dean,Provost") } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected single words, got: Dean,Provost")
      end
    end

    context "with a suffix of several words" do
      let(:output) { Nomenclator.configure { |config| config.add_suffixes("The Third") } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected single words, got: The Third")
      end
    end

    context "with a credential of several words" do
      let(:output) { Nomenclator.configure { |config| config.add_credentials("Board Certified") } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected single words, got: Board Certified")
      end
    end

    context "with a particle of several words" do
      let(:output) { Nomenclator.configure { |config| config.add_particles("de la") } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected single words, got: de la")
      end
    end
  end

  describe "Sharing the configuration between threads" do
    let(:threads) { Array.new(20) { Thread.new { Array.new(50) { Nomenclator.parse("SMITH,JOHN A JR").full_name } } } }
    let(:full_names) { threads.flat_map(&:value) }

    context "without any configuration" do
      it "is frozen" do
        expect(Nomenclator.configuration).to be_frozen
      end
    end

    context "with custom words" do
      before { Nomenclator.configure { |config| config.add_titles("Archdeacon") } }

      it "is frozen" do
        expect(Nomenclator.configuration).to be_frozen
      end
    end

    context "when the yielded Configuration is changed later" do
      let(:configurations) { [] }

      before { Nomenclator.configure { |config| configurations << config } }

      it "raises a FrozenError exception for an added title" do
        expect { configurations.first.add_titles("Archdeacon") }.to raise_error(FrozenError)
      end

      it "raises a FrozenError exception for a removed title" do
        expect { configurations.first.remove_titles("Judge") }.to raise_error(FrozenError)
      end

      it "raises a FrozenError exception for an added flagged phrase" do
        expect { configurations.first.add_flagged_phrases("Zztest", issue: :test_record) }.to raise_error(FrozenError)
      end

      it "raises a FrozenError exception for a removed flagged phrase" do
        expect { configurations.first.remove_flagged_phrases("Zztest", issue: :test_record) }.to raise_error(FrozenError)
      end

      it "raises a FrozenError exception for an added preferred name" do
        expect { configurations.first.add_preferred_names("Elizabeth" => ["Zibby"]) }.to raise_error(FrozenError)
      end

      it "raises a FrozenError exception for new weights" do
        expect { configurations.first.weights = { last_name: 0.5, first_name: 0.5, middle_name: 0, name_suffix: 0 } }.to raise_error(FrozenError)
      end

      context "when the FrozenError exception for an added title is rescued" do
        let(:input) { "Archdeacon Ann Lee" }

        before do
          configurations.first.add_titles("Archdeacon")
        rescue FrozenError
          nil
        end

        it "does not recognize the title" do
          expect(name).to have_attributes(titles: [], first_name: "Archdeacon", middle_name: "Ann", last_name: "Lee")
        end
      end
    end

    it "gives every thread the same result" do
      expect(full_names.uniq).to eq(["John A. Smith Jr."])
    end
  end
end
