# frozen_string_literal: true

RSpec.describe Nomenclator::LastName do
  describe ".capitalize" do
    let(:output) { described_class.capitalize(input) }

    context "with a typographic apostrophe" do
      let(:input) { "O’BRIEN" }

      it "keeps the apostrophe" do
        expect(output).to eq("O’Brien")
      end
    end

    context "with particles at the start" do
      let(:input) { "DE LA CRUZ" }

      it "capitalizes every particle" do
        expect(output).to eq("De La Cruz")
      end
    end

    context "with a name that has a second capital as a last name" do
      let(:input) { "MACARTHUR" }

      it "capitalizes both letters" do
        expect(output).to eq("MacArthur")
      end
    end

    context "with an organization name" do
      let(:input) { " ACME  LLC " }

      it "changes only its case" do
        expect(output).to eq(" Acme  LLC ")
      end
    end

    context "with empty text" do
      let(:input) { "" }

      it "returns empty text" do
        expect(output).to eq("")
      end
    end

    context "when the text is nil" do
      let(:input) { nil }

      it "returns nil" do
        expect(output).to be_nil
      end
    end
  end

  describe ".normalize" do
    let(:output) { described_class.normalize(input) }

    context "with a typographic apostrophe" do
      let(:input) { "O’BRIEN" }

      it "corrects the case and the apostrophe" do
        expect(output).to eq("O'Brien")
      end
    end

    context "with particles at the start" do
      let(:input) { "DE LA CRUZ" }

      it "capitalizes every particle" do
        expect(output).to eq("De La Cruz")
      end
    end

    context "with a name that has a second capital as a last name" do
      let(:input) { "MACARTHUR" }

      it "capitalizes both letters" do
        expect(output).to eq("MacArthur")
      end
    end

    context "with an organization name" do
      let(:input) { " ACME  LLC " }

      it "keeps its capitalization" do
        expect(output).to eq("ACME LLC")
      end
    end

    context "with only whitespace" do
      let(:input) { "  " }

      it "returns nil" do
        expect(output).to be_nil
      end
    end

    context "when the text is nil" do
      let(:input) { nil }

      it "returns nil" do
        expect(output).to be_nil
      end
    end
  end
end
