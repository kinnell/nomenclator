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

  describe "#add_formats" do
    let(:name) { Nomenclator.parse('Dr. William James "Bill" Carter Jr., MD') }

    before { Nomenclator.configure { |config| config.add_formats(formats) } }

    context "with a default format" do
      let(:formats) { { full_name: "%{first_name} %{last_name}" } }

      it "replaces it" do
        expect(name.full_name).to eq("William Carter")
      end
    end

    context "with another default format" do
      let(:formats) { { full_name: "%{first_name} %{last_name}" } }

      it "keeps the others" do
        expect(name.formal_name).to eq("Dr. William James Carter Jr.")
      end
    end

    context "with the default format that #to_s uses" do
      let(:formats) { { full_name: "%{first_name} %{last_name}" } }

      it "changes #to_s too" do
        expect(name.to_s).to eq("William Carter")
      end
    end

    context "with a default format that has another name" do
      let(:formats) { { sorted_name: "%{last_name}; %{first_name}" } }

      it "changes it under both names" do
        expect(name.sortable_name).to eq("Carter; William")
      end
    end

    context "with a default format that others include" do
      let(:formats) { { informal_first_name: "%{first_name}" } }

      it "changes them too" do
        expect(name.informal_sorted_name).to eq("Carter, William")
      end
    end

    context "with another title for :salutation" do
      let(:name) { Nomenclator.parse("William Carter") }
      let(:formats) { { salutation: '%{titles || "Friend"} %{last_name}' } }

      it "uses it when there is no title" do
        expect(name.salutation).to eq("Friend Carter")
      end
    end

    context "with periods in :initials" do
      let(:formats) { { initials: "%{first_initial}.%{last_initial}." } }

      it "keeps them" do
        expect(name.initials).to eq("W.C.")
      end
    end

    context "with periods in :initials and a :delimiter" do
      let(:formats) { { initials: "%{first_initial}.%{last_initial}." } }

      it "joins only the letters" do
        expect(name.initials(delimiter: :spaces)).to eq("W C")
      end
    end

    context "with a new format" do
      let(:formats) { { badge_name: "%{informal_first_name} %{last_initial}., %{credentials}" } }

      it "adds a method for it" do
        expect(name.badge_name).to eq("Bill C., MD")
      end

      it "responds to the method" do
        expect(name).to respond_to(:badge_name)
      end

      it "does not accept arguments" do
        expect { name.badge_name(:short) }.to raise_error(NoMethodError, %r{badge_name})
      end

      it "does not accept nil as an argument" do
        expect { name.badge_name(nil) }.to raise_error(NoMethodError, %r{badge_name})
      end

      it "still raises a NoMethodError exception for other methods" do
        expect { name.maiden_name }.to raise_error(NoMethodError, %r{maiden_name})
      end

      it "does not respond to other methods" do
        expect(name).not_to respond_to(:maiden_name)
      end
    end

    context "when the configuration is reset" do
      let(:formats) { { full_name: "%{last_name}", badge_name: "%{first_name}" } }

      before { Nomenclator.reset_configuration! }

      it "restores the default format" do
        expect(name.full_name).to eq("William James Carter Jr.")
      end

      it "removes the new format" do
        expect(name).not_to respond_to(:badge_name)
      end
    end

    context "when more formats are added later" do
      let(:formats) { { badge_name: "%{first_name}" } }

      before { Nomenclator.configure { |config| config.add_formats(chart_name: "%{last_name}") } }

      it "keeps the ones that were added before" do
        expect(name).to have_attributes(badge_name: "William", chart_name: "Carter")
      end
    end

    context "with a list loaded from YAML" do
      let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }
      let(:formats) { YAML.safe_load("badge_name: ['%{first_name}', ' %{last_name}']") }

      it "adds the format" do
        expect(name.badge_name).to eq("Carter")
      end
    end

    context "with a list that is changed later" do
      let(:pieces) { ["%{first_name}", +" %{last_name}"] }
      let(:formats) { { badge_name: pieces } }

      before do
        pieces.last << "!"
        pieces << " (guest)"
      end

      it "keeps the original format" do
        expect(name.badge_name).to eq("William Carter")
      end
    end

    context "with text loaded from YAML" do
      let(:formats) { YAML.safe_load("badge_name: '%{first_name} %{last_initial}.'") }

      it "adds the format" do
        expect(name.badge_name).to eq("William C.")
      end
    end

    context "with part aliases" do
      let(:formats) { { badge_name: "%{given} %{surname} %{suffix}" } }

      it "prints the parts" do
        expect(name.badge_name).to eq("William Carter Jr.")
      end
    end

    context "with the alias of a part that holds a list" do
      let(:name) { Nomenclator::PersonName.new(last_name: "Carter", credentials: %w[MD PhD]) }
      let(:formats) { { badge_name: "%{last_name}, %{title_suffix}" } }

      it "joins the list" do
        expect(name.badge_name).to eq("Carter, MD, PhD")
      end
    end

    context "with the other names of formats" do
      let(:formats) { { badge_name: "%{first_name_and_last_name} / %{preferred_name_and_last_name} / %{sortable_name} / %{to_s}" } }

      it "prints the formats" do
        expect(name.badge_name).to eq("William Carter / Bill Carter / Carter, William James, Jr. / William James Carter Jr.")
      end
    end

    context "with every kind of initial" do
      let(:name) { Nomenclator::PersonName.new(first_name: "Mary Ann", middle_name: "Jane Kay", last_name: "Smith") }
      let(:formats) { { badge_name: "%{first_initial}/%{first_initials}/%{middle_initial}/%{middle_initials}/%{last_initial}" } }

      it "prints each of them" do
        expect(name.badge_name).to eq("M/MA/J/JK/S")
      end
    end

    context "with :name_suffix_without_period" do
      let(:formats) { { badge_name: "%{last_name} %{name_suffix_without_period}" } }

      it "prints the suffix without its period" do
        expect(name.badge_name).to eq("Carter Jr")
      end
    end

    context "with a new format inside another" do
      let(:formats) { { door_name: "%{titles} %{badge_name}", badge_name: "%{first_name}" } }

      it "prints both" do
        expect(name.door_name).to eq("Dr. William")
      end
    end

    context "with the same format twice" do
      let(:formats) { { badge_name: "%{standard_name} (%{standard_name})" } }

      it "prints it twice" do
        expect(name.badge_name).to eq("William Carter (William Carter)")
      end
    end

    context "with many formats that each include the two before them" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William") }
      let(:later_formats) { (3..30).to_h { |number| [:"badge#{number}", "%{badge#{number - 1} || badge#{number - 2}}"] } }
      let(:formats) { { badge1: "%{first_name}", badge2: "%{badge1}", **later_formats } }

      it "prints the last one in less than half a second" do
        expect { name.badge30 }.to finish_within_seconds(0.5)
      end

      it "adds them again in less than half a second" do
        expect { Nomenclator.configure { |config| config.add_formats(formats) } }.to finish_within_seconds(0.5)
      end

      it "prints the part" do
        expect(name.badge30).to eq("William")
      end
    end

    context "with several parts to choose from" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William", middle_name: "James") }
      let(:formats) { { badge_name: "%{preferred_name || middle_name || first_name}" } }

      it "prints the first one that is present" do
        expect(name.badge_name).to eq("James")
      end
    end

    context "without spaces around the choices" do
      let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }
      let(:formats) { { badge_name: '%{preferred_name||first_name||"Guest"} %{last_name}' } }

      it "reads them the same way" do
        expect(name.badge_name).to eq("Guest Carter")
      end
    end

    context "with text in quotes after a separator" do
      let(:formats) { { badge_name: ["%{informal_first_name}", " %{last_initial}.", ', %{credentials || "Visitor"}'] } }

      it "prints the part when it is present" do
        expect(name.badge_name).to eq("Bill C., MD")
      end

      context "without the part" do
        let(:name) { Nomenclator.parse("William Carter") }

        it "prints the text" do
          expect(name.badge_name).to eq("William C., Visitor")
        end
      end
    end

    context "with curly braces in the text in quotes" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William") }
      let(:formats) { { badge_name: '%{first_name} %{preferred_name || "Guest {unverified}"}' } }

      it "prints them" do
        expect(name.badge_name).to eq("William Guest {unverified}")
      end
    end

    context "with one curly brace in the text in quotes" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William") }
      let(:formats) { { badge_name: '%{first_name} %{preferred_name || ":}"} %{last_name || "{"}' } }

      it "does not need its pair" do
        expect(name.badge_name).to eq("William :} {")
      end
    end

    context "with text in quotes and none of the parts" do
      let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }
      let(:formats) { { badge_name: '%{first_name || "Guest"}' } }

      it "prints the text" do
        expect(name.badge_name).to eq("Guest")
      end
    end
  end

  describe "#fallback_title=" do
    let(:name) { Nomenclator.parse("William Carter") }

    context "without any configuration" do
      it "is 'Mx.'" do
        expect(Nomenclator.configuration.fallback_title).to eq("Mx.")
      end
    end

    context "with another title" do
      before { Nomenclator.configure { |config| config.fallback_title = "Friend" } }

      it "sets the title" do
        expect(Nomenclator.configuration.fallback_title).to eq("Friend")
      end

      it "uses it in the salutation" do
        expect(name.salutation).to eq("Friend Carter")
      end

      it "leaves it out of the formal name" do
        expect(name.formal_name).to eq("William Carter")
      end

      context "with a name that has a title" do
        let(:name) { Nomenclator.parse("Dr. William Carter") }

        it "uses the title of the name" do
          expect(name.salutation).to eq("Dr. Carter")
        end
      end

      context "without a last name" do
        let(:name) { Nomenclator::PersonName.new(first_name: "William") }

        it "does not return the title alone" do
          expect(name.salutation).to eq("")
        end
      end

      context "when the configuration is reset" do
        before { Nomenclator.reset_configuration! }

        it "goes back to 'Mx.'" do
          expect(name.salutation).to eq("Mx. Carter")
        end
      end
    end

    context "with several words and extra spaces" do
      before { Nomenclator.configure { |config| config.fallback_title = " Dear  Friend " } }

      it "cleans up the text" do
        expect(name.salutation).to eq("Dear Friend Carter")
      end
    end

    context "with nil" do
      before { Nomenclator.configure { |config| config.fallback_title = nil } }

      it "uses only the last name" do
        expect(name.salutation).to eq("Carter")
      end
    end

    context "with blank text" do
      before { Nomenclator.configure { |config| config.fallback_title = " " } }

      it "sets the title to nil" do
        expect(Nomenclator.configuration.fallback_title).to be_nil
      end

      it "uses only the last name" do
        expect(name.salutation).to eq("Carter")
      end
    end

    context "with a number" do
      let(:output) { Nomenclator.configure { |config| config.fallback_title = 1 } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected :fallback_title to be text or nil, got: 1")
      end
    end

    context "when the text is changed later" do
      let(:title) { +"Friend" }

      before do
        Nomenclator.configure { |config| config.fallback_title = title }
        title << "s"
      end

      it "keeps the original title" do
        expect(Nomenclator.configuration.fallback_title).to eq("Friend")
      end

      it "freezes the title" do
        expect(Nomenclator.configuration.fallback_title).to be_frozen
      end
    end

    context "with :fallback_title in another format" do
      before do
        Nomenclator.configure do |config|
          config.fallback_title = "Friend"
          config.add_formats(badge_name: "%{titles || fallback_title} %{first_name}")
        end
      end

      it "prints it there too" do
        expect(name.badge_name).to eq("Friend William")
      end
    end
  end

  describe "#filter_inspection=" do
    context "without any configuration" do
      it "is false" do
        expect(Nomenclator.configuration.filter_inspection).to be(false)
      end
    end

    context "with true" do
      let(:name) { Nomenclator.parse("John Smith") }

      before { Nomenclator.configure { |config| config.filter_inspection = true } }

      it "sets the option" do
        expect(Nomenclator.configuration.filter_inspection).to be(true)
      end

      it "hides the name" do
        expect(name.inspect).to eq("#<PersonName [FILTERED]>")
      end

      context "when it is set to false again" do
        before { Nomenclator.configure { |config| config.filter_inspection = false } }

        it "shows the name" do
          expect(name.inspect).to eq('#<PersonName first_name: "John", last_name: "Smith">')
        end
      end
    end

    context "with nil" do
      let(:output) { Nomenclator.configure { |config| config.filter_inspection = nil } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected :filter_inspection to be true or false, got: nil")
      end
    end

    context "with text" do
      let(:output) { Nomenclator.configure { |config| config.filter_inspection = "false" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, 'Expected :filter_inspection to be true or false, got: "false"')
      end
    end
  end

  describe "Avoiding double periods" do
    before { Nomenclator.configure { |config| config.add_formats(formats) } }

    context "with a period after a title" do
      let(:formats) { { badge_name: "%{titles || fallback_title}. %{last_name}" } }

      context "when the title ends with a period" do
        let(:name) { Nomenclator.parse("Dr. William Carter") }

        it "prints one period" do
          expect(name.badge_name).to eq("Dr. Carter")
        end
      end

      context "when the title does not end with a period" do
        let(:name) { Nomenclator.parse("Miss Ann Carter") }

        it "prints the period from the format" do
          expect(name.badge_name).to eq("Miss. Carter")
        end
      end

      context "when the :fallback_title ends with a period" do
        let(:name) { Nomenclator.parse("William Carter") }

        it "prints one period" do
          expect(name.badge_name).to eq("Mx. Carter")
        end
      end
    end

    context "with a period and a bracket after a suffix that ends with a period" do
      let(:name) { Nomenclator.parse("William Carter Jr.") }
      let(:formats) { { badge_name: "%{last_name} (%{name_suffix}.)" } }

      it "prints one period and keeps the bracket" do
        expect(name.badge_name).to eq("Carter (Jr.)")
      end
    end

    context "with only a bracket after a suffix that ends with a period" do
      let(:name) { Nomenclator.parse("William Carter Jr.") }
      let(:formats) { { badge_name: "%{last_name} (%{name_suffix})" } }

      it "keeps the period of the suffix" do
        expect(name.badge_name).to eq("Carter (Jr.)")
      end
    end

    context "with a period at the start of a piece after a title that ends with one" do
      let(:name) { Nomenclator.parse("Dr. William Carter") }
      let(:formats) { { badge_name: ["%{titles}", ". %{last_name}"] } }

      it "prints one period" do
        expect(name.badge_name).to eq("Dr. Carter")
      end
    end

    context "with a period at the start of a piece after a title that does not end with one" do
      let(:name) { Nomenclator.parse("Miss Ann Carter") }
      let(:formats) { { badge_name: ["%{titles}", ". %{last_name}"] } }

      it "prints the period from the format" do
        expect(name.badge_name).to eq("Miss. Carter")
      end
    end

    context "with a period in the last piece after a suffix that ends with one" do
      let(:name) { Nomenclator.parse("William Carter Jr.") }
      let(:formats) { { badge_name: ["%{last_name}", " %{name_suffix}", "."] } }

      it "prints one period" do
        expect(name.badge_name).to eq("Carter Jr.")
      end
    end

    context "with a period at the end of the format" do
      let(:name) { Nomenclator.parse("William Carter Jr.") }
      let(:formats) { { badge_name: "%{full_name}." } }

      it "prints one period" do
        expect(name.badge_name).to eq("William Carter Jr.")
      end
    end
  end

  describe "Printing a format that is a single text" do
    before { Nomenclator.configure { |config| config.add_formats(formats) } }

    context "with a missing part" do
      let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }
      let(:formats) { { badge_name: "%{last_name}, %{first_name} (guest)" } }

      it "leaves only the part blank" do
        expect(name.badge_name).to eq("Carter,  (guest)")
      end
    end

    context "with brackets and quotation marks around missing parts" do
      let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }
      let(:formats) { { badge_name: %q(%{last_name} "%{preferred_name}" (%{first_name}) '%{middle_name}') } }

      it "keeps them" do
        expect(name.badge_name).to eq(%q(Carter "" () ''))
      end
    end

    context "with a period after a missing part" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }
      let(:formats) { { badge_name: "%{first_name} %{middle_initial}. %{last_name}" } }

      it "keeps the period" do
        expect(name.badge_name).to eq("William . Carter")
      end
    end

    context "with text around the parts of a blank name" do
      let(:name) { Nomenclator::PersonName.new }
      let(:formats) { { badge_name: "Attn: %{last_name}, Patient" } }

      it "prints the text" do
        expect(name.badge_name).to eq("Attn: , Patient")
      end
    end

    context "with only the :fallback_title" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William") }
      let(:formats) { { badge_name: "%{titles || fallback_title} %{last_name}" } }

      it "prints it" do
        expect(name.badge_name).to eq("Mx. ")
      end
    end

    context "with curly braces around a part" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }
      let(:formats) { { badge_name: "%{last_name} {%{first_name}}" } }

      it "prints both braces" do
        expect(name.badge_name).to eq("Carter {William}")
      end
    end

    context "with curly braces around text without a part" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }
      let(:formats) { { badge_name: "%{first_name} {{VIP}} %{last_name}" } }

      it "prints the braces as text" do
        expect(name.badge_name).to eq("William {{VIP}} Carter")
      end
    end

    context "with a percent sign before a part and curly braces after it" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William") }
      let(:formats) { { badge_name: "100%%{first_name}{VIP}" } }

      it "prints them as text" do
        expect(name.badge_name).to eq("100%William{VIP}")
      end
    end

    context "with several lines" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }
      let(:formats) { { badge_name: "%{first_name}\n%{last_name}\n" } }

      it "keeps the line breaks" do
        expect(name.badge_name).to eq("William\nCarter\n")
      end
    end
  end

  describe "Printing a format that is a list" do
    before { Nomenclator.configure { |config| config.add_formats(formats) } }

    context "with every part present" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William", preferred_name: "Bill", middle_name: "James", last_name: "Carter") }
      let(:formats) { { badge_name: ["%{first_name}", ' "%{preferred_name}"', " (%{middle_name})", " %{last_name}"] } }

      it "prints every piece" do
        expect(name.badge_name).to eq('William "Bill" (James) Carter')
      end
    end

    context "with missing parts in quotation marks and brackets" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }
      let(:formats) { { badge_name: ["%{first_name}", ' "%{preferred_name}"', " (%{middle_name})", " %{last_name}"] } }

      it "leaves out the pieces" do
        expect(name.badge_name).to eq("William Carter")
      end
    end

    context "with text and a missing part in the same piece" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }
      let(:formats) { { badge_name: ["%{last_name}", " (middle name %{middle_name}, guest)", " %{first_name}"] } }

      it "leaves out the text too" do
        expect(name.badge_name).to eq("Carter William")
      end
    end

    context "with one of two parts in a piece missing" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }
      let(:formats) { { badge_name: ["%{last_name}", " (%{first_name} %{middle_name})"] } }

      it "leaves out the piece" do
        expect(name.badge_name).to eq("Carter")
      end
    end

    context "with a format in brackets and one of its parts missing" do
      let(:name) { Nomenclator::PersonName.new(last_name: "Carter", credentials: ["MD"]) }
      let(:formats) { { badge_name: ["%{credentials}", " (%{standard_name})"] } }

      it "prints the rest of the format" do
        expect(name.badge_name).to eq("MD (Carter)")
      end
    end

    context "with a format in brackets and all of its parts missing" do
      let(:name) { Nomenclator::PersonName.new(credentials: ["MD"]) }
      let(:formats) { { badge_name: ["%{credentials}", " (%{standard_name})"] } }

      it "leaves out the brackets" do
        expect(name.badge_name).to eq("MD")
      end
    end

    context "with a label in front of each part" do
      let(:formats) { { badge_name: ["First: %{first_name}", ", Last: %{last_name}"] } }

      context "with both parts" do
        let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }

        it "prints both labels" do
          expect(name.badge_name).to eq("First: William, Last: Carter")
        end
      end

      context "without the first part" do
        let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }

        it "prints the label of the other part" do
          expect(name.badge_name).to eq("Last: Carter")
        end
      end

      context "without the last part" do
        let(:name) { Nomenclator::PersonName.new(first_name: "William") }

        it "prints the label of the other part" do
          expect(name.badge_name).to eq("First: William")
        end
      end
    end

    context "with a possessive in the piece of a missing part" do
      let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }
      let(:formats) { { badge_name: ["%{last_name}", " '%{first_name}'s parents' chart'"] } }

      it "leaves out the whole piece" do
        expect(name.badge_name).to eq("Carter")
      end
    end

    context "with a single piece" do
      let(:formats) { { badge_name: ["%{last_name}, %{first_name}"] } }

      context "with both parts" do
        let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }

        it "prints it" do
          expect(name.badge_name).to eq("Carter, William")
        end
      end

      context "without one of the parts" do
        let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }

        it "returns empty text" do
          expect(name.badge_name).to eq("")
        end
      end
    end
  end

  describe "Separating the pieces of a list" do
    before { Nomenclator.configure { |config| config.add_formats(formats) } }

    context "with the first piece missing" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William") }
      let(:formats) { { badge_name: ["%{last_name}", ", %{first_name}"] } }

      it "leaves out the separator of the next one" do
        expect(name.badge_name).to eq("William")
      end
    end

    context "with the first two pieces missing" do
      let(:name) { Nomenclator::PersonName.new(name_suffix: "Jr.") }
      let(:formats) { { badge_name: ["%{last_name}", ", %{first_name}", " - %{name_suffix}"] } }

      it "leaves out the separator of the next one" do
        expect(name.badge_name).to eq("Jr.")
      end
    end

    context "with punctuation before a missing part" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }
      let(:formats) { { badge_name: ["%{last_name}", ", %{middle_name}", " %{first_name}"] } }

      it "keeps the punctuation instead of the space" do
        expect(name.badge_name).to eq("Carter, William")
      end
    end

    context "with punctuation after a missing part" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }
      let(:formats) { { badge_name: ["%{last_name}", " %{middle_name}", " - %{first_name}"] } }

      it "keeps the punctuation instead of the space" do
        expect(name.badge_name).to eq("Carter - William")
      end
    end

    context "with different punctuation on each side of a missing part" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }
      let(:formats) { { badge_name: ["%{last_name}", ", %{middle_name}", " - %{first_name}"] } }

      it "keeps the first one" do
        expect(name.badge_name).to eq("Carter, William")
      end
    end

    context "with a space before a missing part and nothing after it" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }
      let(:formats) { { badge_name: ["%{last_name}", " %{middle_name}", "%{first_name}"] } }

      it "keeps the space" do
        expect(name.badge_name).to eq("Carter William")
      end
    end

    context "with punctuation before a missing part and two parts after it" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter", name_suffix: "Jr.") }
      let(:formats) { { badge_name: ["%{last_name}", ", %{middle_name}", " %{first_name}", " %{name_suffix}"] } }

      it "uses the punctuation once" do
        expect(name.badge_name).to eq("Carter, William Jr.")
      end
    end

    context "with every kind of separator" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William") }
      let(:formats) { { badge_name: ["%{last_name}", " ,.;:&/|·•-–—\u00A0%{first_name}"] } }

      it "leaves them out after a missing first piece" do
        expect(name.badge_name).to eq("William")
      end
    end

    context "with a symbol that is not a separator" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William") }
      let(:formats) { { badge_name: ["%{last_name}", " #%{first_name}"] } }

      it "keeps it with its part" do
        expect(name.badge_name).to eq("#William")
      end
    end

    context "with punctuation at the start of the first piece" do
      let(:formats) { { badge_name: ["- %{first_name}", " %{last_name}"] } }

      context "with its part" do
        let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }

        it "prints it" do
          expect(name.badge_name).to eq("- William Carter")
        end
      end

      context "without its part" do
        let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }

        it "leaves it out" do
          expect(name.badge_name).to eq("Carter")
        end
      end
    end

    context "with separators in their own pieces" do
      let(:formats) { { badge_name: ["%{last_name}", ",", " ", "%{first_name}"] } }

      context "with both parts" do
        let(:name) { Nomenclator::PersonName.new(first_name: "William", last_name: "Carter") }

        it "prints them between the parts" do
          expect(name.badge_name).to eq("Carter, William")
        end
      end

      context "without the first part" do
        let(:name) { Nomenclator::PersonName.new(first_name: "William") }

        it "leaves them out" do
          expect(name.badge_name).to eq("William")
        end
      end

      context "without the last part" do
        let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }

        it "leaves them out" do
          expect(name.badge_name).to eq("Carter")
        end
      end
    end
  end

  describe "Keeping the text of a list that has no part" do
    before { Nomenclator.configure { |config| config.add_formats(formats) } }

    context "with the part before it missing" do
      let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }
      let(:formats) { { badge_name: ["%{first_name}", " (guest)", " %{last_name}"] } }

      it "prints the text" do
        expect(name.badge_name).to eq("(guest) Carter")
      end
    end

    context "with the part after it missing" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William") }
      let(:formats) { { badge_name: ["%{first_name}", " (guest)", " %{last_name}"] } }

      it "prints the text" do
        expect(name.badge_name).to eq("William (guest)")
      end
    end

    context "with punctuation in the missing piece before it" do
      let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }
      let(:formats) { { badge_name: ["%{last_name}", ", %{first_name}", " (guest)"] } }

      it "does not add the punctuation to the text" do
        expect(name.badge_name).to eq("Carter (guest)")
      end
    end

    context "with text before the first part and after the last one" do
      let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }
      let(:formats) { { badge_name: ["Attn:", " %{first_name}", ", %{last_name}", ", Patient"] } }

      it "uses the first separator after the text at the start" do
        expect(name.badge_name).to eq("Attn: Carter, Patient")
      end
    end

    context "with a period at the end" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William") }
      let(:formats) { { badge_name: ["%{first_name}", ", %{last_name}", "."] } }

      it "prints the period" do
        expect(name.badge_name).to eq("William.")
      end
    end

    context "with a blank name" do
      let(:name) { Nomenclator::PersonName.new }
      let(:formats) { { badge_name: ["Attn:", " %{first_name}", " %{last_name}", ", Patient"] } }

      it "returns empty text" do
        expect(name.badge_name).to eq("")
      end
    end

    context "with a part that is only in a piece that is left out" do
      let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }
      let(:formats) { { badge_name: ["Attn:", " %{first_name} %{last_name}"] } }

      it "returns empty text" do
        expect(name.badge_name).to eq("")
      end
    end

    context "with only text in quotes for the missing parts" do
      let(:name) { Nomenclator::PersonName.new }
      let(:formats) { { badge_name: ['%{first_name || "Guest"}', " %{last_name}"] } }

      it "returns empty text" do
        expect(name.badge_name).to eq("")
      end
    end

    context "with a format that has only text in quotes for its missing part" do
      let(:formats) { { greeting: '%{first_name || "Guest"}', badge_name: ["%{greeting}", " %{last_name}"] } }

      context "with a blank name" do
        let(:name) { Nomenclator::PersonName.new }

        it "returns empty text" do
          expect(name.badge_name).to eq("")
        end
      end

      context "with the other part" do
        let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }

        it "prints the text with it" do
          expect(name.badge_name).to eq("Guest Carter")
        end
      end

      context "with the part of the format" do
        let(:name) { Nomenclator::PersonName.new(first_name: "William") }

        it "prints the part" do
          expect(name.badge_name).to eq("William")
        end
      end
    end

    context "with a format inside another that has only text in quotes for its missing part" do
      let(:name) { Nomenclator::PersonName.new }
      let(:formats) { { greeting: '%{first_name || "Guest"}', door_name: "Room of %{greeting}", badge_name: ["%{door_name}", " %{last_name}"] } }

      it "returns empty text" do
        expect(name.badge_name).to eq("")
      end
    end

    context "with a format that has only the :fallback_title" do
      let(:name) { Nomenclator::PersonName.new(first_name: "William") }
      let(:formats) { { greeting: "%{titles || fallback_title}", badge_name: ["%{greeting}", " %{last_name}"] } }

      it "returns empty text" do
        expect(name.badge_name).to eq("")
      end
    end

    context "with a list that includes another list with one of its parts" do
      let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }
      let(:formats) { { badge_name: ["(%{standard_name})", ", %{credentials}"] } }

      it "prints the part" do
        expect(name.badge_name).to eq("(Carter)")
      end
    end

    context "with the :fallback_title and a piece that is left out" do
      let(:name) { Nomenclator::PersonName.new(last_name: "Carter") }
      let(:formats) { { badge_name: ["%{titles || fallback_title}", " %{first_name}", " (%{last_name})"] } }

      it "prints the title with the other part" do
        expect(name.badge_name).to eq("Mx. (Carter)")
      end
    end
  end

  describe "Rejecting invalid formats" do
    let(:output) { Nomenclator.configure { |config| config.add_formats(formats) } }

    context "with nil" do
      let(:formats) { nil }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected a hash of formats, got: NilClass")
      end
    end

    context "with a symbol as the format" do
      let(:formats) { { badge_name: :first_name } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected a format as text or a list of texts, got: :first_name")
      end
    end

    context "with a symbol in a list" do
      let(:formats) { { badge_name: ["%{first_name}", :last_name] } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, 'Expected a format as text or a list of texts, got: ["%{first_name}", :last_name]')
      end
    end

    context "with a list inside a list" do
      let(:formats) { { badge_name: ["%{first_name}", [" %{last_name}"]] } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, 'Expected a format as text or a list of texts, got: ["%{first_name}", [" %{last_name}"]]')
      end
    end

    context "with an empty list" do
      let(:formats) { { badge_name: [] } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected a placeholder such as %{first_name} in the format: []")
      end
    end

    context "with a list without a placeholder" do
      let(:formats) { { badge_name: ["first_name", " last_name"] } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, 'Expected a placeholder such as %{first_name} in the format: ["first_name", " last_name"]')
      end
    end

    context "with an invalid placeholder in the second piece of a list" do
      let(:formats) { { badge_name: ["%{first_name}", " %{}"] } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Invalid placeholder %{} in the format: %{}")
      end
    end

    context "with curly braces that open and close in different pieces of a list" do
      let(:formats) { { badge_name: ["{%{first_name}", " %{last_name}}"] } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unmatched brace in the format: {%{first_name}")
      end
    end

    context "with an unknown name in a list" do
      let(:formats) { { badge_name: ["%{first_name}", " %{maiden_name}", " (%{maiden_name})"] } }

      it "raises an ArgumentError exception that lists it once" do
        expect { output }.to raise_error(ArgumentError, "Unknown names in the format badge_name: maiden_name")
      end
    end

    context "with an invalid placeholder before a period" do
      let(:formats) { { badge_name: "%{}. %{last_name}" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Invalid placeholder %{} in the format: %{}. %{last_name}")
      end
    end

    context "without a placeholder" do
      let(:formats) { { badge_name: "first_name" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected a placeholder such as %{first_name} in the format: first_name")
      end
    end

    context "with an empty placeholder" do
      let(:formats) { { badge_name: "%{}" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Invalid placeholder %{} in the format: %{}")
      end
    end

    context "with only text in quotes in a placeholder" do
      let(:formats) { { badge_name: '%{"Guest"}' } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, 'Invalid placeholder %{"Guest"} in the format: %{"Guest"}')
      end
    end

    context "with an unmatched brace between placeholders" do
      let(:formats) { { badge_name: "%{first_name} } %{last_name}" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unmatched brace in the format: %{first_name} } %{last_name}")
      end
    end

    context "with an unmatched brace at the end" do
      let(:formats) { { badge_name: "%{first_name} %{last_name" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unmatched brace in the format: %{first_name} %{last_name")
      end
    end

    context "with a curly brace that is never closed" do
      let(:formats) { { badge_name: "%{first_name} {VIP" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unmatched brace in the format: %{first_name} {VIP")
      end
    end

    context "with curly braces in the wrong order" do
      let(:formats) { { badge_name: "%{first_name} }VIP{" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unmatched brace in the format: %{first_name} }VIP{")
      end
    end

    context "with curly braces inside a placeholder" do
      let(:formats) { { badge_name: "%{first_name} %{last_name {VIP}}" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unmatched brace in the format: %{first_name} %{last_name {VIP}}")
      end
    end

    context "with a quotation mark that is not closed in a placeholder" do
      let(:formats) { { badge_name: '%{first_name || "Guest}' } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, 'Invalid placeholder %{first_name || "Guest} in the format: %{first_name || "Guest}')
      end
    end

    context "with an unknown name in a placeholder" do
      let(:formats) { { badge_name: "%{first_name} %{maiden_name}" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unknown names in the format badge_name: maiden_name")
      end
    end

    context "with the same unknown name in two placeholders" do
      let(:formats) { { badge_name: "%{maiden_name} (%{maiden_name})" } }

      it "raises an ArgumentError exception that lists it once" do
        expect { output }.to raise_error(ArgumentError, "Unknown names in the format badge_name: maiden_name")
      end
    end

    context "with a format that includes itself" do
      let(:formats) { { badge_name: "%{badge_name}" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "The format includes itself: badge_name > badge_name")
      end
    end

    context "with two formats that include each other" do
      let(:formats) { { badge_name: "%{door_name}", door_name: "%{badge_name}" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "The format includes itself: badge_name > door_name > badge_name")
      end
    end

    context "with a default format that includes itself under its other name" do
      let(:formats) { { sorted_name: "%{sortable_name}" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "The format includes itself: sorted_name > sorted_name")
      end
    end

    context "with a default format that includes itself through another" do
      let(:formats) { { informal_first_name: "%{informal_standard_name}" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "The format includes itself: informal_first_name > informal_standard_name > informal_first_name")
      end
    end

    context "with a space in the format name" do
      let(:formats) { { "badge name" => "%{first_name}" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, 'Expected a format name such as badge_name, got: "badge name"')
      end
    end

    context "with the name of a part" do
      let(:formats) { { last_name: "%{first_name}" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "The format name is already used by PersonName: last_name")
      end
    end

    context "with the name of a public method" do
      let(:formats) { { match_key: "%{first_name}" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "The format name is already used by PersonName: match_key")
      end
    end

    context "with the name of a private method" do
      let(:formats) { { format: "%{first_name}" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "The format name is already used by PersonName: format")
      end
    end

    context "with the name of a value that is only for formats" do
      let(:formats) { { name_suffix_without_period: "%{first_name}" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "The format name is already used by PersonName: name_suffix_without_period")
      end
    end

    context "when the ArgumentError exception is rescued" do
      let(:name) { Nomenclator.parse("William Carter") }

      before do
        Nomenclator.configure { |config| config.add_formats(full_name: "%{last_name}", badge_name: "%{maiden_name}") }
      rescue ArgumentError
        nil
      end

      it "keeps the formats as they were" do
        expect(name.full_name).to eq("William Carter")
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
