# frozen_string_literal: true

RSpec.describe Nomenclator::MiddleName do
  describe ".capitalize" do
    let(:output) { described_class.capitalize(input) }

    context "with a name in a single case" do
      let(:input) { " ANDREW " }

      it "changes only the case" do
        expect(output).to eq(" Andrew ")
      end
    end

    context "with a particle at the start" do
      let(:input) { "DEL CARMEN" }

      it "makes the particle lowercase" do
        expect(output).to eq("del Carmen")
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

    context "with a name in a single case" do
      let(:input) { " ANDREW " }

      it "corrects the case and the whitespace" do
        expect(output).to eq("Andrew")
      end
    end

    context "with a particle at the start" do
      let(:input) { "DEL CARMEN" }

      it "makes the particle lowercase" do
        expect(output).to eq("del Carmen")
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
