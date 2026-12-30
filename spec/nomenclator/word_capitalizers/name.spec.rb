# frozen_string_literal: true

RSpec.describe Nomenclator.const_get(:WordCapitalizers)::Name do
  let(:output) { described_class.call(word) }

  describe "Capitalizing names that start with 'Mac'" do
    context "with a consonant after 'Mac'" do
      let(:word) { "MACDONALD" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("MacDonald")
      end
    end

    context "with an exception" do
      let(:word) { "MACLOVIA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Maclovia")
      end
    end

    context "with a last name that has a vowel after 'Mac'" do
      let(:word) { "MACARTHUR" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macarthur")
      end
    end
  end

  describe "Repairing stray capitals" do
    context "with two capitals at the start of a first name" do
      let(:word) { "JOhn" }

      it "uses title case" do
        expect(output).to eq("John")
      end
    end

    context "with a last name that has a vowel after 'Mac'" do
      let(:word) { "MACARTHUr" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macarthur")
      end
    end

    context "with an all-caps particle of two letters in a hyphenated word" do
      let(:word) { "Smith-DE" }

      it "uses title case for the particle" do
        expect(output).to eq("Smith-De")
      end
    end
  end
end
