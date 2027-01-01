# frozen_string_literal: true

RSpec.describe "Data files" do
  describe "Reading every value as text" do
    context "with the complete first names" do
      let(:path) { SPEC_PATH.join("../lib/nomenclator/data/complete_first_names.yml") }

      it "contains only text" do
        expect(path).to contain_only_text
      end
    end

    context "with the credentials" do
      let(:path) { SPEC_PATH.join("../lib/nomenclator/data/credentials.yml") }

      it "contains only text" do
        expect(path).to contain_only_text
      end

      it "does not repeat a key" do
        expect(path).not_to repeat_a_key
      end
    end

    context "with the flagged phrases" do
      let(:path) { SPEC_PATH.join("../lib/nomenclator/data/flagged_phrases.yml") }

      it "contains only text" do
        expect(path).to contain_only_text
      end

      it "does not repeat a key" do
        expect(path).not_to repeat_a_key
      end
    end

    context "with the formats" do
      let(:path) { SPEC_PATH.join("../lib/nomenclator/data/formats.yml") }

      it "contains only text" do
        expect(path).to contain_only_text
      end

      it "does not repeat a key" do
        expect(path).not_to repeat_a_key
      end
    end

    context "with the missing field values" do
      let(:path) { SPEC_PATH.join("../lib/nomenclator/data/missing_field_values.yml") }

      it "contains only text" do
        expect(path).to contain_only_text
      end

      it "does not repeat a key" do
        expect(path).not_to repeat_a_key
      end
    end

    context "with the name words" do
      let(:path) { SPEC_PATH.join("../lib/nomenclator/data/name_words.yml") }

      it "contains only text" do
        expect(path).to contain_only_text
      end

      it "does not repeat a key" do
        expect(path).not_to repeat_a_key
      end
    end

    context "with the preferred names" do
      let(:path) { SPEC_PATH.join("../lib/nomenclator/data/preferred_names.yml") }

      it "contains only text" do
        expect(path).to contain_only_text
      end

      it "does not repeat a key" do
        expect(path).not_to repeat_a_key
      end
    end

    context "with the spelling variants" do
      let(:path) { SPEC_PATH.join("../lib/nomenclator/data/spelling_variants.yml") }

      it "contains only text" do
        expect(path).to contain_only_text
      end

      it "does not repeat a key" do
        expect(path).not_to repeat_a_key
      end
    end

    context "with the suffixes" do
      let(:path) { SPEC_PATH.join("../lib/nomenclator/data/suffixes.yml") }

      it "contains only text" do
        expect(path).to contain_only_text
      end

      it "does not repeat a key" do
        expect(path).not_to repeat_a_key
      end
    end

    context "with the titles" do
      let(:path) { SPEC_PATH.join("../lib/nomenclator/data/titles.yml") }

      it "contains only text" do
        expect(path).to contain_only_text
      end

      it "does not repeat a key" do
        expect(path).not_to repeat_a_key
      end
    end
  end

  describe "Listing Mac names" do
    let(:data) { YAML.safe_load_file(SPEC_PATH.join("../lib/nomenclator/data/name_words.yml")) }
    let(:names_with_prefix) { data.fetch("last_names_with_mac_prefix") }
    let(:names_without_prefix) { data.fetch("names_without_mac_prefix") }

    it "keeps the last names with a second capital in alphabetical order" do
      expect(names_with_prefix).to eq(names_with_prefix.sort)
    end

    it "lists each last name with a second capital once" do
      expect(names_with_prefix).to match_array(names_with_prefix.uniq)
    end

    it "only lists last names that have a vowel, 'c' or 'h' after 'mac'" do
      expect(names_with_prefix).to all(match(%r{\Amac[aeiouch]}))
    end

    it "keeps the names without a second capital in alphabetical order" do
      expect(names_without_prefix).to eq(names_without_prefix.sort)
    end

    it "lists each name without a second capital once" do
      expect(names_without_prefix).to match_array(names_without_prefix.uniq)
    end

    it "only lists names without a second capital that would get one otherwise" do
      expect(names_without_prefix).to all(match(%r{\Amac[bdfglmnpqrstvw]}))
    end

    it "does not list a name both with and without a second capital" do
      expect(names_with_prefix & names_without_prefix).to be_empty
    end
  end

  describe "Listing preferred names" do
    let(:data) { YAML.safe_load_file(SPEC_PATH.join("../lib/nomenclator/data/preferred_names.yml")) }
    let(:common_names) { data.fetch("common") }
    let(:less_common_names) { data.fetch("less_common") }
    let(:common_pairs) { common_names.flat_map { |first_name, preferred_names| [first_name].product(preferred_names) } }
    let(:less_common_pairs) { less_common_names.flat_map { |first_name, preferred_names| [first_name].product(preferred_names) } }

    it "keeps the common first names in alphabetical order" do
      expect(common_names.keys).to eq(common_names.keys.sort)
    end

    it "keeps the less common first names in alphabetical order" do
      expect(less_common_names.keys).to eq(less_common_names.keys.sort)
    end

    it "does not list a pair as both common and less common" do
      expect(common_pairs & less_common_pairs).to be_empty
    end
  end

  describe "Listing complete first names" do
    let(:first_names) { YAML.safe_load_file(SPEC_PATH.join("../lib/nomenclator/data/complete_first_names.yml")) }

    it "keeps the names in alphabetical order" do
      expect(first_names).to eq(first_names.sort)
    end

    it "lists each name once" do
      expect(first_names).to match_array(first_names.uniq)
    end
  end

  describe "Listing spelling variants" do
    let(:groups) { YAML.safe_load_file(SPEC_PATH.join("../lib/nomenclator/data/spelling_variants.yml")) }

    it "keeps the groups in alphabetical order" do
      expect(groups).to eq(groups.sort)
    end

    it "lists each spelling once" do
      expect(groups.flatten).to match_array(groups.flatten.uniq)
    end
  end
end
