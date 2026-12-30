# frozen_string_literal: true

RSpec.describe "Normalizing names and their parts" do
  describe ".normalizer_for" do
    context "with :first_name" do
      let(:normalizer) { Nomenclator.normalizer_for(:first_name) }

      it "capitalizes text in a single case" do
        expect(normalizer.call("MARY ANN")).to eq("Mary Ann")
      end

      it "capitalizes a particle in double quotes" do
        expect(normalizer.call("MARIA “DI” ROSSI")).to eq('Maria "Di" Rossi')
      end

      it "keeps initials" do
        expect(normalizer.call("J. R.")).to eq("J. R.")
      end

      it "capitalizes only the first letter of a name that takes a second capital as a last name" do
        expect(normalizer.call("MACARTHUR")).to eq("Macarthur")
      end

      it "corrects stray capitals" do
        expect(normalizer.call("JOhn")).to eq("John")
      end

      it "cleans up whitespace" do
        expect(normalizer.call(" John\u00A0  Paul ")).to eq("John Paul")
      end

      it "turns empty text into nil" do
        expect(normalizer.call("")).to be_nil
      end

      it "turns whitespace into nil" do
        expect(normalizer.call("  ")).to be_nil
      end

      it "keeps nil" do
        expect(normalizer.call(nil)).to be_nil
      end
    end

    context "with :middle_name" do
      let(:normalizer) { Nomenclator.normalizer_for(:middle_name) }

      it "keeps an initial" do
        expect(normalizer.call("A.")).to eq("A.")
      end

      it "keeps a particle lowercase" do
        expect(normalizer.call("DEL CARMEN")).to eq("del Carmen")
      end

      it "keeps a Georgian initial" do
        expect(normalizer.call("ბ.")).to eq("ბ.")
      end
    end

    context "with :preferred_name" do
      let(:normalizer) { Nomenclator.normalizer_for(:preferred_name) }

      it "capitalizes a name" do
        expect(normalizer.call("JACK")).to eq("Jack")
      end

      it "keeps initials" do
        expect(normalizer.call("TJ")).to eq("TJ")
      end

      it "keeps initials that start with a vowel" do
        expect(normalizer.call("AJ")).to eq("AJ")
      end

      it "keeps initials after another word" do
        expect(normalizer.call("MARY AJ")).to eq("Mary AJ")
      end

      it "reads a two-letter name as a word" do
        expect(normalizer.call("ED")).to eq("Ed")
      end

      it "reads a suffix as a word" do
        expect(normalizer.call("JR")).to eq("Jr")
      end
    end

    context "with :last_name" do
      let(:normalizer) { Nomenclator.normalizer_for(:last_name) }

      it "capitalizes text in a single case" do
        expect(normalizer.call("MCDONALD")).to eq("McDonald")
      end

      it "straightens apostrophes" do
        expect(normalizer.call("O’BRIEN")).to eq("O'Brien")
      end

      it "keeps particles that are lowercase in mixed-case text" do
        expect(normalizer.call("de la Cruz")).to eq("de la Cruz")
      end

      it "capitalizes every particle that starts the name" do
        expect(normalizer.call("DE LA CRUZ")).to eq("De La Cruz")
      end

      it "capitalizes the letter after 'Mac' in a listed name" do
        expect(normalizer.call("MACARTHUR")).to eq("MacArthur")
      end

      it "capitalizes only the first letter of an unlisted name that starts with 'Mac'" do
        expect(normalizer.call("MACOMB")).to eq("Macomb")
      end

      it "corrects stray capitals" do
        expect(normalizer.call("McDONALD")).to eq("McDonald")
      end

      it "keeps the particles and stray capitals of an organization" do
        expect(normalizer.call("DE LA JOhn LLC")).to eq("DE LA JOhn LLC")
      end

      it "leaves a suffix in place" do
        expect(normalizer.call("SMITH JR")).to eq("Smith Jr")
      end

      it "keeps the capitalization of an organization" do
        expect(normalizer.call("ACME LLC")).to eq("ACME LLC")
      end
    end

    context "with :name_suffix" do
      let(:normalizer) { Nomenclator.normalizer_for(:name_suffix) }

      it "standardizes a known suffix" do
        expect(normalizer.call(" JR ")).to eq("Jr.")
      end

      it "keeps an unknown suffix" do
        expect(normalizer.call("Jr., MD")).to eq("Jr., MD")
      end
    end

    context "with :full_name" do
      let(:normalizer) { Nomenclator.normalizer_for(:full_name) }

      it "capitalizes each part" do
        expect(normalizer.call("TJ DEL ROSARIO")).to eq("TJ Del Rosario")
      end

      it "cleans up whitespace and apostrophes" do
        expect(normalizer.call(" MARY  O’BRIEN ")).to eq("Mary O'Brien")
      end

      it "keeps titles and credentials" do
        expect(normalizer.call("DR. MARY LEE, MD")).to eq("Dr. Mary Lee, MD")
      end

      it "keeps the order and punctuation" do
        expect(normalizer.call("SMITH,JOHN A JR")).to eq("Smith,John A Jr")
      end

      it "keeps the capitalization of an organization" do
        expect(normalizer.call("ACME LLC")).to eq("ACME LLC")
      end

      it "replaces brackets with spaces" do
        expect(normalizer.call("JOHN [BOB] SMITH")).to eq("John Bob Smith")
      end

      it "straightens angle quotes" do
        expect(normalizer.call("JOHN «BOB» SMITH")).to eq('John "Bob" Smith')
      end

      it "turns only brackets into nil" do
        expect(normalizer.call("[]")).to be_nil
      end

      it "keeps an organization in parentheses" do
        expect(normalizer.call("JOHN SMITH  (ACME LLC)")).to eq("John Smith (Acme LLC)")
      end

      it "turns empty text into nil" do
        expect(normalizer.call("")).to be_nil
      end
    end

    context "with an alias" do
      it "equals the normalizer for the part" do
        expect(Nomenclator.normalizer_for(:last)).to eq(Nomenclator.normalizer_for(:last_name))
      end
    end

    context "with different parts" do
      it "returns different normalizers" do
        expect(Nomenclator.normalizer_for(:first_name)).not_to eq(Nomenclator.normalizer_for(:last_name))
      end
    end

    context "with a list part" do
      it "raises an ArgumentError exception" do
        expect { Nomenclator.normalizer_for(:titles) }.to raise_error(ArgumentError, "Unknown name part: :titles")
      end
    end

    context "with an alias of a list part" do
      it "raises an ArgumentError exception with the alias" do
        expect { Nomenclator.normalizer_for(:title_suffix) }.to raise_error(ArgumentError, "Unknown name part: :title_suffix")
      end
    end

    context "with an unknown part" do
      it "raises an ArgumentError exception" do
        expect { Nomenclator.normalizer_for(:maiden_name) }.to raise_error(ArgumentError, "Unknown name part: :maiden_name")
      end
    end

    it "can be shared between Ractors" do
      expect(Ractor).to be_shareable(Nomenclator.normalizer_for(:first_name))
    end
  end

  ##############################################################################
  ## Normalizing columns
  ##############################################################################

  describe "Normalizing columns with normalizes" do
    let(:person_class) do
      Class.new(ActiveRecord::Base) do
        include Nomenclator::Model

        self.table_name = "people"

        nomenclates :name

        normalizes :first_name, with: Nomenclator.normalizer_for(:first_name)
        normalizes :middle_name, with: Nomenclator.normalizer_for(:middle_name)
        normalizes :last_name, with: Nomenclator.normalizer_for(:last_name)
        normalizes :name_suffix, with: Nomenclator.normalizer_for(:name_suffix)
      end
    end

    after { person_class.delete_all }

    context "when the columns are assigned" do
      let(:person) { person_class.new(first_name: " JOHN ", middle_name: "", last_name: "MCDONALD", name_suffix: "JR") }

      it "cleans each column" do
        expect(person).to have_attributes(first_name: "John", middle_name: nil, last_name: "McDonald", name_suffix: "Jr.")
      end
    end

    context "with empty text in every column" do
      let(:person) { person_class.new(first_name: "", middle_name: "", last_name: "", name_suffix: "") }

      it "leaves no Person Name" do
        expect(person.name).to be_nil
      end
    end

    context "when a suffix is in the :last_name column" do
      let(:person) { person_class.new(first_name: "JOHN", last_name: "SMITH JR") }

      it "leaves the suffix in the column" do
        expect(person).to have_attributes(last_name: "Smith Jr", name_suffix: nil)
      end

      it "reads the suffix into the Person Name" do
        expect(person.name).to have_attributes(last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "when an untidy Person Name is assigned" do
      let(:person) { person_class.new(name: Nomenclator::PersonName.new(first_name: "JOHN", last_name: "SMITH")) }

      it "returns a name that agrees with the columns" do
        expect(person.name).to have_attributes(first_name: "John", last_name: "Smith")
      end
    end

    context "when finding records by untidy text" do
      let!(:person) { person_class.create!(name: "John McDonald") }

      it "finds the record" do
        expect(person_class.where(last_name: "MCDONALD")).to contain_exactly(person)
      end
    end

    context "when a name with an initial and a suffix is saved and loaded" do
      let(:person) { person_class.create!(name: "SMITH,JOHN A JR") }

      it "loads an equal Person Name" do
        expect(person_class.find(person.id).name).to eq(Nomenclator.parse("SMITH,JOHN A JR"))
      end
    end

    context "when a name with several initials is saved and loaded" do
      let(:person) { person_class.create!(name: "Smith, J.R.") }

      it "loads an equal Person Name" do
        expect(person_class.find(person.id).name).to eq(Nomenclator.parse("Smith, J.R."))
      end
    end

    context "when a name with lowercase particles is saved and loaded" do
      let(:person) { person_class.create!(name: "Maria de la Cruz") }

      it "loads an equal Person Name" do
        expect(person_class.find(person.id).name).to eq(Nomenclator.parse("Maria de la Cruz"))
      end
    end

    context "when a name with a second capital is saved and loaded" do
      let(:person) { person_class.create!(name: "ANN MCDONALD") }

      it "loads an equal Person Name" do
        expect(person_class.find(person.id).name).to eq(Nomenclator.parse("ANN MCDONALD"))
      end
    end
  end
end
