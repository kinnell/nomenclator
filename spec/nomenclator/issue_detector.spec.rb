# frozen_string_literal: true

RSpec.describe "Detecting issues with a Person Name" do
  let(:name) { Nomenclator.parse(input) }

  describe "Accepting ordinary names" do
    context "with a first name and a last name" do
      let(:input) { "John Smith" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with a name in another script" do
      let(:input) { "鈴木 一郎" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end
  end

  describe "Rejecting blank and punctuation-only text" do
    context "with an empty string" do
      let(:input) { "" }

      it "has the 'blank_name' issue" do
        expect(name.issues).to eq([:blank_name])
      end
    end

    context "with a space" do
      let(:input) { " " }

      it "has the 'blank_name' issue" do
        expect(name.issues).to eq([:blank_name])
      end
    end

    context "with a period" do
      let(:input) { "." }

      it "has the 'blank_name' issue" do
        expect(name.issues).to eq([:blank_name])
      end
    end

    context "with a hyphen" do
      let(:input) { "-" }

      it "has the 'blank_name' issue" do
        expect(name.issues).to eq([:blank_name])
      end
    end

    context "with 'N/A'" do
      let(:input) { "N/A" }

      it "has the 'blank_name' issue" do
        expect(name.issues).to eq([:blank_name])
      end
    end

    context "with 'n/a'" do
      let(:input) { "n/a" }

      it "has the 'blank_name' issue" do
        expect(name.issues).to eq([:blank_name])
      end
    end

    context "with punctuation-only parts" do
      let(:name) { Nomenclator::PersonName.new(first_name: "-", last_name: ".") }

      it "has the 'blank_name' issue" do
        expect(name.issues).to eq([:blank_name])
      end
    end
  end

  describe "Rejecting digits, emails, phone numbers and URLs" do
    context "with digits" do
      let(:input) { "12345" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with a phone number after a name" do
      let(:input) { "John Smith 555-0100" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with an email address" do
      let(:input) { "foo@example.com" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with a URL" do
      let(:input) { "https://example.com" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with a numbered generational suffix" do
      let(:input) { "John Smith 3rd" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'www.'" do
      let(:input) { "John www.smith" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with '.com'" do
      let(:input) { "Smith.com" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with '.edu'" do
      let(:input) { "Smith.edu" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with '.gov'" do
      let(:input) { "Smith.gov" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with '.net'" do
      let(:input) { "Smith.net" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with '.org'" do
      let(:input) { "Smith.org" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with a word that only starts like '.org'" do
      let(:input) { "Ann Smith.Organ" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end
  end

  describe "Rejecting emoji and symbols" do
    context "with symbols" do
      let(:input) { "☃ ☃" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with an emoji" do
      let(:input) { "🔥" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with an emoji inside a name" do
      let(:input) { "John 🔥 Smith" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with an at sign" do
      let(:input) { "John @Smith" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with a number sign" do
      let(:input) { "John #Smith" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with an asterisk" do
      let(:input) { "John *Smith" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with an underscore" do
      let(:input) { "John_Smith" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with a colon" do
      let(:input) { "Name: Smith" }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end
  end

  describe "Rejecting placeholder words" do
    context "with 'Unknown'" do
      let(:input) { "Unknown" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'Unknown' twice" do
      let(:input) { "Unknown Unknown" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'None'" do
      let(:input) { "None" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'Not Given'" do
      let(:input) { "Not Given" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'DECLINED'" do
      let(:input) { "DECLINED" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'Unknown' as the first name" do
      let(:input) { "Unknown Smith" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'None' as the first name" do
      let(:input) { "Smith, None" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'Null' as the last name" do
      let(:input) { "Robert Null" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'N/A' as the last name" do
      let(:input) { "John N/A" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'N/A' as the first name" do
      let(:input) { "N/A Smith" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'N. A.' as initials" do
      let(:input) { "N. A. Smith" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'N A' as initials after a comma" do
      let(:input) { "Smith, N A" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'Na' as the last name" do
      let(:input) { "John Na" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with a name that starts with 'Un'" do
      let(:input) { "Unique Johnson" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'FNU' as the first name" do
      let(:input) { "FNU Smith" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'LNU' as the last name" do
      let(:input) { "LNU, John" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'Unnamed' as the first name" do
      let(:input) { "Smith, Unnamed" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'NoName' as the first name" do
      let(:input) { "Smith, NoName" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'Null' twice" do
      let(:input) { "Null Null" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'NFN' as the first name" do
      let(:input) { "NFN Smith" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'NLN' as the last name" do
      let(:input) { "John NLN" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'XXX' as the first name" do
      let(:input) { "SMITH, XXX" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'XXXX' as the last name" do
      let(:input) { "JOHN XXXX" }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'UNK' in the :last_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "JOHN", last_name: "UNK") }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'NONE' in the :last_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "JOHN", last_name: "NONE") }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'NO LAST NAME' in the :last_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "JOHN", last_name: "NO LAST NAME") }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'DECEASED' in the :last_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "JOHN", last_name: "DECEASED") }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'DECEASED' in the :first_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "DECEASED", last_name: "SMITH") }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'PATIENT' in the :first_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "PATIENT", last_name: "SMITH") }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'NO FIRSTNAME' in the :first_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "NO FIRSTNAME", last_name: "SMITH") }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'NA' in both fields" do
      let(:name) { Nomenclator.parse_fields(first_name: "NA", last_name: "NA") }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'X' in both fields" do
      let(:name) { Nomenclator.parse_fields(first_name: "X", last_name: "X") }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'X' only in the :first_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "X", last_name: "SMITH") }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'NA' only in the :first_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "NA", last_name: "KIM") }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'NOFIRSTNAME' in the :first_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "NOFIRSTNAME", last_name: "SMITH") }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with 'NOLASTNAME' in the :last_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "JOHN", last_name: "NOLASTNAME") }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with a first name that is only the first word of a placeholder" do
      let(:input) { "No Kim" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with punctuation around a placeholder" do
      let(:name) { Nomenclator::PersonName.new(first_name: "-N/A-", last_name: "Smith") }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end

    context "with a comma inside a placeholder" do
      let(:name) { Nomenclator::PersonName.new(first_name: "No, Name") }

      it "has the 'placeholder_name' issue" do
        expect(name.issues).to eq([:placeholder_name])
      end
    end
  end

  describe "Rejecting test records" do
    context "with 'TEST PATIENT'" do
      let(:input) { "TEST PATIENT" }

      it "has the 'test_record' issue" do
        expect(name.issues).to eq([:test_record])
      end
    end

    context "with 'PATIENT, TEST'" do
      let(:input) { "PATIENT, TEST" }

      it "has the 'test_record' issue" do
        expect(name.issues).to eq([:test_record])
      end
    end

    context "with 'ZZZTEST'" do
      let(:input) { "ZZZTEST" }

      it "has the 'test_record' issue" do
        expect(name.issues).to eq([:test_record])
      end
    end

    context "with 'DO NOT USE'" do
      let(:input) { "DO NOT USE" }

      it "has the 'test_record' issue" do
        expect(name.issues).to eq([:test_record])
      end
    end

    context "with 'DO NOT USE' after a comma" do
      let(:input) { "ZZZTEST, DO NOT USE" }

      it "has the 'test_record' issue" do
        expect(name.issues).to eq([:test_record])
      end
    end

    context "with 'Test' as the first name" do
      let(:input) { "Test Smith" }

      it "has the 'test_record' issue" do
        expect(name.issues).to eq([:test_record])
      end
    end

    context "with separate parts" do
      let(:name) { Nomenclator::PersonName.new(first_name: "Test", last_name: "Patient") }

      it "has the 'test_record' issue" do
        expect(name.issues).to eq([:test_record])
      end
    end

    context "with 'Test' as the last name" do
      let(:input) { "Ann Test" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with a test word in the :middle_name and no :first_name" do
      let(:name) { Nomenclator.parse_fields(middle_name: "Test", last_name: "Smith") }

      it "has the 'test_record' issue" do
        expect(name.issues).to eq([:test_record])
      end
    end
  end

  describe "Flagging newborn placeholders" do
    context "with 'Baby Boy'" do
      let(:input) { "Baby Boy Smith" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'Baby Girl'" do
      let(:input) { "Baby Girl Smith" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'BB'" do
      let(:input) { "BB Smith" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'Newborn'" do
      let(:input) { "Newborn Smith" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'Twin A'" do
      let(:input) { "Twin A Smith" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'BABY BOY' in sort order" do
      let(:input) { "SMITH, BABY BOY" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with separate parts" do
      let(:name) { Nomenclator::PersonName.new(first_name: "Baby Boy", last_name: "Smith") }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'B.B.' as initials" do
      let(:input) { "B.B. Smith" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'Fetus'" do
      let(:input) { "Smith, Fetus" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'Unborn'" do
      let(:input) { "Smith, Unborn" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'Stillborn'" do
      let(:input) { "Smith, Stillborn" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'Babygirlone'" do
      let(:input) { "Smith, Babygirlone" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'BabyB'" do
      let(:input) { "Smith, BabyB" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'Newborn' as the last name" do
      let(:input) { "Phineas Newborn" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'BABY BOY' after the mother's first name" do
      let(:input) { "SMITH, MARY BABY BOY" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'GIRL' after the mother's first name" do
      let(:input) { "SMITH, MARY GIRL" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'BABY BOY' after the last name" do
      let(:input) { "SMITH BABY BOY" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'BABYGIRL' after the last name" do
      let(:input) { "SMITH BABYGIRL" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'BB' after the last name" do
      let(:input) { "SMITH BB" }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'BABY BOY' in the :middle_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "MARY", middle_name: "BABY BOY", last_name: "SMITH") }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'BABY BOY' in the :last_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "MARY", last_name: "SMITH BABY BOY") }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'Baby' as the last name" do
      let(:input) { "John Baby" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'INFANTBOY' in the :first_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "INFANTBOY", last_name: "SMITH") }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'NEWBORNGIRL' in the :first_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "NEWBORNGIRL", last_name: "SMITH") }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'TWINA' in the :first_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "TWINA", last_name: "SMITH") }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'NB' in the :first_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "NB", last_name: "SMITH") }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'B/G' in the :first_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "B/G", last_name: "SMITH") }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'B/B' in the :first_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "B/B", last_name: "SMITH") }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'N.B.' as initials" do
      let(:name) { Nomenclator.parse_fields(first_name: "N.B.", last_name: "SMITH") }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'NB' in the :last_name field" do
      let(:name) { Nomenclator.parse_fields(first_name: "JOHN", last_name: "NB") }

      it "has the 'newborn_placeholder' issue" do
        expect(name.issues).to eq([:newborn_placeholder])
      end
    end

    context "with 'B G' without a slash" do
      let(:name) { Nomenclator::PersonName.new(first_name: "B G", last_name: "Smith") }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end
  end

  describe "Flagging possible placeholders" do
    context "with 'John Doe'" do
      let(:input) { "John Doe" }

      it "has the 'possible_placeholder' issue" do
        expect(name.issues).to eq([:possible_placeholder])
      end
    end

    context "with 'JANE DOE'" do
      let(:input) { "JANE DOE" }

      it "has the 'possible_placeholder' issue" do
        expect(name.issues).to eq([:possible_placeholder])
      end
    end

    context "with 'Doe, Jane'" do
      let(:input) { "Doe, Jane" }

      it "has the 'possible_placeholder' issue" do
        expect(name.issues).to eq([:possible_placeholder])
      end
    end

    context "with a middle initial" do
      let(:input) { "John Q. Doe" }

      it "has the 'possible_placeholder' issue" do
        expect(name.issues).to eq([:possible_placeholder])
      end
    end

    context "with another first name" do
      let(:input) { "Peter Doe" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end
  end

  describe "Flagging organizations" do
    context "with 'Foundation'" do
      let(:input) { "Smith Family Foundation" }

      it "has the 'organization_name' issue" do
        expect(name.issues).to eq([:organization_name])
      end
    end

    context "with 'LLC'" do
      let(:input) { "Acme LLC" }

      it "has the 'organization_name' issue" do
        expect(name.issues).to eq([:organization_name])
      end
    end

    context "with 'L.L.C.'" do
      let(:input) { "Acme L.L.C." }

      it "has the 'organization_name' issue" do
        expect(name.issues).to eq([:organization_name])
      end
    end

    context "with 'Inc.' after a comma" do
      let(:input) { "Acme Corporation, Inc." }

      it "has the 'organization_name' issue" do
        expect(name.issues).to eq([:organization_name])
      end
    end
  end

  describe "Flagging names for multiple people" do
    context "with '&' between first names" do
      let(:input) { "John & Mary Smith" }

      it "has the 'multiple_people' issue" do
        expect(name.issues).to eq([:multiple_people])
      end

      it "is valid" do
        expect(name).to be_valid
      end

      it "is not matchable" do
        expect(name).not_to be_matchable
      end
    end

    context "with '&' and no spaces" do
      let(:input) { "John&Mary Smith" }

      it "has the 'multiple_people' issue" do
        expect(name.issues).to eq([:multiple_people])
      end
    end

    context "with 'and' between first names" do
      let(:input) { "John and Mary Smith" }

      it "has the 'multiple_people' issue" do
        expect(name.issues).to eq([:multiple_people])
      end
    end

    context "with '&' between first names after a comma" do
      let(:input) { "Smith, John & Mary" }

      it "has the 'multiple_people' issue" do
        expect(name.issues).to eq([:multiple_people])
      end
    end

    context "with '&' in an organization name" do
      let(:input) { "Smith & Jones LLC" }

      it "has only the 'organization_name' issue" do
        expect(name.issues).to eq([:organization_name])
      end
    end

    context "with 'And' as the last name" do
      let(:input) { "Metin And" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'and' inside a name" do
      let(:input) { "Andrew Anderson" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'Mr. & Mrs.' before a name" do
      let(:input) { "Mr. & Mrs. John Smith" }

      it "has the 'multiple_people' issue" do
        expect(name.issues).to eq([:multiple_people])
      end
    end

    context "with 'Mr. and Mrs.' before a last name" do
      let(:input) { "Mr. and Mrs. Smith" }

      it "has the 'multiple_people' issue" do
        expect(name.issues).to eq([:multiple_people])
      end
    end

    context "with 'or' between full names" do
      let(:input) { "John Smith or Mary Smith" }

      it "has the 'multiple_people' issue" do
        expect(name.issues).to eq([:multiple_people])
      end
    end

    context "with a slash between full names" do
      let(:input) { "Mary Smith/John Smith" }

      it "has the 'multiple_people' issue" do
        expect(name.issues).to eq([:multiple_people])
      end
    end

    context "with a slash and spaces between full names" do
      let(:input) { "Mary Smith / John Smith" }

      it "has the 'multiple_people' issue" do
        expect(name.issues).to eq([:multiple_people])
      end
    end

    context "with a slash in the last name" do
      let(:input) { "Mary Smith/Jones" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'Or' as the first name" do
      let(:input) { "Or Cohen" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'y' between first names" do
      let(:input) { "Juan y Maria Garcia" }

      it "has the 'multiple_people' issue" do
        expect(name.issues).to eq([:multiple_people])
      end
    end

    context "with 'Y' between first names in an all-caps name" do
      let(:input) { "GARCIA, JUAN Y MARIA" }

      it "has the 'multiple_people' issue" do
        expect(name.issues).to eq([:multiple_people])
      end
    end

    context "with 'e' between first names" do
      let(:input) { "João e Maria Silva" }

      it "has the 'multiple_people' issue" do
        expect(name.issues).to eq([:multiple_people])
      end
    end

    context "with 'y' between last names" do
      let(:input) { "José Ortega y Gasset" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 'c/o' between names" do
      let(:input) { "John Smith c/o Mary Smith" }

      it "has the 'multiple_people' issue" do
        expect(name.issues).to eq([:multiple_people])
      end
    end
  end

  describe "Flagging incomplete names" do
    context "with one word" do
      let(:input) { "Smith" }

      it "has the 'incomplete_name' issue" do
        expect(name.issues).to eq([:incomplete_name])
      end
    end

    context "with only a preferred name" do
      let(:input) { "(Ann)" }

      it "has the 'incomplete_name' issue" do
        expect(name.issues).to eq([:incomplete_name])
      end
    end

    context "with a punctuation-only first name" do
      let(:name) { Nomenclator::PersonName.new(first_name: "-", last_name: "Smith") }

      it "has the 'incomplete_name' issue" do
        expect(name.issues).to eq([:incomplete_name])
      end
    end

    context "with only an okina as the first name" do
      let(:name) { Nomenclator::PersonName.new(first_name: "ʻ", last_name: "Smith") }

      it "has the 'incomplete_name' issue" do
        expect(name.issues).to eq([:incomplete_name])
      end
    end

    context "with 'John Doe' as the last name and no first name" do
      let(:name) { Nomenclator::PersonName.new(first_name: nil, last_name: "John Doe") }

      it "has the 'possible_placeholder' and 'incomplete_name' issues" do
        expect(name.issues).to contain_exactly(:possible_placeholder, :incomplete_name)
      end

      it "is not matchable" do
        expect(name).not_to be_matchable
      end
    end

    context "with a two-letter first name and a one-letter last name" do
      let(:input) { "Jo O" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with two short names" do
      let(:input) { "Bo Ng" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end
  end

  describe "Rejecting names over the maximum length" do
    context "with 255 characters" do
      let(:input) { "Ann #{'b' * 251}" }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with 256 characters" do
      let(:input) { "Ann #{'b' * 252}" }

      it "has the 'name_too_long' issue" do
        expect(name.issues).to eq([:name_too_long])
      end
    end

    context "with a long :name_suffix" do
      let(:name) { Nomenclator.parse_fields(first_name: "John", last_name: "Smith", name_suffix: "x" * 250) }

      it "has the 'name_too_long' issue" do
        expect(name.issues).to eq([:name_too_long])
      end
    end

    context "with a long title" do
      let(:name) { Nomenclator.parse_fields(titles: ["x" * 250], first_name: "John", last_name: "Smith") }

      it "has the 'name_too_long' issue" do
        expect(name.issues).to eq([:name_too_long])
      end
    end

    context "with a long credential" do
      let(:name) { Nomenclator.parse_fields(first_name: "John", last_name: "Smith", credentials: ["x" * 250]) }

      it "has the 'name_too_long' issue" do
        expect(name.issues).to eq([:name_too_long])
      end
    end
  end

  describe "Checking the content of the :name_suffix" do
    context "with an email address" do
      let(:name) { Nomenclator.parse_fields(first_name: "John", last_name: "Smith", name_suffix: "foo@example.com") }

      it "has the 'non_name_content' issue" do
        expect(name.issues).to eq([:non_name_content])
      end
    end

    context "with an unknown suffix" do
      let(:name) { Nomenclator.parse_fields(first_name: "John", last_name: "Smith", name_suffix: "VI") }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with a configured suffix that has a digit" do
      let(:name) { Nomenclator.parse_fields(first_name: "John", last_name: "Smith", name_suffix: "6th") }

      before { Nomenclator.configure { |config| config.add_suffixes("6th") } }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end

    context "with a title that has a digit" do
      let(:name) { Nomenclator.parse_fields(titles: ["1st Lt."], first_name: "John", last_name: "Smith") }

      it "has no :issues" do
        expect(name.issues).to be_empty
      end
    end
  end

  describe "Reporting several issues" do
    context "with a placeholder and digits" do
      let(:input) { "Unknown 123" }

      it "lists each one" do
        expect(name.issues).to contain_exactly(:non_name_content, :placeholder_name)
      end
    end
  end
end
