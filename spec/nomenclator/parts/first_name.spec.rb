# frozen_string_literal: true

RSpec.describe Nomenclator::FirstName do
  describe ".capitalize" do
    let(:output) { described_class.capitalize(input) }

    context "with a name that is already clean" do
      let(:input) { "Kinnell" }

      it "keeps it" do
        expect(output).to eq("Kinnell")
      end
    end

    context "with a name in a single case" do
      let(:input) { " MARY  ANN " }

      it "changes only the case" do
        expect(output).to eq(" Mary  Ann ")
      end
    end

    context "with initials" do
      let(:input) { "TJ" }

      it "keeps them" do
        expect(output).to eq("TJ")
      end
    end

    context "with a name that only has a second capital as a last name" do
      let(:input) { "MACARTHUR" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macarthur")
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

    context "with a name that is already clean" do
      let(:input) { "Kinnell" }

      it "keeps it" do
        expect(output).to eq("Kinnell")
      end
    end

    context "with a name in a single case" do
      let(:input) { " MARY  ANN " }

      it "corrects the case and the whitespace" do
        expect(output).to eq("Mary Ann")
      end
    end

    context "with initials" do
      let(:input) { "TJ" }

      it "keeps them" do
        expect(output).to eq("TJ")
      end
    end

    context "with a name that only has a second capital as a last name" do
      let(:input) { "MACARTHUR" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macarthur")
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
