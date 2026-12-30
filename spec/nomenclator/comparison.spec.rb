# frozen_string_literal: true

RSpec.describe Nomenclator::Comparison do
  let(:comparison) { described_class.new(level: :likely, score: 0.9, reasons: [:preferred_name], part_scores: { last_name: 1.0, first_name: 0.9 }) }

  describe "#qualifies?" do
    context "without a minimum and a 'likely' level" do
      let(:output) { comparison.qualifies? }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "without a minimum and a 'possible' level" do
      let(:comparison) { described_class.new(level: :possible, score: 0.84) }
      let(:output) { comparison.qualifies? }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "when :minimum_level is lower" do
      let(:output) { comparison.qualifies?(minimum_level: :possible) }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "when :minimum_level is the same" do
      let(:output) { comparison.qualifies?(minimum_level: :likely) }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "when :minimum_level is higher" do
      let(:output) { comparison.qualifies?(minimum_level: :exact) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "when :minimum_score is the same" do
      let(:output) { comparison.qualifies?(minimum_score: 0.9) }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "when :minimum_score is higher" do
      let(:output) { comparison.qualifies?(minimum_score: 0.91) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "when only :minimum_score is given and the level is 'possible'" do
      let(:comparison) { described_class.new(level: :possible, score: 0.84) }
      let(:output) { comparison.qualifies?(minimum_score: 0.8) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "when both minimums are reached and the level is 'possible'" do
      let(:comparison) { described_class.new(level: :possible, score: 0.84) }
      let(:output) { comparison.qualifies?(minimum_level: :possible, minimum_score: 0.8) }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "when both minimums are reached" do
      let(:output) { comparison.qualifies?(minimum_level: :likely, minimum_score: 0.9) }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "when only :minimum_level is reached" do
      let(:output) { comparison.qualifies?(minimum_level: :likely, minimum_score: 0.95) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "when only :minimum_score is reached" do
      let(:output) { comparison.qualifies?(minimum_level: :exact, minimum_score: 0.9) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "when the names are not comparable" do
      let(:comparison) { described_class.new(level: :not_comparable) }

      context "without a minimum" do
        let(:output) { comparison.qualifies? }

        it "is false" do
          expect(output).to be(false)
        end
      end

      context "when :minimum_level is 'possible'" do
        let(:output) { comparison.qualifies?(minimum_level: :possible) }

        it "is false" do
          expect(output).to be(false)
        end
      end

      context "when :minimum_score is 0.0" do
        let(:output) { comparison.qualifies?(minimum_score: 0.0) }

        it "is false" do
          expect(output).to be(false)
        end
      end
    end

    context "when :minimum_level is unknown" do
      let(:output) { comparison.qualifies?(minimum_level: :certain) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected :minimum_level to be one of :possible, :likely, :exact, got: :certain")
      end
    end

    context "when :minimum_level is 'none'" do
      let(:output) { comparison.qualifies?(minimum_level: :none) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected :minimum_level to be one of :possible, :likely, :exact, got: :none")
      end
    end

    context "when :minimum_score is above 1" do
      let(:output) { comparison.qualifies?(minimum_score: 5) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected :minimum_score to be a number from 0 to 1, got: 5")
      end
    end

    context "when :minimum_score is a level" do
      let(:output) { comparison.qualifies?(minimum_score: :likely) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected :minimum_score to be a number from 0 to 1, got: :likely")
      end
    end

    context "with a misspelled minimum" do
      let(:output) { comparison.qualifies?(minimun_level: :exact) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "unknown keyword: :minimun_level")
      end
    end

    context "when :minimum_score is below 0" do
      let(:output) { comparison.qualifies?(minimum_score: -0.1) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected :minimum_score to be a number from 0 to 1, got: -0.1")
      end
    end

    context "when :minimum_score is 0" do
      let(:output) { comparison.qualifies?(minimum_score: 0) }

      it "is true" do
        expect(output).to be(true)
      end
    end

    context "when :minimum_score is 1" do
      let(:output) { comparison.qualifies?(minimum_score: 1) }

      it "is false" do
        expect(output).to be(false)
      end
    end

    context "when :minimum_score is just above 1" do
      let(:output) { comparison.qualifies?(minimum_score: 1.01) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Expected :minimum_score to be a number from 0 to 1, got: 1.01")
      end
    end
  end

  describe "#comparable?" do
    context "with a level" do
      it "is true" do
        expect(comparison).to be_comparable
      end
    end

    context "when the names are not comparable" do
      let(:comparison) { described_class.new(level: :not_comparable) }

      it "is false" do
        expect(comparison).not_to be_comparable
      end
    end
  end

  describe "#to_h" do
    it "returns every value" do
      expect(comparison.to_h).to eq({ level: :likely, score: 0.9, reasons: [:preferred_name], part_scores: { last_name: 1.0, first_name: 0.9 } })
    end
  end

  describe "Behaving as an immutable value" do
    let(:same_comparison) { described_class.new(comparison.to_h) }

    it "is frozen" do
      expect(comparison).to be_frozen
    end

    it "is equal to a Comparison with the same values" do
      expect(comparison).to eq(same_comparison)
    end

    it "has the same hash as a Comparison with the same values" do
      expect(comparison.hash).to eq(same_comparison.hash)
    end

    it "freezes the :reasons" do
      expect(comparison.reasons).to be_frozen
    end

    it "freezes the :part_scores" do
      expect(comparison.part_scores).to be_frozen
    end

    context "with a Comparison that has another score" do
      let(:other_comparison) { described_class.new({ **comparison.to_h, score: 0.8 }) }

      it "is not equal" do
        expect(comparison).not_to eq(other_comparison)
      end

      it "has another hash" do
        expect(comparison.hash).not_to eq(other_comparison.hash)
      end
    end

    context "with a hash of the same values" do
      let(:other_object) { comparison.to_h }

      it "is not equal" do
        expect(comparison).not_to eq(other_object)
      end
    end

    it "is a duplicate of a Comparison with the same values" do
      expect([comparison, same_comparison].uniq).to eq([comparison])
    end
  end
end
