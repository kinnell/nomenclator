# frozen_string_literal: true

RSpec.describe Nomenclator do
  describe "VERSION" do
    it "is defined" do
      expect(described_class::VERSION).not_to be_nil
    end

    it "follows semantic versioning" do
      expect(described_class::VERSION).to match(%r{\A[[:digit:]]+\.[[:digit:]]+\.[[:digit:]]+\z})
    end
  end
end
