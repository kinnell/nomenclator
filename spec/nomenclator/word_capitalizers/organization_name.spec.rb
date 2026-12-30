# frozen_string_literal: true

RSpec.describe Nomenclator.const_get(:WordCapitalizers)::OrganizationName do
  let(:output) { described_class.call(word) }

  describe "Capitalizing names that start with 'Mac'" do
    context "with an unlisted name that has a vowel after 'Mac'" do
      let(:word) { "MACOMB" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macomb")
      end
    end

    context "with an ordinary word that has an 'h' after 'Mac'" do
      let(:word) { "MACHINE" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machine")
      end
    end

    context "with a well-known last name that has a vowel after 'Mac'" do
      let(:word) { "MACARTHUR" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("MacArthur")
      end
    end

    context "with a consonant after 'Mac'" do
      let(:word) { "MACDONALD" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("MacDonald")
      end
    end

    context "with a listed exception" do
      let(:word) { "MACREADY" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macready")
      end
    end
  end

  describe "Keeping stray capitals" do
    context "with two capitals at the start" do
      let(:word) { "JOhn" }

      it "returns it unchanged" do
        expect(output).to eq("JOhn")
      end
    end

    context "with an all-caps piece of a hyphenated word" do
      let(:word) { "SMITH-Jones" }

      it "returns it unchanged" do
        expect(output).to eq("SMITH-Jones")
      end
    end

    context "with an all-caps particle in a hyphenated word" do
      let(:word) { "Garcia-DE" }

      it "returns it unchanged" do
        expect(output).to eq("Garcia-DE")
      end
    end
  end
end
