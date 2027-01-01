# frozen_string_literal: true

RSpec.describe Nomenclator do
  describe ".parse" do
    let(:output) { described_class.parse(input) }

    context "with an ordinary name" do
      let(:input) { "John Smith" }

      it "returns a valid Person Name" do
        expect(output).to be_valid
      end
    end

    context "when the input is nil" do
      let(:input) { nil }

      it "returns an invalid Person Name" do
        expect(output).not_to be_valid
      end
    end

    context "with text that is not a name" do
      let(:input) { "12345" }

      it "returns an invalid Person Name" do
        expect(output).not_to be_valid
      end
    end
  end

  describe "Choosing how to read the input of .parse" do
    let(:output) { described_class.parse(input) }

    context "with text" do
      let(:input) { "SMITH,JOHN A JR" }

      it "reads it as a whole name" do
        expect(output).to eq(described_class.parse_text("SMITH,JOHN A JR"))
      end
    end

    context "with a hash" do
      let(:input) { { first_name: "JOHN A", last_name: "SMITH JR" } }

      it "reads each field" do
        expect(output).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
      end

      it "keeps the hash as the :raw_input" do
        expect(output.raw_input).to eq({ first_name: "JOHN A", last_name: "SMITH JR" })
      end
    end

    context "with string keys and aliases" do
      let(:input) { { "given" => "JOHN", "surname" => "SMITH" } }

      it "reads each field" do
        expect(output).to have_attributes(first_name: "John", last_name: "Smith")
      end
    end

    context "with an empty hash" do
      let(:input) { {} }

      it "returns a blank Person Name" do
        expect(output).to be_blank
      end
    end

    context "with an unknown field" do
      let(:input) { { maiden_name: "Smith" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unknown name fields: maiden_name")
      end
    end
  end

  describe ".parse_text" do
    let(:output) { described_class.parse_text(input) }

    context "with a name" do
      let(:input) { "SMITH,JOHN A JR" }

      it "returns the Person Name" do
        expect(output).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with nil" do
      let(:input) { nil }

      it "returns a blank Person Name" do
        expect(output).to be_blank
      end
    end

    context "with a hash" do
      let(:input) { { maiden_name: "Smith" } }

      it "returns an invalid Person Name instead of reading the fields" do
        expect(output).not_to be_valid
      end
    end
  end

  describe ".parse_fields" do
    let(:output) { described_class.parse_fields(first_name: "John A", last_name: "Smith Jr") }

    it "returns the Person Name" do
      expect(output).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
    end
  end

  describe ".capitalize" do
    context "with a full name" do
      let(:output) { described_class.capitalize("TJ DEL ROSARIO JR") }

      it "changes only the capitalization" do
        expect(output).to eq("TJ Del Rosario Jr")
      end
    end

    context "with :as" do
      let(:output) { described_class.capitalize("MARY ANN", as: :first_name) }

      it "capitalizes that part" do
        expect(output).to eq("Mary Ann")
      end
    end

    context "when the text is nil" do
      let(:output) { described_class.capitalize(nil) }

      it "returns nil" do
        expect(output).to be_nil
      end
    end
  end

  describe ".normalize" do
    context "with a full name" do
      let(:output) { described_class.normalize("  SMITH,JOHN  A JR ") }

      it "cleans it up without splitting it" do
        expect(output).to eq("Smith,John A Jr")
      end
    end

    context "with :as" do
      let(:output) { described_class.normalize("JR", as: :name_suffix) }

      it "uses the rules for that part" do
        expect(output).to eq("Jr.")
      end
    end

    context "with :first_name in :as" do
      let(:output) { described_class.normalize("KINNELL", as: :first_name) }

      it "uses the rules for a first name" do
        expect(output).to eq("Kinnell")
      end
    end

    context "with an alias in :as" do
      let(:output) { described_class.normalize("O’BRIEN", as: :last) }

      it "uses the rules for the part" do
        expect(output).to eq("O'Brien")
      end
    end

    context "when the text is blank" do
      let(:output) { described_class.normalize(" ") }

      it "returns nil" do
        expect(output).to be_nil
      end
    end

    context "when the text is nil" do
      let(:output) { described_class.normalize(nil) }

      it "returns nil" do
        expect(output).to be_nil
      end
    end

    context "with an unknown part" do
      let(:output) { described_class.normalize("Smith", as: :maiden_name) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unknown name part: :maiden_name")
      end
    end

    context "with an alias of a part that cannot be normalized" do
      let(:output) { described_class.normalize("MD", as: :title_suffix) }

      it "raises an ArgumentError exception with the alias" do
        expect { output }.to raise_error(ArgumentError, "Unknown name part: :title_suffix")
      end
    end
  end

  describe ".parse!" do
    let(:output) { described_class.parse!(input) }

    context "with an ordinary name" do
      let(:input) { "John Smith" }

      it "returns the Person Name" do
        expect(output).to have_attributes(first_name: "John", last_name: "Smith")
      end
    end

    context "with fields" do
      let(:input) { { first_name: "JOHN", last_name: "SMITH" } }

      it "returns the Person Name" do
        expect(output).to have_attributes(first_name: "John", last_name: "Smith")
      end
    end

    context "with fields that are not a name" do
      let(:input) { { first_name: "John", last_name: "12345" } }

      it "raises a Nomenclator::InvalidNameError exception with the 'non_name_content' issue" do
        expect { output }.to raise_error(Nomenclator::InvalidNameError, "Name is invalid: non_name_content")
      end
    end

    context "with blank text" do
      let(:input) { "" }

      it "raises a Nomenclator::InvalidNameError exception with the 'blank_name' issue" do
        expect { output }.to raise_error(Nomenclator::InvalidNameError, "Name is invalid: blank_name")
      end

      it "gives the exception the issues" do
        expect { output }.to raise_error(having_attributes(issues: [:blank_name]))
      end
    end

    context "with text that is not a name" do
      let(:input) { "☃ ☃" }

      it "raises a Nomenclator::InvalidNameError exception with the 'non_name_content' issue" do
        expect { output }.to raise_error(Nomenclator::InvalidNameError, "Name is invalid: non_name_content")
      end
    end

    context "with an organization" do
      let(:input) { "Acme LLC" }

      it "raises a Nomenclator::InvalidNameError exception with the 'organization_name' issue" do
        expect { output }.to raise_error(Nomenclator::InvalidNameError, "Name is invalid: organization_name")
      end
    end

    context "when the app rescues every error from the gem" do
      it "raises a Nomenclator::Error exception" do
        expect { described_class.parse!("") }.to raise_error(Nomenclator::Error)
      end
    end
  end

  describe "Parsing a formatted name again" do
    let(:name) { described_class.parse(input) }
    let(:output) { described_class.parse(name.full_name) }

    context "with a middle initial and a suffix" do
      let(:input) { "SMITH,JOHN A JR" }

      it "changes nothing" do
        expect(output).to eq(name)
      end
    end

    context "with a particle" do
      let(:input) { "maria de la cruz" }

      it "changes nothing" do
        expect(output).to eq(name)
      end
    end

    context "with a last name that starts with 'Mc'" do
      let(:input) { "ANN MCDONALD" }

      it "changes nothing" do
        expect(output).to eq(name)
      end
    end
  end

  describe ".configuration" do
    it "returns a Configuration instance" do
      expect(described_class.configuration).to be_a(Nomenclator::Configuration)
    end

    it "memoizes the Configuration instance" do
      expect(described_class.configuration).to equal(described_class.configuration)
    end
  end

  describe ".configure" do
    it "yields the Configuration instance" do
      expect { |block| described_class.configure(&block) }.to yield_with_args(Nomenclator::Configuration)
    end
  end

  describe ".reset_configuration!" do
    let!(:original_configuration) { described_class.configuration }

    before { described_class.reset_configuration! }

    it "replaces the Configuration with a fresh instance" do
      expect(described_class.configuration).not_to equal(original_configuration)
    end
  end

  describe ".constants" do
    it "only includes the public API" do
      expect(described_class.constants).to contain_exactly(:Comparison, :Configuration, :Error, :FirstName, :FullName, :InvalidNameError, :LastName, :MiddleName, :Model, :NameSuffix, :PersonName, :PreferredName, :VERSION)
    end
  end
end
