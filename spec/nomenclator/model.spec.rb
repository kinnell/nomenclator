# frozen_string_literal: true

RSpec.describe Nomenclator::Model do
  let(:account_class) do
    Class.new(ActiveRecord::Base) do
      include Nomenclator::Model

      self.table_name = "accounts"

      nomenclates :owner_name, mapping: {
        first_name: :owner_fname,
        last_name: :owner_lname,
        name_suffix: :owner_suffix,
      }
    end
  end

  after { account_class.delete_all }

  ##############################################################################
  ## Connecting name parts to columns
  ##############################################################################

  describe "Connecting name parts to columns" do
    context "when a name is assigned" do
      let(:account) { account_class.new(owner_name: "SMITH,JOHN JR") }

      it "writes each part to its column" do
        expect(account).to have_attributes(owner_fname: "John", owner_lname: "Smith", owner_suffix: "Jr.")
      end
    end

    context "when the columns are assigned" do
      let(:account) { account_class.new(owner_fname: "JOHN", owner_lname: "SMITH", owner_suffix: "JR") }

      it "reads each part from its column" do
        expect(account.owner_name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "when the first name column has two words" do
      let(:account) { account_class.new(owner_fname: "MARY ANN", owner_lname: "SMITH") }

      it "keeps both as the first name" do
        expect(account.owner_name).to have_attributes(first_name: "Mary Ann", middle_name: nil, last_name: "Smith")
      end
    end

    context "when every column is nil" do
      let(:account) { account_class.new(owner_fname: nil, owner_lname: nil, owner_suffix: nil) }

      it "returns nil" do
        expect(account.owner_name).to be_nil
      end

      it "is not present" do
        expect(account.owner_name).not_to be_present
      end
    end

    context "when every column has empty text" do
      let(:account) { account_class.new(owner_fname: "", owner_lname: "", owner_suffix: "") }

      it "returns a Person Name" do
        expect(account.owner_name).to be_a(Nomenclator::PersonName)
      end

      it "is not present" do
        expect(account.owner_name).not_to be_present
      end
    end

    context "when a column has the text 'N/A'" do
      let(:account) { account_class.new(owner_lname: "N/A") }

      it "returns a Person Name" do
        expect(account.owner_name).to be_a(Nomenclator::PersonName)
      end

      it "is not present" do
        expect(account.owner_name).not_to be_present
      end
    end

    context "when the record is saved and loaded" do
      let(:account) { account_class.create!(owner_name: "John Smith Jr.") }
      let(:saved_account) { account_class.find(account.id) }

      it "loads an equal Person Name" do
        expect(saved_account.owner_name).to eq(account.owner_name)
      end
    end

    context "when nil is assigned" do
      let(:account) { account_class.new(owner_name: "John Smith") }

      before { account.owner_name = nil }

      it "clears every column" do
        expect(account).to have_attributes(owner_name: nil, owner_fname: nil, owner_lname: nil, owner_suffix: nil)
      end
    end

    context "when a blank Person Name is assigned" do
      let(:account) { account_class.new(owner_name: "John Smith Jr.") }

      before { account.owner_name = Nomenclator::PersonName.new(last_name: "N/A", name_suffix: "Jr.") }

      it "clears every column" do
        expect(account).to have_attributes(owner_name: nil, owner_fname: nil, owner_lname: nil, owner_suffix: nil)
      end
    end

    context "when blank text is assigned" do
      let(:account) { account_class.new(owner_name: "John Smith Jr.") }

      before { account.owner_name = "N/A" }

      it "clears every column" do
        expect(account).to have_attributes(owner_name: nil, owner_fname: nil, owner_lname: nil, owner_suffix: nil)
      end
    end

    context "without a :mapping" do
      let(:person_class) do
        Class.new(ActiveRecord::Base) do
          include Nomenclator::Model

          self.table_name = "people"

          nomenclates :name
        end
      end

      let(:person) { person_class.new(name: "SMITH,JOHN A JR") }

      it "uses the columns with the same names as the parts" do
        expect(person).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with aliases, text keys and several names" do
      let(:account_class) do
        Class.new(ActiveRecord::Base) do
          include Nomenclator::Model

          self.table_name = "accounts"

          nomenclates :owner_name, mapping: { first: :owner_fname, last: :owner_lname }
          nomenclates "billing_name", mapping: { "given" => "billing_first", "surname" => "billing_last" }
        end
      end

      let(:account) { account_class.new(owner_name: "John Smith", billing_name: "Ann Lee") }

      it "writes the first name to its columns" do
        expect(account).to have_attributes(owner_fname: "John", owner_lname: "Smith")
      end

      it "writes the second name to its columns" do
        expect(account).to have_attributes(billing_first: "Ann", billing_last: "Lee")
      end
    end

    context "when a Person Name with several words in the first name is assigned" do
      let(:account) { account_class.new(owner_name: Nomenclator::PersonName.new(first_name: "Mary Ann", last_name: "Smith")) }

      it "keeps the parts as they were assigned" do
        expect(account.owner_name).to have_attributes(first_name: "Mary Ann", middle_name: nil, last_name: "Smith")
      end
    end
  end

  describe "Overriding :allow_nil" do
    let(:account_class) do
      Class.new(ActiveRecord::Base) do
        include Nomenclator::Model

        self.table_name = "accounts"

        nomenclates :owner_name, mapping: { first_name: :owner_fname, last_name: :owner_lname }, allow_nil: false
      end
    end

    context "when every column is nil" do
      let(:account) { account_class.new }

      it "returns a blank Person Name" do
        expect(account.owner_name).to be_blank
      end

      it "does not return nil" do
        expect(account.owner_name).to be_a(Nomenclator::PersonName)
      end
    end

    context "when a blank Person Name is assigned" do
      let(:account) { account_class.new(owner_name: "John Smith") }

      before { account.owner_name = Nomenclator::PersonName.new(last_name: "N/A", raw_input: "N/A") }

      it "clears every column" do
        expect(account).to have_attributes(owner_fname: nil, owner_lname: nil)
      end

      it "keeps a blank Person Name with the same :raw_input" do
        expect(account.owner_name).to have_attributes(blank?: true, last_name: nil, raw_input: "N/A")
      end
    end

    context "when nil is assigned" do
      let(:account) { account_class.new }

      it "raises a NoMethodError exception" do
        expect { account.owner_name = nil }.to raise_error(NoMethodError)
      end
    end

    context "when a column changes to nil" do
      let(:account) { account_class.new(owner_name: "John Smith") }

      before { account.owner_lname = nil }

      it "returns the parts that are left" do
        expect(account.owner_name).to have_attributes(first_name: "John", last_name: nil)
      end
    end
  end

  describe "Finding records by Person Name" do
    let!(:account) { account_class.create!(owner_name: "John Smith") }

    before { account_class.create!(owner_name: "Ann Lee") }

    it "finds only the matching record" do
      expect(account_class.where(owner_name: Nomenclator.parse("SMITH, JOHN"))).to contain_exactly(account)
    end
  end

  ##############################################################################
  ## Rebuilding a name when its columns change
  ##############################################################################

  describe "Rebuilding a name when its columns change" do
    context "with a new record" do
      let(:account) { account_class.new(owner_name: "John Smith") }

      before { account.owner_lname = "Jones" }

      it "returns the new name" do
        expect(account.owner_name.full_name).to eq("John Jones")
      end
    end

    context "with a saved record" do
      let(:account) { account_class.create!(owner_name: "John Smith") }

      before { account.update!(owner_lname: "Jones") }

      it "returns the new name" do
        expect(account.owner_name.full_name).to eq("John Jones")
      end
    end

    context "when the name was read from the columns before" do
      let(:account) { account_class.new(owner_fname: "John", owner_lname: "Smith") }

      before do
        account.owner_name
        account.owner_lname = "Jones"
      end

      it "returns the new name" do
        expect(account.owner_name.full_name).to eq("John Jones")
      end
    end

    context "when the text in a column is changed in place" do
      let(:account) { account_class.new(owner_fname: "John", owner_lname: "Smith") }

      before do
        account.owner_name
        account.owner_lname << "son"
      end

      it "returns the new name" do
        expect(account.owner_name.full_name).to eq("John Smithson")
      end
    end

    context "when every column changes to nil" do
      let(:account) { account_class.new(owner_name: "John Smith") }

      before { account.assign_attributes(owner_fname: nil, owner_lname: nil) }

      it "returns nil" do
        expect(account.owner_name).to be_nil
      end
    end

    context "when a column changes after nil was assigned" do
      let(:account) { account_class.new(owner_name: nil) }

      before { account.owner_lname = "Smith" }

      it "returns the new name" do
        expect(account.owner_name.last_name).to eq("Smith")
      end
    end

    context "when a column changes on a copy of the record" do
      let(:account) { account_class.new(owner_name: "John Smith") }
      let(:copied_account) { account.dup }

      before { copied_account.owner_lname = "Jones" }

      it "returns the new name for the copy" do
        expect(copied_account.owner_name.full_name).to eq("John Jones")
      end

      it "keeps the name of the original" do
        expect(account.owner_name.full_name).to eq("John Smith")
      end
    end

    context "when one of several names changes" do
      let(:account_class) do
        Class.new(ActiveRecord::Base) do
          include Nomenclator::Model

          self.table_name = "accounts"

          nomenclates :owner_name, mapping: { first: :owner_fname, last: :owner_lname }
          nomenclates :billing_name, mapping: { first: :billing_first, last: :billing_last }
        end
      end

      let(:account) { account_class.new(owner_name: "Dr. John Smith", billing_name: "Dr. Ann Lee") }

      before { account.billing_last = "Jones" }

      it "returns the new name" do
        expect(account.billing_name.full_name).to eq("Ann Jones")
      end

      it "keeps the other name as it was assigned" do
        expect(account.owner_name.formal_name).to eq("Dr. John Smith")
      end
    end

    context "when a column changes in the database" do
      let(:account) { account_class.create!(owner_name: "John Smith") }

      before do
        account_class.where(id: account.id).update_all(owner_lname: "Jones")
        account.reload
      end

      it "returns the new name after a reload" do
        expect(account.owner_name.full_name).to eq("John Jones")
      end
    end
  end

  describe "Keeping parts without a column" do
    let(:account) { account_class.create!(owner_name: "Dr. John Smith") }

    context "when no column changes" do
      it "keeps the title" do
        expect(account.owner_name.titles).to eq(["Dr."])
      end
    end

    context "when a column changes" do
      before { account.owner_lname = "Jones" }

      it "drops the title" do
        expect(account.owner_name.titles).to be_empty
      end
    end

    context "when the record is reloaded" do
      before { account.reload }

      it "drops the title" do
        expect(account.owner_name.titles).to be_empty
      end
    end
  end

  ##############################################################################
  ## Rejecting an invalid setup
  ##############################################################################

  describe "Rejecting an invalid :mapping" do
    let(:model_class) do
      Class.new(ActiveRecord::Base) do
        include Nomenclator::Model
      end
    end

    let(:output) { model_class.nomenclates(:owner_name, mapping: mapping) }

    context "with columns as the keys" do
      let(:mapping) { { owner_fname: :first_name } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unknown name parts: owner_fname. The keys of the mapping are the name parts, and the values are the columns")
      end
    end

    context "with the same column for two parts" do
      let(:mapping) { { first_name: :owner_name, last_name: :owner_name } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "More than one name part for the columns: owner_name")
      end
    end

    context "with a part and its alias" do
      let(:mapping) { { first_name: :owner_fname, given: :owner_given } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "More than one value for the name part: first_name")
      end
    end

    context "with a column for the :titles" do
      let(:mapping) { { titles: :owner_titles, last_name: :owner_lname } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Name parts that hold a list cannot be mapped to a column: titles")
      end
    end

    context "without any parts" do
      let(:mapping) { {} }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected a mapping of name parts to columns")
      end
    end

    context "with the same column as a symbol and as text" do
      let(:mapping) { { first_name: :owner_name, last_name: "owner_name" } }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "More than one name part for the columns: owner_name")
      end
    end
  end

  describe "Rejecting an unknown issue in :also_reject" do
    let(:output) do
      Class.new(ActiveRecord::Base) do
        include Nomenclator::Model

        validates :name, person_name: { also_reject: [:missing_name] }
      end
    end

    it "raises an ArgumentError exception" do
      expect { output }.to raise_error(ArgumentError, %r{\AUnknown issues: missing_name\. Expected any of: blank_name, })
    end
  end

  describe "Rejecting a class without composed_of" do
    let(:output) do
      Class.new do
        include Nomenclator::Model

        nomenclates :name
      end
    end

    it "raises an ArgumentError exception" do
      expect { output }.to raise_error(ArgumentError, %r{\AExpected an Active Record class})
    end
  end
end
