# frozen_string_literal: true

RSpec.describe "Using a Person Name with composed_of" do
  let(:person_class) do
    Class.new(ActiveRecord::Base) do
      self.table_name = "people"

      composed_of :name, {
        class_name: "Nomenclator::PersonName",
        mapping: { first_name: :first_name, middle_name: :middle_name, last_name: :last_name, name_suffix: :name_suffix },
        constructor: ->(first_name, middle_name, last_name, name_suffix) { Nomenclator::PersonName.new(first_name: first_name, middle_name: middle_name, last_name: last_name, name_suffix: name_suffix) },
        converter: ->(text) { Nomenclator.parse(text) },
        allow_nil: true,
      }
    end
  end

  let(:name) { Nomenclator::PersonName.new(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.") }

  after { person_class.delete_all }

  describe "Saving and loading a Person Name" do
    let(:person) { person_class.create!(name: name) }
    let(:saved_person) { person_class.find(person.id) }

    it "writes each part to its column" do
      expect(saved_person).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
    end

    it "loads an equal Person Name" do
      expect(saved_person.name).to eq(name)
    end
  end

  describe "Assigning a Person Name" do
    let(:person) { person_class.new(name: "SMITH,JOHN A JR") }

    it "parses text with the converter" do
      expect(person).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
    end

    context "when the value is nil" do
      before { person.name = nil }

      it "clears every column" do
        expect(person).to have_attributes(name: nil, first_name: nil, middle_name: nil, last_name: nil, name_suffix: nil)
      end
    end
  end

  describe "Finding records by Person Name" do
    let!(:person) { person_class.create!(name: name) }
    let!(:other_person) { person_class.create!(name: "Ann Lee") }
    let(:other_name) { Nomenclator.parse("LEE, ANN") }

    it "finds only the matching record" do
      expect(person_class.where(name: name)).to contain_exactly(person)
    end

    it "finds a record by the same name written differently" do
      expect(person_class.where(name: other_name)).to contain_exactly(other_person)
    end
  end

  describe "Mapping several Person Names to other column names" do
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

        composed_of :billing_name, Nomenclator.composition_options({
          mapping: {
            billing_first: :first,
            billing_last: :last,
          },
        })
      end
    end

    after { account_class.delete_all }

    context "when both names are assigned" do
      let(:account) { account_class.create!(owner_name: "John Smith Jr.", billing_name: "Ann Lee") }
      let(:saved_account) { account_class.find(account.id) }

      it "writes each part to its column" do
        expect(saved_account).to have_attributes(owner_fname: "John", owner_lname: "Smith", owner_suffix: "Jr.", billing_first: "Ann", billing_last: "Lee")
      end

      it "loads the first Person Name" do
        expect(saved_account.owner_name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Jr.")
      end

      it "loads the second Person Name" do
        expect(saved_account.billing_name).to have_attributes(first_name: "Ann", last_name: "Lee")
      end
    end

    context "when a column has untidy text" do
      let(:account) { account_class.create!(owner_fname: "JOHN A", owner_lname: "SMITH JR") }
      let(:saved_account) { account_class.find(account.id) }

      it "loads a clean Person Name" do
        expect(saved_account.owner_name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
      end

      it "leaves the columns alone" do
        expect(saved_account).to have_attributes(owner_fname: "JOHN A", owner_lname: "SMITH JR")
      end
    end
  end
end
