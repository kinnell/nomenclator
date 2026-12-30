# frozen_string_literal: true

RSpec.describe Nomenclator::NameSuffix do
  describe ".capitalize" do
    let(:output) { described_class.capitalize(input) }

    context "with a known suffix" do
      let(:input) { " JR " }

      it "changes only the case" do
        expect(output).to eq(" Jr ")
      end
    end

    context "with a Roman numeral" do
      let(:input) { "iii" }

      it "makes it uppercase" do
        expect(output).to eq("III")
      end
    end

    context "with lowercase initials that have periods" do
      let(:input) { "j.d." }

      it "makes them uppercase" do
        expect(output).to eq("J.D.")
      end
    end

    context "with mixed-case initials that have periods" do
      let(:input) { "M.d." }

      it "keeps them" do
        expect(output).to eq("M.d.")
      end
    end

    context "with an unknown suffix after a known one" do
      let(:input) { "JR., ESQ" }

      it "keeps the unknown suffix" do
        expect(output).to eq("Jr., ESQ")
      end
    end

    context "with an organization name" do
      let(:input) { " ACME  LLC " }

      it "keeps its capitalization" do
        expect(output).to eq(" ACME  LLC ")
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

    context "with a known suffix" do
      let(:input) { " JR " }

      it "uses its standard form" do
        expect(output).to eq("Jr.")
      end
    end

    context "with an unknown suffix" do
      let(:input) { "Jr., MD" }

      it "keeps it" do
        expect(output).to eq("Jr., MD")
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
