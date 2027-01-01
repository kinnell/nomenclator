# frozen_string_literal: true

RSpec.describe Nomenclator::Model::PersonNameValidator do
  let(:person_class) do
    Class.new(ActiveRecord::Base) do
      include Nomenclator::Model

      self.table_name = "people"

      nomenclates :name
      validates :name, person_name: true
    end
  end

  before do
    stub_const("Person", person_class)
    person.validate
  end

  ##############################################################################
  ## Validating a name
  ##############################################################################

  describe "Validating a name" do
    context "with a usable name" do
      let(:person) { person_class.new(name: "John Smith") }

      it "adds no errors" do
        expect(person.errors).to be_empty
      end
    end

    context "with nil" do
      let(:person) { person_class.new(name: nil) }

      it "adds no errors" do
        expect(person.errors).to be_empty
      end
    end

    context "with empty text in every column" do
      let(:person) { person_class.new(first_name: "", middle_name: "", last_name: "", name_suffix: "") }

      it "adds a :blank_name error" do
        expect(person.errors.details).to eq(name: [{ error: :blank_name }])
      end
    end

    context "with digits" do
      let(:person) { person_class.new(name: "12345") }

      it "adds a :non_name_content error" do
        expect(person.errors.details).to eq(name: [{ error: :non_name_content }])
      end
    end

    context "with a placeholder" do
      let(:person) { person_class.new(name: "Patient Smith") }

      it "adds a :placeholder_name error" do
        expect(person.errors.details).to eq(name: [{ error: :placeholder_name }])
      end
    end

    context "with a test record" do
      let(:person) { person_class.new(name: "Test Person") }

      it "adds a :test_record error" do
        expect(person.errors.details).to eq(name: [{ error: :test_record }])
      end
    end

    context "with an organization" do
      let(:person) { person_class.new(name: "Acme LLC") }

      it "adds an :organization_name error" do
        expect(person.errors.details).to eq(name: [{ error: :organization_name }])
      end
    end

    context "with an organization in quotes" do
      let(:person) { person_class.new(name: '"Acme LLC"') }

      it "adds an :organization_name error" do
        expect(person.errors.details).to eq(name: [{ error: :organization_name }])
      end
    end

    context "with more than 255 characters" do
      let(:person) { person_class.new(first_name: "John", last_name: "S#{'m' * 255}") }

      it "adds a :name_too_long error" do
        expect(person.errors.details).to eq(name: [{ error: :name_too_long }])
      end
    end

    context "with only a last name" do
      let(:person) { person_class.new(name: "Smith") }

      it "adds no errors" do
        expect(person.errors).to be_empty
      end
    end

    context "when a column changes to a placeholder after the name was assigned" do
      let(:person) { person_class.new(name: "John Smith").tap { |record| record.last_name = "Unknown" } }

      it "validates the new name" do
        expect(person.errors.details).to eq(name: [{ error: :placeholder_name }])
      end
    end
  end

  ##############################################################################
  ## Rejecting other issues
  ##############################################################################

  describe "Rejecting other issues with :also_reject" do
    let(:person_class) do
      Class.new(ActiveRecord::Base) do
        include Nomenclator::Model

        self.table_name = "people"

        nomenclates :name
        validates :name, person_name: { also_reject: %i[incomplete_name multiple_people] }
      end
    end

    context "with an issue that is listed" do
      let(:person) { person_class.new(name: "Smith") }

      it "adds an error" do
        expect(person.errors.details).to eq(name: [{ error: :incomplete_name }])
      end
    end

    context "with an issue that is not listed" do
      let(:person) { person_class.new(name: "Baby Boy Smith") }

      it "adds no errors" do
        expect(person.errors).to be_empty
      end
    end

    context "with an issue that is always rejected" do
      let(:person) { person_class.new(name: "12345") }

      it "adds an error" do
        expect(person.errors.details).to eq(name: [{ error: :non_name_content }])
      end
    end

    context "with 'possible_placeholder'" do
      let(:person_class) do
        Class.new(ActiveRecord::Base) do
          include Nomenclator::Model

          self.table_name = "people"

          nomenclates :name
          validates :name, person_name: { also_reject: [:possible_placeholder] }
        end
      end

      let(:person) { person_class.new(name: "John Doe") }

      it "adds an error" do
        expect(person.errors.details).to eq(name: [{ error: :possible_placeholder }])
      end
    end
  end

  ##############################################################################
  ## Requiring a name
  ##############################################################################

  describe "Requiring a name with :presence" do
    let(:person_class) do
      Class.new(ActiveRecord::Base) do
        include Nomenclator::Model

        self.table_name = "people"

        nomenclates :name
        validates :name, presence: true, person_name: { allow_blank: true }
      end
    end

    context "with nil" do
      let(:person) { person_class.new(name: nil) }

      it "adds one :blank error" do
        expect(person.errors.details).to eq(name: [{ error: :blank }])
      end
    end

    context "with empty text in every column" do
      let(:person) { person_class.new(first_name: "", last_name: "") }

      it "adds one :blank error" do
        expect(person.errors.details).to eq(name: [{ error: :blank }])
      end
    end

    context "with 'N/A' in a column" do
      let(:person) { person_class.new(last_name: "N/A") }

      it "adds one :blank error" do
        expect(person.errors.details).to eq(name: [{ error: :blank }])
      end
    end

    context "with a usable name" do
      let(:person) { person_class.new(name: "John Smith") }

      it "adds no errors" do
        expect(person.errors).to be_empty
      end
    end
  end

  ##############################################################################
  ## Validating text
  ##############################################################################

  describe "Validating text" do
    let(:person_class) do
      Class.new do
        include ActiveModel::Model
        include Nomenclator::Model

        attr_accessor :full_name

        validates :full_name, person_name: true
      end
    end

    context "with a usable name" do
      let(:person) { person_class.new(full_name: "SMITH, JOHN") }

      it "adds no errors" do
        expect(person.errors).to be_empty
      end
    end

    context "with a test record" do
      let(:person) { person_class.new(full_name: "Test Person") }

      it "adds a :test_record error" do
        expect(person.errors.details).to eq(full_name: [{ error: :test_record }])
      end
    end

    context "with a hash that has an unknown field" do
      let(:person) { person_class.new(full_name: { maiden_name: "Smith" }) }

      it "adds a :non_name_content error instead of raising an exception" do
        expect(person.errors.details).to eq(full_name: [{ error: :non_name_content }])
      end
    end
  end

  describe "Validating a Person Name in a form object" do
    let(:person_class) do
      Class.new do
        include ActiveModel::Model
        include Nomenclator::Model

        attr_accessor :full_name

        validates :full_name, person_name: { also_reject: [:incomplete_name] }
      end
    end

    context "with a usable name" do
      let(:person) { person_class.new(full_name: Nomenclator::PersonName.new(first_name: "Mary Ann", last_name: "Smith")) }

      it "adds no errors" do
        expect(person.errors).to be_empty
      end
    end

    context "with a first name of two words and no last name" do
      let(:person) { person_class.new(full_name: Nomenclator::PersonName.new(first_name: "Mary Ann")) }

      it "adds an :incomplete_name error" do
        expect(person.errors.details).to eq(full_name: [{ error: :incomplete_name }])
      end
    end
  end

  ##############################################################################
  ## Describing issues in error messages
  ##############################################################################

  describe "Describing issues in error messages" do
    let(:person) { person_class.new(name: "Unknown") }

    context "with the default messages" do
      it "describes the issue" do
        expect(person.errors.full_messages).to eq(["Name cannot be a placeholder"])
      end
    end

    context "when the app translates the issue" do
      before { I18n.backend.store_translations(:en, errors: { messages: { placeholder_name: "is not a real name" } }) }

      after { I18n.reload! }

      it "uses the message from the app" do
        expect(person.errors.full_messages).to eq(["Name is not a real name"])
      end
    end

    context "when the app loaded its own locale file before the model" do
      let(:script) do
        <<~RUBY
          require "nomenclator"
          require "active_model"
          require "tempfile"

          locale_file = Tempfile.new(["en", ".yml"])
          locale_file.write("en: { errors: { messages: { placeholder_name: is not a real name } } }")
          locale_file.flush
          I18n.load_path << locale_file.path

          person_class = Class.new do
            include ActiveModel::Model
            include Nomenclator::Model

            def self.name = "Person"

            attr_accessor :full_name

            validates :full_name, person_name: true
          end

          person = person_class.new(full_name: "Unknown")
          person.validate
          puts person.errors.full_messages
        RUBY
      end

      it "uses the message from the app" do
        expect(script).to print_in_a_new_process("Full name is not a real name")
      end
    end

    context "with a :message" do
      let(:person_class) do
        Class.new(ActiveRecord::Base) do
          include Nomenclator::Model

          self.table_name = "people"

          nomenclates :name
          validates :name, person_name: { message: "looks wrong" }
        end
      end

      it "uses it" do
        expect(person.errors.full_messages).to eq(["Name looks wrong"])
      end
    end

    context "with the default message for each issue" do
      let(:person_class) do
        Class.new(ActiveRecord::Base) do
          include Nomenclator::Model

          self.table_name = "people"

          nomenclates :name
          validates :name, person_name: { also_reject: %i[incomplete_name multiple_people newborn_placeholder possible_placeholder] }
        end
      end

      context "with the 'blank_name' issue" do
        let(:person) { person_class.new(first_name: "", last_name: "") }

        it "describes the issue" do
          expect(person.errors.full_messages).to eq(["Name cannot be blank"])
        end
      end

      context "with the 'incomplete_name' issue" do
        let(:person) { person_class.new(name: "Smith") }

        it "describes the issue" do
          expect(person.errors.full_messages).to eq(["Name must have a first and last name"])
        end
      end

      context "with the 'multiple_people' issue" do
        let(:person) { person_class.new(name: "John & Mary Smith") }

        it "describes the issue" do
          expect(person.errors.full_messages).to eq(["Name must be the name of one person"])
        end
      end

      context "with the 'name_too_long' issue" do
        let(:person) { person_class.new(first_name: "John", last_name: "S#{'m' * 255}") }

        it "describes the issue" do
          expect(person.errors.full_messages).to eq(["Name is too long (maximum is 255 characters)"])
        end
      end

      context "with the 'newborn_placeholder' issue" do
        let(:person) { person_class.new(name: "Baby Boy Smith") }

        it "describes the issue" do
          expect(person.errors.full_messages).to eq(["Name cannot be a placeholder for a newborn"])
        end
      end

      context "with the 'non_name_content' issue" do
        let(:person) { person_class.new(name: "12345") }

        it "describes the issue" do
          expect(person.errors.full_messages).to eq(["Name has characters that do not belong in a name"])
        end
      end

      context "with the 'organization_name' issue" do
        let(:person) { person_class.new(name: "Acme LLC") }

        it "describes the issue" do
          expect(person.errors.full_messages).to eq(["Name cannot be the name of an organization"])
        end
      end

      context "with the 'placeholder_name' issue" do
        let(:person) { person_class.new(name: "Unknown") }

        it "describes the issue" do
          expect(person.errors.full_messages).to eq(["Name cannot be a placeholder"])
        end
      end

      context "with the 'possible_placeholder' issue" do
        let(:person) { person_class.new(name: "John Doe") }

        it "describes the issue" do
          expect(person.errors.full_messages).to eq(["Name may be a placeholder"])
        end
      end

      context "with the 'test_record' issue" do
        let(:person) { person_class.new(name: "Test Person") }

        it "describes the issue" do
          expect(person.errors.full_messages).to eq(["Name cannot be a test record"])
        end
      end
    end
  end
end
