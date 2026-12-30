# frozen_string_literal: true

RSpec.describe Nomenclator::FullName do
  describe ".capitalize" do
    let(:output) { described_class.capitalize(input) }

    context "with a name in a single case" do
      let(:input) { "  SMITH,JOHN  A JR " }

      it "changes only the case" do
        expect(output).to eq("  Smith,John  A Jr ")
      end
    end

    context "with initials as the first name" do
      let(:input) { "TJ DEL ROSARIO" }

      it "uses the rules for each part" do
        expect(output).to eq("TJ Del Rosario")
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
      let(:input) { "  SMITH,JOHN  A JR " }

      it "cleans it up without splitting it" do
        expect(output).to eq("Smith,John A Jr")
      end
    end

    context "with initials as the first name" do
      let(:input) { "TJ DEL ROSARIO" }

      it "uses the rules for each part" do
        expect(output).to eq("TJ Del Rosario")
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
