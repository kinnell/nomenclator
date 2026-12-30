# frozen_string_literal: true

RSpec.describe Nomenclator::Model::NamePartValidator do
  describe "Validating one part of a name" do
    let(:form_class) do
      Class.new do
        include ActiveModel::Model
        include Nomenclator::Model

        attr_accessor :first_name
        attr_accessor :preferred_name
        attr_accessor :middle_name
        attr_accessor :suffix
        attr_accessor :owner_lname

        validates :first_name, :preferred_name, :middle_name, :suffix, name_part: true
        validates :owner_lname, name_part: { as: :last_name }
      end
    end

    before { form.validate }

    context "with usable parts" do
      let(:form) { form_class.new(first_name: "John", preferred_name: "Jack", middle_name: "A.", suffix: "Jr.", owner_lname: "Smith") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with nil in every part" do
      let(:form) { form_class.new }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with empty text" do
      let(:form) { form_class.new(first_name: "", middle_name: " ", suffix: "", owner_lname: "") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with digits in the first name" do
      let(:form) { form_class.new(first_name: "John2") }

      it "adds a :non_name_content error" do
        expect(form.errors.details).to eq(first_name: [{ error: :non_name_content }])
      end
    end

    context "with 'N/A' as the first name" do
      let(:form) { form_class.new(first_name: "N/A") }

      it "adds a :blank_name error" do
        expect(form.errors.details).to eq(first_name: [{ error: :blank_name }])
      end
    end

    context "with 'N/A' as the middle name" do
      let(:form) { form_class.new(middle_name: "N/A") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with 'Unknown' as the middle name" do
      let(:form) { form_class.new(middle_name: "Unknown") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with a placeholder in a column named with :as" do
      let(:form) { form_class.new(owner_lname: "Unknown") }

      it "adds a :placeholder_name error" do
        expect(form.errors.details).to eq(owner_lname: [{ error: :placeholder_name }])
      end
    end

    context "with digits as the suffix" do
      let(:form) { form_class.new(suffix: "12345") }

      it "adds a :non_name_content error" do
        expect(form.errors.details).to eq(suffix: [{ error: :non_name_content }])
      end
    end

    context "with a known suffix that has a digit" do
      let(:form) { form_class.new(suffix: "2nd") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with a suffix of more than 255 characters" do
      let(:form) { form_class.new(suffix: "a" * 256) }

      it "adds a :name_too_long error" do
        expect(form.errors.details).to eq(suffix: [{ error: :name_too_long }])
      end
    end

    context "with an organization as the last name" do
      let(:form) { form_class.new(owner_lname: "Acme LLC") }

      it "adds an :organization_name error" do
        expect(form.errors.details).to eq(owner_lname: [{ error: :organization_name }])
      end
    end

    context "with an organization in parentheses after the first name" do
      let(:form) { form_class.new(first_name: "JOHN (ACME LLC)") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with digits in an organization in parentheses" do
      let(:form) { form_class.new(first_name: "JOHN (ACME 123 LLC)") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with digits in an organization in double quotes" do
      let(:form) { form_class.new(first_name: 'JOHN "ACME 123 LLC"') }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with digits in an organization in single quotes" do
      let(:form) { form_class.new(first_name: "JOHN 'ACME 123 LLC'") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with digits in an organization after a parenthesis that is not closed" do
      let(:form) { form_class.new(first_name: "JOHN (ACME 123 LLC") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with digits in a trust in parentheses" do
      let(:form) { form_class.new(first_name: "JOHN (SMITH TRUST 2020)") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with a placeholder in an organization in parentheses" do
      let(:form) { form_class.new(first_name: "JOHN (UNKNOWN LLC)") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with digits in parentheses" do
      let(:form) { form_class.new(first_name: "JOHN (12345)") }

      it "adds a :non_name_content error" do
        expect(form.errors.details).to eq(first_name: [{ error: :non_name_content }])
      end
    end

    context "with digits before an organization in parentheses" do
      let(:form) { form_class.new(first_name: "JOHN2 (ACME LLC)") }

      it "adds a :non_name_content error" do
        expect(form.errors.details).to eq(first_name: [{ error: :non_name_content }])
      end
    end

    context "with only an organization in parentheses" do
      let(:form) { form_class.new(owner_lname: "(ACME LLC)") }

      it "adds an :organization_name error" do
        expect(form.errors.details).to eq(owner_lname: [{ error: :organization_name }])
      end
    end

    context "with an organization as the preferred name" do
      let(:form) { form_class.new(preferred_name: "Acme LLC") }

      it "adds an :organization_name error" do
        expect(form.errors.details).to eq(preferred_name: [{ error: :organization_name }])
      end
    end

    context "with a placeholder as the preferred name" do
      let(:form) { form_class.new(preferred_name: "xxx") }

      it "adds a :placeholder_name error" do
        expect(form.errors.details).to eq(preferred_name: [{ error: :placeholder_name }])
      end
    end

    context "with a test record as the preferred name" do
      let(:form) { form_class.new(preferred_name: "Test") }

      it "adds a :test_record error" do
        expect(form.errors.details).to eq(preferred_name: [{ error: :test_record }])
      end
    end

    context "with 'Unknown' as the preferred name" do
      let(:form) { form_class.new(preferred_name: "Unknown") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with 'Blank' as the last name" do
      let(:form) { form_class.new(owner_lname: "Blank") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with 'Nil' as the first name" do
      let(:form) { form_class.new(first_name: "Nil") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with a last name that repeats 'Blank'" do
      let(:form) { form_class.new(owner_lname: "Blank Blank") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with 'None' as the last name" do
      let(:form) { form_class.new(owner_lname: "None") }

      it "adds a :placeholder_name error" do
        expect(form.errors.details).to eq(owner_lname: [{ error: :placeholder_name }])
      end
    end

    context "with 'Test' as the first name" do
      let(:form) { form_class.new(first_name: "Test") }

      it "adds a :test_record error" do
        expect(form.errors.details).to eq(first_name: [{ error: :test_record }])
      end
    end

    context "with two people in the first name" do
      let(:form) { form_class.new(first_name: "John & Mary") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with a suffix of 255 characters" do
      let(:form) { form_class.new(suffix: "x" * 255) }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with a placeholder that is only used as a last name" do
      let(:form) { form_class.new(owner_lname: "No Surname") }

      it "adds a :placeholder_name error" do
        expect(form.errors.details).to eq(owner_lname: [{ error: :placeholder_name }])
      end
    end

    context "with a placeholder for a last name as the first name" do
      let(:form) { form_class.new(first_name: "No Surname") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end
  end

  describe "Naming the attribute and the part with text" do
    let(:form_class) do
      Class.new do
        include ActiveModel::Model
        include Nomenclator::Model

        attr_accessor :first_name
        attr_accessor :surname
        attr_accessor :owner_lname

        validates "first_name", "surname", name_part: true
        validates "owner_lname", name_part: { as: "last" }
      end
    end

    before { form.validate }

    context "with usable parts" do
      let(:form) { form_class.new(first_name: "John", surname: "Smith", owner_lname: "Smith") }

      it "adds no errors" do
        expect(form.errors).to be_empty
      end
    end

    context "with digits in an attribute named like the part" do
      let(:form) { form_class.new(first_name: "12345") }

      it "adds a :non_name_content error" do
        expect(form.errors.details).to eq(first_name: [{ error: :non_name_content }])
      end
    end

    context "with digits in an attribute named like an alias" do
      let(:form) { form_class.new(surname: "12345") }

      it "adds a :non_name_content error" do
        expect(form.errors.details).to eq(surname: [{ error: :non_name_content }])
      end
    end

    context "with a placeholder for a last name in an attribute with :as" do
      let(:form) { form_class.new(owner_lname: "No Surname") }

      it "adds a :placeholder_name error" do
        expect(form.errors.details).to eq(owner_lname: [{ error: :placeholder_name }])
      end
    end
  end

  describe "Rejecting other issues with :also_reject" do
    let(:form_class) do
      Class.new do
        include ActiveModel::Model
        include Nomenclator::Model

        attr_accessor :first_name

        validates :first_name, name_part: { also_reject: [:multiple_people] }
      end
    end

    let(:form) { form_class.new(first_name: "John & Mary") }

    before { form.validate }

    it "adds an error" do
      expect(form.errors.details).to eq(first_name: [{ error: :multiple_people }])
    end
  end

  describe "#initialize" do
    context "with an attribute that is not a name part" do
      let(:output) { described_class.new(attributes: [:owner_lname]) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unknown name parts: owner_lname. Use :as to name the part")
      end
    end

    context "with a list part in :as" do
      let(:output) { described_class.new(attributes: [:degrees], as: :credentials) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unknown name parts: credentials. Use :as to name the part")
      end
    end

    context "with :incomplete_name in :also_reject" do
      let(:output) { described_class.new(attributes: [:first_name], also_reject: [:incomplete_name]) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, %r{\AUnknown issues: incomplete_name\.})
      end
    end
  end
end
