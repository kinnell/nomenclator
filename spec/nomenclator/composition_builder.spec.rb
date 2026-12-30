# frozen_string_literal: true

RSpec.describe "Building the options for composed_of" do
  let(:account_class) do
    Class.new(ActiveRecord::Base) do
      self.table_name = "accounts"

      composed_of :owner_name, Nomenclator.composition_options({
        mapping: {
          owner_fname: :first_name,
          owner_lname: :last_name,
          owner_suffix: :name_suffix,
        },
      })
    end
  end

  let(:account) { account_class.new(owner_fname: "Ann", owner_lname: "Lee", owner_suffix: "Sr.") }

  after { account_class.delete_all }

  describe "Assigning a value" do
    context "with text" do
      before { account.owner_name = "SMITH,JOHN JR" }

      it "parses it" do
        expect(account).to have_attributes(owner_fname: "John", owner_lname: "Smith", owner_suffix: "Jr.")
      end
    end

    context "with a Person Name" do
      before { account.owner_name = Nomenclator::PersonName.new(first_name: "John", last_name: "Smith") }

      it "writes its parts and clears the rest" do
        expect(account).to have_attributes(owner_fname: "John", owner_lname: "Smith", owner_suffix: nil)
      end
    end

    context "with a hash" do
      before { account.owner_name = { first_name: "JOHN", last_name: "SMITH JR" } }

      it "reads each field" do
        expect(account).to have_attributes(owner_fname: "John", owner_lname: "Smith", owner_suffix: "Jr.")
      end
    end

    context "with a hash that has string keys" do
      before { account.owner_name = { "first_name" => "JOHN", "last_name" => "SMITH JR" } }

      it "reads each field" do
        expect(account).to have_attributes(owner_fname: "John", owner_lname: "Smith", owner_suffix: "Jr.")
      end
    end

    context "with a hash that has indifferent access" do
      before { account.owner_name = ActiveSupport::HashWithIndifferentAccess.new(first_name: "JOHN", last_name: "SMITH JR") }

      it "reads each field" do
        expect(account).to have_attributes(owner_fname: "John", owner_lname: "Smith", owner_suffix: "Jr.")
      end
    end

    context "with an object that converts to a hash" do
      let(:name_params) { Data.define(:to_hash).new(to_hash: { "first_name" => "JOHN", "last_name" => "SMITH JR" }) }

      before { account.owner_name = name_params }

      it "reads each field" do
        expect(account).to have_attributes(owner_fname: "John", owner_lname: "Smith", owner_suffix: "Jr.")
      end
    end

    context "with nil" do
      before { account.owner_name = nil }

      it "clears every column" do
        expect(account).to have_attributes(owner_fname: nil, owner_lname: nil, owner_suffix: nil)
      end

      it "leaves no Person Name" do
        expect(account.owner_name).to be_nil
      end
    end

    context "with blank text" do
      before { account.owner_name = " " }

      it "clears every column" do
        expect(account).to have_attributes(owner_fname: nil, owner_lname: nil, owner_suffix: nil)
      end

      it "leaves no Person Name" do
        expect(account.owner_name).to be_nil
      end
    end

    context "with a hash of blank values" do
      before { account.owner_name = { first_name: "", last_name: "" } }

      it "clears every column" do
        expect(account).to have_attributes(owner_fname: nil, owner_lname: nil, owner_suffix: nil)
      end

      it "leaves no Person Name" do
        expect(account.owner_name).to be_nil
      end
    end
  end

  describe "Reading a Person Name from columns" do
    context "with untidy text" do
      let(:account) { account_class.new(owner_fname: "JOHN A", owner_lname: "SMITH JR") }

      it "returns a clean Person Name" do
        expect(account.owner_name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with a suffix and a credential in the :name_suffix column" do
      let(:account) { account_class.new(owner_fname: "John", owner_lname: "Smith", owner_suffix: "Jr., MD") }
      let(:comparison) { account.owner_name.compare(Nomenclator.parse("John Smith Jr.")) }

      it "moves the credential to the :credentials" do
        expect(account.owner_name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Jr.", credentials: ["MD"])
      end

      it "matches the same name without the credential" do
        expect(comparison.level).to eq(:exact)
      end

      it "leaves the column alone" do
        expect(account.owner_suffix).to eq("Jr., MD")
      end
    end

    context "when the mapping has another order" do
      let(:account_class) do
        Class.new(ActiveRecord::Base) do
          self.table_name = "accounts"

          composed_of :owner_name, Nomenclator.composition_options({
            mapping: {
              owner_suffix: :name_suffix,
              owner_lname: :last_name,
              owner_fname: :first_name,
            },
          })
        end
      end

      it "reads each part from its own column" do
        expect(account.owner_name).to have_attributes(first_name: "Ann", last_name: "Lee", name_suffix: "Sr.")
      end
    end

    context "when every column is nil" do
      let(:account) { account_class.new }

      it "returns nil" do
        expect(account.owner_name).to be_nil
      end
    end
  end

  describe "Finding records by Person Name" do
    let!(:matching_account) { account_class.create!(owner_name: "John Smith") }

    before { account_class.create!(owner_name: "Ann Lee") }

    it "finds only the matching record" do
      expect(account_class.where(owner_name: matching_account.owner_name)).to contain_exactly(matching_account)
    end
  end

  describe "Using the default :mapping" do
    let(:person_class) do
      Class.new(ActiveRecord::Base) do
        self.table_name = "people"

        composed_of :name, Nomenclator.composition_options
      end
    end

    let(:person) { person_class.new(name: "SMITH,JOHN A JR") }

    it "writes each part to the column with the same name" do
      expect(person).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
    end
  end

  describe "Overriding :allow_nil" do
    context "without a :mapping" do
      let(:output) { Nomenclator.composition_options(allow_nil: false) }

      it "keeps the default :mapping" do
        expect(output).to include({
          mapping: { first_name: :first_name, middle_name: :middle_name, last_name: :last_name, name_suffix: :name_suffix },
          allow_nil: false,
        })
      end
    end

    context "when it is false" do
      let(:account_class) do
        Class.new(ActiveRecord::Base) do
          self.table_name = "accounts"

          composed_of :owner_name, Nomenclator.composition_options({
            mapping: {
              owner_fname: :first_name,
              owner_lname: :last_name,
              owner_suffix: :name_suffix,
            },
            allow_nil: false,
          })
        end
      end

      context "with text" do
        before { account.owner_name = "SMITH,JOHN" }

        it "parses it" do
          expect(account).to have_attributes(owner_fname: "John", owner_lname: "Smith", owner_suffix: nil)
        end
      end

      context "with blank text" do
        before { account.owner_name = " " }

        it "clears every column" do
          expect(account).to have_attributes(owner_fname: nil, owner_lname: nil, owner_suffix: nil)
        end

        it "leaves a blank Person Name" do
          expect(account.owner_name.issues).to eq([:blank_name])
        end
      end

      context "with 'N/A'" do
        before { account.owner_name = "N/A" }

        it "clears every column" do
          expect(account).to have_attributes(owner_fname: nil, owner_lname: nil, owner_suffix: nil)
        end

        it "keeps the raw input" do
          expect(account.owner_name.raw_input).to eq("N/A")
        end
      end

      context "with nil" do
        let(:output) { account.owner_name = nil }

        it "raises a NoMethodError exception" do
          expect { output }.to raise_error(NoMethodError)
        end
      end

      context "when every column is nil" do
        let(:account) { account_class.new }

        it "returns a blank Person Name" do
          expect(account.owner_name.issues).to eq([:blank_name])
        end
      end
    end
  end

  describe "Rejecting unknown options" do
    context "with an option that is not supported" do
      let(:output) { Nomenclator.composition_options(class_name: "Name") }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unknown options: class_name. Expected :mapping or :allow_nil")
      end
    end

    context "with columns outside :mapping" do
      let(:output) { Nomenclator.composition_options(owner_fname: :first_name, owner_lname: :last_name) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unknown options: owner_fname, owner_lname. Expected :mapping or :allow_nil")
      end
    end
  end

  describe "Rejecting an invalid mapping" do
    let(:output) { Nomenclator.composition_options(mapping: mapping) }

    context "with an unknown part" do
      let(:mapping) { { maiden: :maiden_name } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unknown name parts: maiden_name")
      end
    end

    context "with a column for the :titles" do
      let(:mapping) { { prefix: :titles, last_name: :last_name } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Name parts that hold a list cannot be mapped to a column: titles")
      end
    end

    context "with a column for the :credentials" do
      let(:mapping) { { last_name: :last_name, degrees: :credentials } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Name parts that hold a list cannot be mapped to a column: credentials")
      end
    end

    context "with two columns for the same part" do
      let(:mapping) { { fname: :given, first: :first_name } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "More than one column for the name parts: first_name")
      end
    end

    context "without any columns" do
      let(:mapping) { {} }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected a mapping of columns to name parts")
      end
    end
  end
end
