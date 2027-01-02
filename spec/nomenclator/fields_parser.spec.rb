# frozen_string_literal: true

RSpec.describe "Parsing separate fields into a Person Name" do
  let(:name) { Nomenclator.parse_fields(fields) }

  ##############################################################################
  ## Last names and suffixes
  ##############################################################################

  describe "Reading the :last_name field" do
    context "with a suffix" do
      let(:fields) { { first_name: "John", last_name: "Smith Jr" } }

      it "moves it to the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with a suffix after a comma" do
      let(:fields) { { first_name: "John", last_name: "Smith, Jr." } }

      it "moves it to the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with 'V' as the suffix" do
      let(:fields) { { first_name: "John", last_name: "Smith V" } }

      it "moves it to the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "V")
      end
    end

    context "with credentials" do
      let(:fields) { { first_name: "Ann", last_name: "Lee, MD PhD" } }

      it "moves them to the :credentials" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: %w[MD PhD])
      end
    end

    context "with a credential before a suffix" do
      let(:fields) { { first_name: "JOHN", last_name: "SMITH MD JR" } }

      it "moves each to its own part" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.", credentials: ["MD"])
      end
    end

    context "with a credential before the suffix 'V'" do
      let(:fields) { { first_name: "John", last_name: "Smith MD V" } }

      it "moves each to its own part" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "V", credentials: ["MD"])
      end
    end

    context "with several words" do
      let(:fields) { { first_name: "Mary", last_name: "Smith Jones" } }

      it "keeps them all" do
        expect(name).to have_attributes(first_name: "Mary", middle_name: nil, last_name: "Smith Jones", name_suffix: nil)
      end
    end

    context "with particles" do
      let(:fields) { { first_name: "MARIA", last_name: "DE LA CRUZ" } }

      it "keeps them and corrects their capitalization" do
        expect(name).to have_attributes(first_name: "Maria", middle_name: nil, last_name: "De La Cruz", name_suffix: nil)
      end
    end

    context "with a last name that is also a suffix" do
      let(:fields) { { first_name: "Ann", last_name: "Senior" } }

      it "does not read a suffix" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Senior", name_suffix: nil)
      end
    end

    context "with a last name that is also a credential" do
      let(:fields) { { first_name: "Ann", last_name: "MA" } }

      it "does not read a credential" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Ma", name_suffix: nil, credentials: [])
      end
    end

    context "with a last name that starts like a title" do
      let(:fields) { { first_name: "Ann", last_name: "Sen Gupta" } }

      it "does not read a title" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Sen Gupta", name_suffix: nil, titles: [])
      end
    end

    context "with a title" do
      let(:fields) { { first_name: "Ann", last_name: "Dr. Lee" } }

      it "moves it to the :titles" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, titles: ["Dr."])
      end
    end

    context "with a preferred name in parentheses" do
      let(:fields) { { first_name: "Robert", last_name: "Jones (Bob)" } }

      it "moves it to the preferred name" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Bob", middle_name: nil, last_name: "Jones", name_suffix: nil)
      end
    end

    context "with only a suffix" do
      let(:fields) { { first_name: "John", last_name: "III" } }

      it "moves it to the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: nil, name_suffix: "III")
      end

      it "has the 'incomplete_name' issue" do
        expect(name.issues).to eq([:incomplete_name])
      end
    end

    context "with only a suffix after a comma" do
      let(:fields) { { first_name: "John", last_name: ", Jr." } }

      it "moves it to the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: nil, name_suffix: "Jr.")
      end
    end

    context "with only a suffix and another in the :name_suffix field" do
      let(:fields) { { first_name: "John", last_name: "III", name_suffix: "Jr" } }

      it "uses the :name_suffix field" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: nil, name_suffix: "Jr.")
      end
    end

    context "with only 'V'" do
      let(:fields) { { first_name: "John", last_name: "V" } }

      it "does not read a suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "V", name_suffix: nil)
      end
    end

    context "with 'J.R.' as the suffix" do
      let(:fields) { { first_name: "JOHN", last_name: "SMITH J.R." } }

      it "moves it to the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with 'VI' as the suffix" do
      let(:fields) { { first_name: "JOHN", last_name: "SMITH VI" } }

      it "moves it to the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "VI")
      end
    end

    context "with only a title" do
      let(:fields) { { first_name: "John", last_name: "Rev" } }

      it "reads it as the last name" do
        expect(name).to have_attributes(titles: [], first_name: "John", last_name: "Rev")
      end
    end

    context "with only a preferred name and a zero-width joiner" do
      let(:fields) { { first_name: "John", last_name: "(Jack)\u200D" } }

      it "leaves the last name blank" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "Jack", last_name: nil)
      end
    end
  end

  describe "Reading the :name_suffix field" do
    context "with a suffix" do
      let(:fields) { { first_name: "John", last_name: "Smith", name_suffix: "JR" } }

      it "standardizes it" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with another suffix in the :last_name" do
      let(:fields) { { first_name: "John", last_name: "Smith III", name_suffix: "Jr" } }

      it "uses the :name_suffix field" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "when it is blank and the :last_name has a suffix" do
      let(:fields) { { first_name: "John", last_name: "Smith Jr", name_suffix: " " } }

      it "uses the one in the :last_name" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with a suffix and a credential" do
      let(:fields) { { first_name: "John", last_name: "Smith", name_suffix: "JR MD" } }

      it "moves the credential to the :credentials" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Jr.", credentials: ["MD"])
      end
    end

    context "with a suffix and several credentials after commas" do
      let(:fields) { { first_name: "John", last_name: "Smith", name_suffix: "III, MD, Ph. D." } }

      it "moves the credentials to the :credentials" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "III", credentials: %w[MD PhD])
      end
    end

    context "with only a credential" do
      let(:fields) { { first_name: "John", last_name: "Smith", name_suffix: "MD" } }

      it "leaves no :name_suffix" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: nil, credentials: ["MD"])
      end
    end

    context "with only a credential and a suffix in the :last_name" do
      let(:fields) { { first_name: "John", last_name: "Smith Jr", name_suffix: "MD" } }

      it "uses the suffix in the :last_name" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Jr.", credentials: ["MD"])
      end
    end

    context "with a credential that is also in the :credentials and the :last_name" do
      let(:fields) { { first_name: "John", last_name: "Smith MD", name_suffix: "Jr., M.D.", credentials: ["md"] } }

      it "keeps one of each" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Jr.", credentials: ["MD"])
      end
    end

    context "with an unknown suffix" do
      let(:fields) { { first_name: "John", last_name: "Smith", name_suffix: "Minor, Elder" } }

      it "keeps it as it is" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Minor, Elder", credentials: [])
      end
    end

    context "with an unknown suffix and a credential" do
      let(:fields) { { first_name: "John", last_name: "Smith", name_suffix: "Minor, MD" } }

      it "keeps the unknown suffix" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Minor", credentials: ["MD"])
      end
    end

    context "with 'JNR'" do
      let(:fields) { { first_name: "John", last_name: "Smith", name_suffix: "JNR" } }

      it "standardizes it" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with 'J.R.'" do
      let(:fields) { { first_name: "John", last_name: "Smith", name_suffix: "J.R." } }

      it "standardizes it" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with a credential and a suffix in parentheses" do
      let(:fields) { { last_name: "Smith", name_suffix: "MD (JR)" } }

      it "keeps the parentheses" do
        expect(name).to have_attributes(name_suffix: "(JR)", credentials: ["MD"])
      end
    end

    context "with a credential and a note in parentheses" do
      let(:fields) { { last_name: "Smith", name_suffix: "MD (Retired)" } }

      it "keeps the note" do
        expect(name).to have_attributes(name_suffix: "(Retired)", credentials: ["MD"])
      end
    end
  end

  ##############################################################################
  ## First and middle names
  ##############################################################################

  describe "Reading the :first_name field" do
    context "with a middle initial" do
      let(:fields) { { first_name: "John A", last_name: "Smith" } }

      it "moves it to the middle name" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with two words" do
      let(:fields) { { first_name: "Mary Ann", last_name: "Smith" } }

      it "keeps both as the first name" do
        expect(name).to have_attributes(first_name: "Mary Ann", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with two words and a middle initial" do
      let(:fields) { { first_name: "MARY ANN B", last_name: "SMITH" } }

      it "moves only the initial to the middle name" do
        expect(name).to have_attributes(first_name: "Mary Ann", middle_name: "B.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with an initial between two words" do
      let(:fields) { { first_name: "John A Paul", last_name: "Smith" } }

      it "starts the middle name at the initial" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A. Paul", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with an initial as the first word" do
      let(:fields) { { first_name: "J Paul", last_name: "Smith" } }

      it "keeps both as the first name" do
        expect(name).to have_attributes(first_name: "J. Paul", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with joined initials" do
      let(:fields) { { first_name: "J.R.", last_name: "Smith" } }

      it "keeps them all as the first name" do
        expect(name).to have_attributes(first_name: "J. R.", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'V' as the last word" do
      let(:fields) { { first_name: "John V", last_name: "Smith" } }

      it "reads it as a middle initial" do
        expect(name).to have_attributes(first_name: "John", middle_name: "V.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a suffix" do
      let(:fields) { { first_name: "John Jr", last_name: "Smith" } }

      it "moves it to the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with a title" do
      let(:fields) { { first_name: "Dr. Ann", last_name: "Lee" } }

      it "moves it to the :titles" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, titles: ["Dr."])
      end
    end

    context "with a preferred name in parentheses" do
      let(:fields) { { first_name: "Robert (Bob)", last_name: "Jones" } }

      it "moves it to the preferred name" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Bob", middle_name: nil, last_name: "Jones", name_suffix: nil)
      end
    end

    context "with a first name that is also a suffix" do
      let(:fields) { { first_name: "Junior", last_name: "Garcia Lopez" } }

      it "does not read a suffix" do
        expect(name).to have_attributes(first_name: "Junior", middle_name: nil, last_name: "Garcia Lopez", name_suffix: nil)
      end
    end

    context "with a first name that is also a credential" do
      let(:fields) { { first_name: "MA", last_name: "GARCIA LOPEZ" } }

      it "does not read a credential" do
        expect(name).to have_attributes(first_name: "Ma", middle_name: nil, last_name: "Garcia Lopez", name_suffix: nil, credentials: [])
      end
    end

    context "with a first name that is also a title" do
      let(:fields) { { first_name: "Justice Marie", last_name: "Smith" } }

      it "does not read a title" do
        expect(name).to have_attributes(first_name: "Justice Marie", middle_name: nil, last_name: "Smith", name_suffix: nil, titles: [])
      end
    end

    context "with a credential" do
      let(:fields) { { first_name: "Ann, MD", last_name: "Lee" } }

      it "moves it to the :credentials" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["MD"])
      end
    end

    context "with only 'MD'" do
      let(:fields) { { first_name: "MD", last_name: "RAHMAN" } }

      it "keeps it as the first name" do
        expect(name).to have_attributes(first_name: "Md", middle_name: nil, last_name: "Rahman", credentials: [])
      end
    end

    context "with 'MD' before another name" do
      let(:fields) { { first_name: "MD ABDUL", last_name: "KARIM" } }

      it "keeps both as the first name" do
        expect(name).to have_attributes(first_name: "Md Abdul", middle_name: nil, last_name: "Karim", credentials: [])
      end
    end

    context "with only 'OM'" do
      let(:fields) { { first_name: "OM", last_name: "PATEL" } }

      it "keeps it as the first name" do
        expect(name).to have_attributes(first_name: "Om", middle_name: nil, last_name: "Patel")
      end
    end

    context "with only 'EH'" do
      let(:fields) { { first_name: "EH", last_name: "PAW" } }

      it "keeps it as the first name" do
        expect(name).to have_attributes(first_name: "Eh", middle_name: nil, last_name: "Paw")
      end
    end

    context "with 'AH' as the last word" do
      let(:fields) { { first_name: "SUN AH", last_name: "KIM" } }

      it "keeps it in the first name" do
        expect(name).to have_attributes(first_name: "Sun Ah", middle_name: nil, last_name: "Kim")
      end
    end

    context "with 'UL' as the last word" do
      let(:fields) { { first_name: "ZIA UL", last_name: "HAQ" } }

      it "keeps it in the first name" do
        expect(name).to have_attributes(first_name: "Zia Ul", middle_name: nil, last_name: "Haq")
      end
    end

    context "with 'UR' as the last word" do
      let(:fields) { { first_name: "HABIB UR", last_name: "REHMAN" } }

      it "keeps it in the first name" do
        expect(name).to have_attributes(first_name: "Habib Ur", middle_name: nil, last_name: "Rehman")
      end
    end

    context "with 'UD' as the last word" do
      let(:fields) { { first_name: "SALAH UD", last_name: "DIN" } }

      it "keeps it in the first name" do
        expect(name).to have_attributes(first_name: "Salah Ud", middle_name: nil, last_name: "Din")
      end
    end

    context "with 'UZ' as the last word" do
      let(:fields) { { first_name: "ASAD UZ", last_name: "ZAMAN" } }

      it "keeps it in the first name" do
        expect(name).to have_attributes(first_name: "Asad Uz", middle_name: nil, last_name: "Zaman")
      end
    end

    context "with 'US' as the last word" do
      let(:fields) { { first_name: "ABD US", last_name: "SALAM" } }

      it "keeps it in the first name" do
        expect(name).to have_attributes(first_name: "Abd Us", middle_name: nil, last_name: "Salam")
      end
    end

    context "with 'NMN' as the last word" do
      let(:fields) { { first_name: "JOHN NMN", last_name: "SMITH" } }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith")
      end
    end

    context "with 'EB' as the last word" do
      let(:fields) { { first_name: "SUN EB", last_name: "KIM" } }

      it "keeps it in the first name" do
        expect(name).to have_attributes(first_name: "Sun Eb", middle_name: nil, last_name: "Kim")
      end
    end

    context "with 'JD' as the last word" do
      let(:fields) { { first_name: "JOHN MARK JD", last_name: "SMITH" } }

      it "reads it as a credential" do
        expect(name).to have_attributes(first_name: "John Mark", middle_name: nil, last_name: "Smith", credentials: ["JD"])
      end
    end

    context "with only 'LT'" do
      let(:fields) { { first_name: "LT", last_name: "SMITH" } }

      it "reads it as initials" do
        expect(name).to have_attributes(titles: [], first_name: "LT", middle_name: nil, last_name: "Smith")
      end
    end

    context "with 'Y' before a Korean name" do
      let(:fields) { { first_name: "KIM Y SOO", last_name: "LEE" } }

      it "reads it as an initial" do
        expect(name).to have_attributes(first_name: "Kim", middle_name: "Y. Soo", last_name: "Lee", issues: [])
      end
    end

    context "with only 'AJ'" do
      let(:fields) { { first_name: "AJ", last_name: "SMITH" } }

      it "reads it as initials" do
        expect(name).to have_attributes(first_name: "AJ", middle_name: nil, last_name: "Smith")
      end
    end

    context "with a note in parentheses" do
      let(:fields) { { first_name: "JOHN (GRANDSON)", last_name: "SMITH" } }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith")
      end
    end

    context "with only 'JR'" do
      let(:fields) { { first_name: "JR", last_name: "Smith" } }

      it "reads it as initials" do
        expect(name).to have_attributes(first_name: "JR", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with only 'MR'" do
      let(:fields) { { first_name: "MR", last_name: "SMITH" } }

      it "keeps it as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "Mr", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with only 'Mrs'" do
      let(:fields) { { first_name: "Mrs", last_name: "Smith" } }

      it "keeps it as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "Mrs", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with only 'Justice'" do
      let(:fields) { { first_name: "Justice", last_name: "Smith" } }

      it "keeps it as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "Justice", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with two first names joined by 'y'" do
      let(:fields) { { first_name: "Juan y Maria", last_name: "Garcia" } }

      it "keeps them together" do
        expect(name).to have_attributes(titles: [], first_name: "Juan y Maria", middle_name: nil, last_name: "Garcia", name_suffix: nil)
      end
    end

    context "with only credentials" do
      let(:fields) { { first_name: "MD, JD", last_name: "Smith" } }

      it "reads the credentials" do
        expect(name).to have_attributes(first_name: nil, last_name: "Smith", credentials: %w[MD JD])
      end
    end
  end

  describe "Keeping unbroken initials together in the :first_name field" do
    context "with two initials in capitals" do
      let(:fields) { { first_name: "TJ", last_name: "Smith" } }

      it "keeps them together in capitals" do
        expect(name).to have_attributes(first_name: "TJ", middle_name: nil, standard_name: "TJ Smith", full_name: "TJ Smith")
      end
    end

    context "with two initials in lowercase" do
      let(:fields) { { first_name: "tj", last_name: "Smith" } }

      it "keeps them together in capitals" do
        expect(name).to have_attributes(first_name: "TJ", middle_name: nil, standard_name: "TJ Smith", full_name: "TJ Smith")
      end
    end

    context "when the first initial is a vowel" do
      let(:fields) { { first_name: "AJ", last_name: "HARLOW" } }

      it "keeps them together in capitals" do
        expect(name).to have_attributes(first_name: "AJ", middle_name: nil, standard_name: "AJ Harlow", full_name: "AJ Harlow")
      end
    end

    context "with three initials" do
      let(:fields) { { first_name: "MST", last_name: "Harlow" } }

      it "keeps them together in capitals" do
        expect(name).to have_attributes(first_name: "MST", middle_name: nil, standard_name: "MST Harlow", full_name: "MST Harlow")
      end
    end

    context "with a suffix in the :last_name field" do
      let(:fields) { { first_name: "DJ", last_name: "HARLOW JR" } }

      it "keeps them together in capitals" do
        expect(name).to have_attributes(first_name: "DJ", middle_name: nil, standard_name: "DJ Harlow", full_name: "DJ Harlow Jr.", name_suffix: "Jr.")
      end
    end

    context "with another name after the initials" do
      let(:fields) { { first_name: "DJ MARIE", last_name: "Smith" } }

      it "keeps both as the first name" do
        expect(name).to have_attributes(first_name: "DJ Marie", middle_name: nil, standard_name: "DJ Marie Smith", full_name: "DJ Marie Smith")
      end
    end

    context "with a middle initial after the initials" do
      let(:fields) { { first_name: "TJ A", last_name: "Smith" } }

      it "moves only the middle initial to the middle name" do
        expect(name).to have_attributes(first_name: "TJ", middle_name: "A.", standard_name: "TJ Smith", full_name: "TJ A. Smith")
      end
    end

    context "with an initial in the :middle_name field" do
      let(:fields) { { first_name: "TJ", middle_name: "A", last_name: "Smith" } }

      it "keeps the two fields apart" do
        expect(name).to have_attributes(first_name: "TJ", middle_name: "A.", standard_name: "TJ Smith", full_name: "TJ A. Smith")
      end
    end

    context "with a title before the initials" do
      let(:fields) { { first_name: "Dr. TJ", last_name: "Smith" } }

      it "moves only the title" do
        expect(name).to have_attributes(first_name: "TJ", middle_name: nil, standard_name: "TJ Smith", full_name: "TJ Smith", titles: ["Dr."])
      end
    end

    context "with lowercase initials that are also a suffix" do
      let(:fields) { { first_name: "sr", last_name: "Smith" } }

      it "keeps them together in capitals" do
        expect(name).to have_attributes(first_name: "SR", middle_name: nil, standard_name: "SR Smith", full_name: "SR Smith", name_suffix: nil)
      end
    end
  end

  describe "Keeping separated initials whole in the :first_name field" do
    context "with periods" do
      let(:fields) { { first_name: "D.J.", last_name: "Smith" } }

      it "keeps them all as the first name" do
        expect(name).to have_attributes(first_name: "D. J.", middle_name: nil, standard_name: "D. J. Smith", full_name: "D. J. Smith")
      end
    end

    context "with a space" do
      let(:fields) { { first_name: "D J", last_name: "Smith" } }

      it "keeps them all as the first name" do
        expect(name).to have_attributes(first_name: "D. J.", middle_name: nil, standard_name: "D. J. Smith", full_name: "D. J. Smith")
      end
    end
  end

  describe "Telling initials from names in the :first_name field" do
    context "with one initial" do
      let(:fields) { { first_name: "J", last_name: "Smith" } }

      it "adds the period" do
        expect(name).to have_attributes(first_name: "J.", middle_name: nil, standard_name: "J. Smith", full_name: "J. Smith")
      end
    end

    context "with 'Tj'" do
      let(:fields) { { first_name: "Tj", last_name: "Smith" } }

      it "keeps it as it is" do
        expect(name).to have_attributes(first_name: "Tj", middle_name: nil, standard_name: "Tj Smith", full_name: "Tj Smith")
      end
    end

    context "with a middle initial" do
      let(:fields) { { first_name: "JOHN A", last_name: "Smith" } }

      it "moves it to the middle name" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", standard_name: "John Smith", full_name: "John A. Smith")
      end
    end

    context "with unbroken initials after a first name" do
      let(:fields) { { first_name: "DAVID RF", last_name: "Smith" } }

      it "separates them as the middle name" do
        expect(name).to have_attributes(first_name: "David", middle_name: "R. F.", standard_name: "David Smith", full_name: "David R. F. Smith")
      end
    end

    context "with two words and a middle initial" do
      let(:fields) { { first_name: "Mary Ann B", last_name: "Smith" } }

      it "moves only the initial to the middle name" do
        expect(name).to have_attributes(first_name: "Mary Ann", middle_name: "B.", standard_name: "Mary Ann Smith", full_name: "Mary Ann B. Smith")
      end
    end

    context "with 'MD'" do
      let(:fields) { { first_name: "MD", last_name: "Hossain" } }

      it "reads it as a name" do
        expect(name).to have_attributes(first_name: "Md", middle_name: nil, standard_name: "Md Hossain", full_name: "Md Hossain")
      end
    end

    context "with 'JO'" do
      let(:fields) { { first_name: "JO", last_name: "Harlow" } }

      it "reads it as a name" do
        expect(name).to have_attributes(first_name: "Jo", middle_name: nil, standard_name: "Jo Harlow", full_name: "Jo Harlow")
      end
    end

    context "with 'NG'" do
      let(:fields) { { first_name: "NG", last_name: "Harlow" } }

      it "reads it as a name" do
        expect(name).to have_attributes(first_name: "Ng", middle_name: nil, standard_name: "Ng Harlow", full_name: "Ng Harlow")
      end
    end

    context "with 'AL'" do
      let(:fields) { { first_name: "AL", last_name: "Smith" } }

      it "reads it as a name" do
        expect(name).to have_attributes(first_name: "Al", middle_name: nil, standard_name: "Al Smith", full_name: "Al Smith")
      end
    end

    context "with 'DO' as the :last_name" do
      let(:fields) { { first_name: "LINH", last_name: "DO" } }

      it "reads it as a name" do
        expect(name).to have_attributes(first_name: "Linh", middle_name: nil, standard_name: "Linh Do", full_name: "Linh Do")
      end
    end

    context "with a preferred name after the first name" do
      let(:fields) { { first_name: "Margaret (Meg)", last_name: "Smith" } }

      it "leaves the preferred name out of the first name" do
        expect(name).to have_attributes(first_name: "Margaret", middle_name: nil, standard_name: "Margaret Smith", full_name: "Margaret Smith", preferred_name: "Meg")
      end
    end

    context "with a title before the first name" do
      let(:fields) { { first_name: "Dr. John", last_name: "Smith" } }

      it "leaves the title out of the first name" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, standard_name: "John Smith", full_name: "John Smith", titles: ["Dr."])
      end
    end
  end

  describe "Keeping a :first_name field with only a title or a preferred name" do
    context "with only 'Rev'" do
      let(:fields) { { first_name: "Rev", last_name: "Harlow" } }

      it "keeps it as the first name" do
        expect(name).to have_attributes(first_name: "Rev", middle_name: nil, standard_name: "Rev Harlow", full_name: "Rev Harlow", titles: [])
      end
    end

    context "with only 'Dr'" do
      let(:fields) { { first_name: "Dr", last_name: "Harlow" } }

      it "keeps it as the first name" do
        expect(name).to have_attributes(first_name: "Dr", middle_name: nil, standard_name: "Dr Harlow", full_name: "Dr Harlow", titles: [])
      end
    end

    context "with only 'Dr.'" do
      let(:fields) { { first_name: "Dr.", last_name: "Harlow" } }

      it "keeps it as the first name" do
        expect(name).to have_attributes(first_name: "Dr.", middle_name: nil, standard_name: "Dr. Harlow", full_name: "Dr. Harlow", titles: [])
      end
    end

    context "with only 'SGT'" do
      let(:fields) { { first_name: "SGT", last_name: "Harlow" } }

      it "does not read it as initials" do
        expect(name).to have_attributes(first_name: "Sgt", middle_name: nil, standard_name: "Sgt Harlow", full_name: "Sgt Harlow", titles: [])
      end
    end

    context "with only a preferred name in parentheses" do
      let(:fields) { { first_name: "(Meg)", last_name: "Smith" } }

      it "keeps it as the first name" do
        expect(name).to have_attributes(first_name: "Meg", middle_name: nil, standard_name: "Meg Smith", full_name: "Meg Smith", preferred_name: nil)
      end
    end

    context "with only initials in parentheses" do
      let(:fields) { { first_name: "(TJ)", last_name: "Smith" } }

      it "keeps it as the first name" do
        expect(name).to have_attributes(first_name: "TJ", middle_name: nil, standard_name: "TJ Smith", full_name: "TJ Smith", preferred_name: nil)
      end
    end

    context "with a title and a name in parentheses" do
      let(:fields) { { first_name: "(Dr. Bob)", last_name: "Smith" } }

      it "moves the title to the :titles" do
        expect(name).to have_attributes(first_name: "Bob", middle_name: nil, standard_name: "Bob Smith", full_name: "Bob Smith", titles: ["Dr."], preferred_name: nil)
      end
    end

    context "with a title before a preferred name in parentheses" do
      let(:fields) { { first_name: "Dr. (Meg)", last_name: "Smith" } }

      it "moves the title to the :titles and keeps the preferred name as the first name" do
        expect(name).to have_attributes(first_name: "Meg", middle_name: nil, standard_name: "Meg Smith", formal_name: "Dr. Meg Smith", titles: ["Dr."], preferred_name: nil)
      end
    end

    context "with two titles before a preferred name in parentheses" do
      let(:fields) { { first_name: "Rev. Dr. (Meg)", last_name: "Smith" } }

      it "moves both titles to the :titles" do
        expect(name).to have_attributes(first_name: "Meg", middle_name: nil, formal_name: "Rev. Dr. Meg Smith", titles: ["Rev.", "Dr."], preferred_name: nil)
      end
    end

    context "with titles joined by 'and' before a preferred name in parentheses" do
      let(:fields) { { first_name: "Rev. and Dr. (Meg)", last_name: "Smith" } }

      it "keeps the titles together in the :titles" do
        expect(name).to have_attributes(first_name: "Meg", middle_name: nil, formal_name: "Rev. and Dr. Meg Smith", titles: ["Rev. and Dr."], preferred_name: nil)
      end
    end

    context "with titles joined by '&' before a preferred name in parentheses" do
      let(:fields) { { first_name: "Rev. & Dr. (Meg)", last_name: "Smith" } }

      it "keeps the titles together in the :titles" do
        expect(name).to have_attributes(first_name: "Meg", middle_name: nil, formal_name: "Rev. & Dr. Meg Smith", titles: ["Rev. & Dr."], preferred_name: nil)
      end
    end

    context "with 'The' and a title before a preferred name in parentheses" do
      let(:fields) { { first_name: "The Rev. (Meg)", last_name: "Smith" } }

      it "moves only the title to the :titles" do
        expect(name).to have_attributes(first_name: "Meg", middle_name: nil, formal_name: "Rev. Meg Smith", titles: ["Rev."], preferred_name: nil)
      end
    end

    context "with only 'The' before a preferred name in parentheses" do
      let(:fields) { { first_name: "The (Meg)", last_name: "Smith" } }

      it "does not read it as a title" do
        expect(name).to have_attributes(first_name: "The", middle_name: nil, titles: [], preferred_name: "Meg")
      end
    end

    context "with a title and 'and' without a second title before a preferred name" do
      let(:fields) { { first_name: "Rev. and (Meg)", last_name: "Smith" } }

      it "does not read 'and' as part of the title" do
        expect(name).to have_attributes(first_name: "And", middle_name: nil, titles: ["Rev."], preferred_name: "Meg")
      end
    end

    context "with a title before a preferred name that is also a suffix" do
      let(:fields) { { first_name: "Dr. (Junior)", last_name: "Smith" } }

      it "keeps the preferred name as the first name" do
        expect(name).to have_attributes(first_name: "Junior", middle_name: nil, formal_name: "Dr. Junior Smith", titles: ["Dr."], preferred_name: nil, name_suffix: nil)
      end
    end

    context "with a title before a preferred name that is also a credential" do
      let(:fields) { { first_name: "Dr. (RN)", last_name: "Smith" } }

      it "keeps the preferred name as the first name" do
        expect(name).to have_attributes(first_name: "RN", middle_name: nil, titles: ["Dr."], preferred_name: nil, credentials: [])
      end
    end

    context "with a title before a preferred name with a suffix" do
      let(:fields) { { first_name: "Dr. (Bob Jr.)", last_name: "Smith" } }

      it "moves the suffix to the :name_suffix" do
        expect(name).to have_attributes(first_name: "Bob", middle_name: nil, full_name: "Bob Smith Jr.", titles: ["Dr."], preferred_name: nil, name_suffix: "Jr.")
      end
    end

    context "with a title before a preferred name with another title" do
      let(:fields) { { first_name: "Rev. (Dr. Bob)", last_name: "Smith" } }

      it "moves both titles to the :titles in the same order" do
        expect(name).to have_attributes(first_name: "Bob", middle_name: nil, formal_name: "Rev. Dr. Bob Smith", titles: ["Rev.", "Dr."], preferred_name: nil)
      end
    end

    context "with the same title before and inside the parentheses" do
      let(:fields) { { first_name: "Dr. (Dr. Bob)", last_name: "Smith" } }

      it "keeps the title only once" do
        expect(name).to have_attributes(first_name: "Bob", middle_name: nil, formal_name: "Dr. Bob Smith", titles: ["Dr."], preferred_name: nil)
      end
    end

    context "with a name that is also a title before a preferred name" do
      let(:fields) { { first_name: "Dean (Meg)", last_name: "Smith" } }

      it "keeps the name as the first name" do
        expect(name).to have_attributes(first_name: "Dean", middle_name: nil, standard_name: "Dean Smith", titles: [], preferred_name: "Meg")
      end
    end

    context "with initials that are also a title before a preferred name" do
      let(:fields) { { first_name: "LT (Tom)", last_name: "Smith" } }

      it "keeps the initials as the first name" do
        expect(name).to have_attributes(first_name: "LT", middle_name: nil, standard_name: "LT Smith", titles: [], preferred_name: "Tom")
      end
    end

    context "with a title that is also in the :titles field" do
      let(:fields) { { titles: ["Rev."], first_name: "Rev", last_name: "Harlow" } }

      it "keeps it only in the :titles" do
        expect(name).to have_attributes(titles: ["Rev."], first_name: nil, formal_name: "Rev. Harlow", salutation: "Rev. Harlow", issues: [:incomplete_name])
      end
    end

    context "with two titles that are also in the :titles field" do
      let(:fields) { { titles: ["Rev.", "Dr."], first_name: "Rev Dr", last_name: "Harlow" } }

      it "keeps them only in the :titles" do
        expect(name).to have_attributes(titles: ["Rev.", "Dr."], first_name: nil, formal_name: "Rev. Dr. Harlow", issues: [:incomplete_name])
      end
    end

    context "with two titles that are also in the :titles field as one title" do
      let(:fields) { { titles: "Rev. Dr.", first_name: "Rev. Dr.", last_name: "Harlow" } }

      it "keeps them only in the :titles" do
        expect(name).to have_attributes(titles: ["Rev. Dr."], first_name: nil, formal_name: "Rev. Dr. Harlow", issues: [:incomplete_name])
      end
    end

    context "with two titles when only the last one is in the :titles field" do
      let(:fields) { { titles: ["Dr."], first_name: "Rev. Dr.", last_name: "Harlow" } }

      it "adds the other title to the :titles" do
        expect(name).to have_attributes(titles: ["Dr.", "Rev."], first_name: nil, issues: [:incomplete_name])
      end
    end

    context "with titles joined by 'and' that are also in the :titles field" do
      let(:fields) { { titles: ["Rev. and Dr."], first_name: "Rev. and Dr.", last_name: "Harlow" } }

      it "keeps them only in the :titles" do
        expect(name).to have_attributes(titles: ["Rev. and Dr."], first_name: nil, formal_name: "Rev. and Dr. Harlow", issues: [:multiple_people])
      end
    end

    context "with all-caps titles joined by 'AND' that are also in the :titles field" do
      let(:fields) { { titles: ["REV AND DR"], first_name: "REV AND DR", last_name: "HARLOW" } }

      it "keeps them only in the :titles" do
        expect(name).to have_attributes(titles: ["REV AND DR"], first_name: nil, last_name: "Harlow", issues: [:multiple_people])
      end
    end

    context "with titles joined by 'and' that are separate in the :titles field" do
      let(:fields) { { titles: ["Rev.", "Dr."], first_name: "Rev. and Dr.", last_name: "Harlow" } }

      it "keeps only the joined titles" do
        expect(name).to have_attributes(titles: ["Rev. and Dr."], first_name: nil, formal_name: "Rev. and Dr. Harlow", issues: [:multiple_people])
      end
    end

    context "with titles joined by 'and' when only the last one is in the :titles field" do
      let(:fields) { { titles: ["Dr."], first_name: "Rev. and Dr.", last_name: "Harlow" } }

      it "keeps only the joined titles" do
        expect(name).to have_attributes(titles: ["Rev. and Dr."], first_name: nil, formal_name: "Rev. and Dr. Harlow", issues: [:multiple_people])
      end
    end

    context "with a title and a suffix when the title is in the :titles field" do
      let(:fields) { { titles: ["Dr."], first_name: "Dr. Jr.", last_name: "Harlow" } }

      it "keeps the title only in the :titles and the suffix" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: nil, name_suffix: "Jr.", issues: [:incomplete_name])
      end
    end

    context "with three joined titles that are also in the :titles field in capitals" do
      let(:fields) { { titles: ["REV AND DR AND PROF"], first_name: "Rev. and Dr. and Prof.", last_name: "Harlow" } }

      it "keeps them only in the :titles" do
        expect(name).to have_attributes(titles: ["REV AND DR AND PROF"], first_name: nil, issues: [:multiple_people])
      end
    end

    context "with titles joined by 'and' when only the first one is in the :titles field" do
      let(:fields) { { titles: ["Rev."], first_name: "Rev. and Dr.", last_name: "Harlow" } }

      it "keeps the last title as the first name" do
        expect(name).to have_attributes(titles: ["Rev."], first_name: "Dr.", formal_name: "Rev. Dr. Harlow", issues: [])
      end
    end

    context "with titles joined by 'and' without a :titles field" do
      let(:fields) { { first_name: "Rev. and Dr.", last_name: "Harlow" } }

      it "leaves 'and' out of the :titles" do
        expect(name).to have_attributes(titles: ["Rev."], first_name: "Dr.", formal_name: "Rev. Dr. Harlow", issues: [])
      end
    end

    context "with a preferred name that is also a title in the :titles field" do
      let(:fields) { { titles: ["Rev."], first_name: "(Rev)", last_name: "Harlow" } }

      it "keeps it only in the :titles" do
        expect(name).to have_attributes(titles: ["Rev."], first_name: nil, preferred_name: nil, issues: [:incomplete_name])
      end
    end

    context "with joined titles before a preferred name when the :titles field has them in capitals" do
      let(:fields) { { titles: ["REV AND DR"], first_name: "REV AND DR (MEG)", last_name: "HARLOW" } }

      it "keeps the titles only once" do
        expect(name).to have_attributes(titles: ["REV AND DR"], first_name: "Meg", preferred_name: nil, last_name: "Harlow")
      end
    end

    context "with joined titles before a preferred name when they are separate in the :titles field" do
      let(:fields) { { titles: ["Rev.", "Dr."], first_name: "Rev. and Dr. (Meg)", last_name: "Harlow" } }

      it "keeps only the joined titles" do
        expect(name).to have_attributes(titles: ["Rev. and Dr."], first_name: "Meg", preferred_name: nil, formal_name: "Rev. and Dr. Meg Harlow")
      end
    end

    context "with joined titles before a preferred name when a different title is in the :titles field" do
      let(:fields) { { titles: ["Prof."], first_name: "Rev. and Dr. (Meg)", last_name: "Harlow" } }

      it "adds the joined titles to the :titles" do
        expect(name).to have_attributes(titles: ["Prof.", "Rev. and Dr."], first_name: "Meg", preferred_name: nil, last_name: "Harlow")
      end
    end

    context "with a title and a :preferred_name" do
      let(:fields) { { first_name: "Dr.", preferred_name: "Meg", last_name: "Smith" } }

      it "keeps the title in the :titles and leaves the first name blank" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: nil, preferred_name: "Meg", salutation: "Dr. Smith", issues: [:incomplete_name])
      end
    end

    context "with a title and a preferred name in the :middle_name field" do
      let(:fields) { { first_name: "Dr.", middle_name: "(Meg)", last_name: "Smith" } }

      it "keeps the title in the :titles and leaves the first name blank" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: nil, preferred_name: "Meg", middle_name: nil, salutation: "Dr. Smith")
      end
    end

    context "with a title and a preferred name in the :last_name field" do
      let(:fields) { { first_name: "Dr.", last_name: "Smith (Meg)" } }

      it "keeps the title in the :titles and leaves the first name blank" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: nil, preferred_name: "Meg", last_name: "Smith", salutation: "Dr. Smith")
      end
    end

    context "with two titles and a :preferred_name" do
      let(:fields) { { first_name: "Rev. Dr.", preferred_name: "Meg", last_name: "Smith" } }

      it "keeps both titles in the :titles" do
        expect(name).to have_attributes(titles: ["Rev.", "Dr."], first_name: nil, preferred_name: "Meg", salutation: "Rev. Dr. Smith")
      end
    end

    context "with titles joined by 'and' and a :preferred_name" do
      let(:fields) { { first_name: "Rev. and Dr.", preferred_name: "Meg", last_name: "Smith" } }

      it "keeps the titles together in the :titles" do
        expect(name).to have_attributes(titles: ["Rev. and Dr."], first_name: nil, preferred_name: "Meg", salutation: "Rev. and Dr. Smith")
      end
    end

    context "with a title that is also in the :titles field and a :preferred_name" do
      let(:fields) { { titles: ["REV AND DR"], first_name: "REV AND DR", preferred_name: "MEG", last_name: "SMITH" } }

      it "keeps the title only once" do
        expect(name).to have_attributes(titles: ["REV AND DR"], first_name: nil, preferred_name: "Meg", last_name: "Smith")
      end
    end

    context "with a name that is also a title and a :preferred_name" do
      let(:fields) { { first_name: "Dean", preferred_name: "Deano", last_name: "Smith" } }

      it "keeps the name as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "Dean", preferred_name: "Deano", last_name: "Smith")
      end
    end

    context "with a title and a blank :preferred_name" do
      let(:fields) { { first_name: "Dr.", preferred_name: " ", last_name: "Smith" } }

      it "keeps the title as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "Dr.", last_name: "Smith")
      end
    end

    context "when the :preferred_name field is 'N/A'" do
      let(:fields) { { first_name: "Dr.", preferred_name: "N/A", last_name: "Smith" } }

      it "keeps the title as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "Dr.", preferred_name: nil, last_name: "Smith")
      end
    end

    context "with a different title in the :titles field" do
      let(:fields) { { titles: ["Dr."], first_name: "Rev", last_name: "Harlow" } }

      it "keeps it as the first name" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "Rev", formal_name: "Dr. Rev Harlow", issues: [])
      end
    end

    context "with a name that is also a title in the :titles field" do
      let(:fields) { { titles: ["Judge"], first_name: "Judge", last_name: "Harlow" } }

      it "keeps it in both" do
        expect(name).to have_attributes(titles: ["Judge"], first_name: "Judge", formal_name: "Judge Judge Harlow", issues: [])
      end
    end
  end

  describe "Leaving out titles that are repeated" do
    context "with joined titles in the :first_name field and one of them in the :titles field" do
      let(:fields) { { titles: ["Dr."], first_name: "Rev. and Dr. Meg", last_name: "Harlow" } }

      it "keeps only the joined titles" do
        expect(name).to have_attributes(titles: ["Rev. and Dr."], first_name: "Meg", formal_name: "Rev. and Dr. Meg Harlow")
      end
    end

    context "with joined titles in the :first_name field and another title in the :titles field" do
      let(:fields) { { titles: ["Prof.", "Dr."], first_name: "Rev. and Dr. Meg", last_name: "Harlow" } }

      it "keeps the other title" do
        expect(name).to have_attributes(titles: ["Prof.", "Rev. and Dr."], first_name: "Meg", formal_name: "Prof. Rev. and Dr. Meg Harlow")
      end
    end

    context "with joined titles in the :titles field and one of them in the :first_name field" do
      let(:fields) { { titles: ["Rev. and Dr."], first_name: "Dr. Meg", last_name: "Harlow" } }

      it "keeps only the joined titles" do
        expect(name).to have_attributes(titles: ["Rev. and Dr."], first_name: "Meg", formal_name: "Rev. and Dr. Meg Harlow")
      end
    end

    context "with the same joined titles in capitals in both fields" do
      let(:fields) { { titles: ["REV AND DR"], first_name: "REV AND DR MEG", last_name: "HARLOW" } }

      it "keeps the titles from the :titles field" do
        expect(name).to have_attributes(titles: ["REV AND DR"], first_name: "Meg", last_name: "Harlow")
      end
    end

    context "with two titles in both fields and only one text in the :titles field" do
      let(:fields) { { titles: "Rev. Dr.", first_name: "Rev. Dr. Meg", last_name: "Harlow" } }

      it "keeps the titles from the :titles field" do
        expect(name).to have_attributes(titles: ["Rev. Dr."], first_name: "Meg", formal_name: "Rev. Dr. Meg Harlow")
      end
    end

    context "with the same title twice in the :titles field" do
      let(:fields) { { titles: ["Dr.", "Dr."], first_name: "Meg", last_name: "Harlow" } }

      it "keeps the title only once" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "Meg", formal_name: "Dr. Meg Harlow")
      end
    end

    context "with a different title in each field" do
      let(:fields) { { titles: ["Prof."], first_name: "Dr. Meg", last_name: "Harlow" } }

      it "keeps both" do
        expect(name).to have_attributes(titles: ["Prof.", "Dr."], first_name: "Meg", formal_name: "Prof. Dr. Meg Harlow")
      end
    end

    context "with joined titles before a preferred name and one of them in the :titles field" do
      let(:fields) { { titles: ["Dr."], first_name: "Rev. and Dr. (Meg)", last_name: "Harlow" } }

      it "keeps only the joined titles" do
        expect(name).to have_attributes(titles: ["Rev. and Dr."], first_name: "Meg", formal_name: "Rev. and Dr. Meg Harlow")
      end
    end

    context "with joined titles before a preferred name with one of them" do
      let(:fields) { { first_name: "Rev. and Dr. (Dr. Bob)", last_name: "Harlow" } }

      it "keeps only the joined titles" do
        expect(name).to have_attributes(titles: ["Rev. and Dr."], first_name: "Bob", formal_name: "Rev. and Dr. Bob Harlow")
      end
    end

    context "with a title before a preferred name with joined titles" do
      let(:fields) { { first_name: "Dr. (Rev. and Dr. Bob)", last_name: "Harlow" } }

      it "keeps only the joined titles" do
        expect(name).to have_attributes(titles: ["Rev. and Dr."], first_name: "Bob", formal_name: "Rev. and Dr. Bob Harlow")
      end
    end

    context "with joined titles in the :titles field and a preferred name with one of them" do
      let(:fields) { { titles: ["Rev. and Dr."], first_name: "(Dr. Bob)", last_name: "Harlow" } }

      it "keeps only the joined titles" do
        expect(name).to have_attributes(titles: ["Rev. and Dr."], first_name: "Bob", formal_name: "Rev. and Dr. Bob Harlow")
      end
    end

    context "with the titles of two people joined in the :first_name field and without 'and' in the :titles field" do
      let(:fields) { { titles: ["Mr. Mrs."], first_name: "Mr. and Mrs. (Meg)", last_name: "Harlow" } }

      it "still has the 'multiple_people' issue" do
        expect(name).to have_attributes(titles: ["Mr. and Mrs."], first_name: "Meg", issues: [:multiple_people])
      end
    end

    context "with the titles of two people joined by '&' in one field and 'and' in the other" do
      let(:fields) { { titles: ["Mr. & Mrs."], first_name: "Mr. and Mrs. (Meg)", last_name: "Harlow" } }

      it "keeps the titles from the :titles field" do
        expect(name).to have_attributes(titles: ["Mr. & Mrs."], first_name: "Meg", issues: [:multiple_people])
      end
    end

    context "with only the titles of two people in the :first_name field and separate in the :titles field" do
      let(:fields) { { titles: ["Mr.", "Mrs."], first_name: "Mr. and Mrs.", last_name: "Harlow" } }

      it "has the 'multiple_people' issue" do
        expect(name).to have_attributes(titles: ["Mr. and Mrs."], first_name: nil, issues: [:multiple_people])
      end
    end

    context "with the titles of two people joined in the :first_name field and separate in the :titles field" do
      let(:fields) { { titles: ["Mr.", "Mrs."], first_name: "Mr. and Mrs. (Meg)", last_name: "Harlow" } }

      it "still has the 'multiple_people' issue" do
        expect(name).to have_attributes(titles: ["Mr. and Mrs."], first_name: "Meg", issues: [:multiple_people])
      end
    end
  end

  describe "Leaving out a middle name that is repeated in the :first_name field" do
    context "with the same initial in both fields" do
      let(:fields) { { first_name: "EVAN C", middle_name: "C", last_name: "Smith" } }

      it "keeps it only as the middle name" do
        expect(name).to have_attributes(first_name: "Evan", middle_name: "C.", standard_name: "Evan Smith", full_name: "Evan C. Smith")
      end
    end

    context "with an initial and the middle name it stands for" do
      let(:fields) { { first_name: "EVAN C", middle_name: "CHARLES", last_name: "Smith" } }

      it "keeps only the full middle name" do
        expect(name).to have_attributes(first_name: "Evan", middle_name: "Charles", standard_name: "Evan Smith", full_name: "Evan Charles Smith")
      end
    end

    context "with the last word of the first name before another middle name" do
      let(:fields) { { first_name: "MARY ANN", middle_name: "ANN LOUISE", last_name: "Smith" } }

      it "keeps the word only in the first name" do
        expect(name).to have_attributes(first_name: "Mary Ann", middle_name: "Louise", standard_name: "Mary Ann Smith", full_name: "Mary Ann Louise Smith")
      end
    end

    context "with only the last word of the first name" do
      let(:fields) { { first_name: "MARY ANN", middle_name: "ANN", last_name: "Smith" } }

      it "leaves no middle name" do
        expect(name).to have_attributes(first_name: "Mary Ann", middle_name: nil, standard_name: "Mary Ann Smith", full_name: "Mary Ann Smith")
      end
    end

    context "when only one field has an accent" do
      let(:fields) { { first_name: "MARIA JOSÉ", middle_name: "JOSE", last_name: "Smith" } }

      it "leaves no middle name" do
        expect(name).to have_attributes(first_name: "Maria José", middle_name: nil, standard_name: "Maria José Smith", full_name: "Maria José Smith")
      end
    end

    context "with an initial after unbroken initials" do
      let(:fields) { { first_name: "TJ A", middle_name: "ANDREW", last_name: "Smith" } }

      it "keeps only the full middle name" do
        expect(name).to have_attributes(first_name: "TJ", middle_name: "Andrew", standard_name: "TJ Smith", full_name: "TJ Andrew Smith")
      end
    end

    context "with the last two words of the first name" do
      let(:fields) { { first_name: "MARY ANN LOUISE", middle_name: "ANN LOUISE", last_name: "Smith" } }

      it "leaves no middle name" do
        expect(name).to have_attributes(first_name: "Mary Ann Louise", middle_name: nil, full_name: "Mary Ann Louise Smith")
      end
    end

    context "with the same unbroken initials in both fields" do
      let(:fields) { { first_name: "DAVID RF", middle_name: "RF", last_name: "Smith" } }

      it "keeps them only as the middle name" do
        expect(name).to have_attributes(first_name: "David", middle_name: "R. F.", full_name: "David R. F. Smith")
      end
    end

    context "with two initials and the middle names they stand for" do
      let(:fields) { { first_name: "EVAN C D", middle_name: "CHARLES DAVID", last_name: "Smith" } }

      it "keeps only the full middle names" do
        expect(name).to have_attributes(first_name: "Evan", middle_name: "Charles David", full_name: "Evan Charles David Smith")
      end
    end

    context "with a repeated word before an initial" do
      let(:fields) { { first_name: "MARY ANN C", middle_name: "ANN CHARLES", last_name: "Smith" } }

      it "keeps the word in the first name and the full middle name" do
        expect(name).to have_attributes(first_name: "Mary Ann", middle_name: "Charles", full_name: "Mary Ann Charles Smith")
      end
    end

    context "with a repeated word after an initial" do
      let(:fields) { { first_name: "MARY C ANN", middle_name: "CHARLES ANN", last_name: "Smith" } }

      it "keeps both words only as the middle name" do
        expect(name).to have_attributes(first_name: "Mary", middle_name: "Charles Ann", full_name: "Mary Charles Ann Smith")
      end
    end

    context "with an initial for the last word of the first name" do
      let(:fields) { { first_name: "MARY ANN A", middle_name: "ANN", last_name: "Smith" } }

      it "keeps the word only in the first name" do
        expect(name).to have_attributes(first_name: "Mary Ann", middle_name: nil, full_name: "Mary Ann Smith")
      end
    end

    context "with a different initial" do
      let(:fields) { { first_name: "EVAN C", middle_name: "D", last_name: "Smith" } }

      it "keeps both" do
        expect(name).to have_attributes(first_name: "Evan C.", middle_name: "D.", standard_name: "Evan C. Smith", full_name: "Evan C. D. Smith")
      end
    end

    context "with a longer name that starts with the last word of the first name" do
      let(:fields) { { first_name: "MARY ANN", middle_name: "ANNA", last_name: "Smith" } }

      it "keeps both" do
        expect(name).to have_attributes(first_name: "Mary Ann", middle_name: "Anna", full_name: "Mary Ann Anna Smith")
      end
    end

    context "with the first letter of the last word of the first name" do
      let(:fields) { { first_name: "MARY ANN", middle_name: "A", last_name: "Smith" } }

      it "keeps both" do
        expect(name).to have_attributes(first_name: "Mary Ann", middle_name: "A.", standard_name: "Mary Ann Smith", full_name: "Mary Ann A. Smith")
      end
    end

    context "with the last of several initials" do
      let(:fields) { { first_name: "D J", middle_name: "J", last_name: "Smith" } }

      it "keeps both" do
        expect(name).to have_attributes(first_name: "D. J.", middle_name: "J.", standard_name: "D. J. Smith", full_name: "D. J. J. Smith")
      end
    end

    context "with the same initial as the whole first name" do
      let(:fields) { { first_name: "J", middle_name: "J", last_name: "Smith" } }

      it "keeps both" do
        expect(name).to have_attributes(first_name: "J.", middle_name: "J.", standard_name: "J. Smith", full_name: "J. J. Smith")
      end
    end

    context "with the same word as the whole first name" do
      let(:fields) { { first_name: "JAMES", middle_name: "JAMES", last_name: "Smith" } }

      it "keeps both" do
        expect(name).to have_attributes(first_name: "James", middle_name: "James", standard_name: "James Smith", full_name: "James James Smith")
      end
    end
  end

  describe "Leaving out repeated words and titles in long names" do
    context "with a :first_name of 255 characters that ends with a repeated initial" do
      let(:fields) { { first_name: "#{'a' * 252} B", middle_name: "Bob", last_name: "Smith" } }

      it "leaves out the initial" do
        expect(name).to have_attributes(first_name: "A#{'a' * 251}", middle_name: "Bob")
      end
    end

    context "with a :first_name of 256 characters that ends with a repeated initial" do
      let(:fields) { { first_name: "#{'a' * 253} B", middle_name: "Bob", last_name: "Smith" } }

      it "keeps the initial" do
        expect(name).to have_attributes(first_name: "A#{'a' * 252} B.", middle_name: "Bob", issues: [:name_too_long])
      end
    end

    context "with a :middle_name of 255 characters and its initial in the :first_name field" do
      let(:fields) { { first_name: "Mary B", middle_name: "B#{'a' * 254}", last_name: "Smith" } }

      it "leaves out the initial" do
        expect(name).to have_attributes(first_name: "Mary", middle_name: "B#{'a' * 254}")
      end
    end

    context "with a :middle_name of 256 characters and its initial in the :first_name field" do
      let(:fields) { { first_name: "Mary B", middle_name: "B#{'a' * 255}", last_name: "Smith" } }

      it "keeps the initial" do
        expect(name).to have_attributes(first_name: "Mary B.", middle_name: "B#{'a' * 255}", issues: [:name_too_long])
      end
    end

    context "with 255 characters in the :titles field and joined titles in the :first_name field" do
      let(:fields) { { titles: ["Dr.", "T" * 251], first_name: "Rev. and Dr. Meg", last_name: "Smith" } }

      it "leaves out the repeated title" do
        expect(name.titles).to eq(["T" * 251, "Rev. and Dr."])
      end
    end

    context "with 256 characters in the :titles field and joined titles in the :first_name field" do
      let(:fields) { { titles: ["Dr.", "T" * 252], first_name: "Rev. and Dr. Meg", last_name: "Smith" } }

      it "keeps the repeated title" do
        expect(name.titles).to eq(["Dr.", "T" * 252, "Rev. and Dr."])
      end
    end

    context "with 255 characters of joined titles in the :first_name field" do
      let(:fields) { { titles: ["Dr."], first_name: "Rev.#{' and Dr.' * 28}#{' and Mrs.' * 3} Meg", last_name: "Smith" } }

      it "leaves out the repeated title" do
        expect(name.titles).to eq(["Rev.#{' and Dr.' * 28}#{' and Mrs.' * 3}"])
      end
    end

    context "with 256 characters of joined titles in the :first_name field" do
      let(:fields) { { titles: ["Dr."], first_name: "Rev.#{' and Dr.' * 27}#{' and Mrs.' * 4} Meg", last_name: "Smith" } }

      it "keeps the repeated title" do
        expect(name.titles).to eq(["Dr.", "Rev.#{' and Dr.' * 27}#{' and Mrs.' * 4}"])
      end
    end

    context "with the same title many times" do
      let(:fields) { { titles: ["Dr."] * 100, first_name: "#{'Dr. ' * 100}(Meg)", last_name: "Smith" } }

      it "keeps the title only once" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "Meg", issues: [])
      end
    end

    context "with the same title many times in the :titles field and joined titles in the :first_name field" do
      let(:fields) { { titles: ["Dr."] * 100, first_name: "Rev. and Dr. Meg", last_name: "Smith" } }

      it "leaves out the repeated title" do
        expect(name.titles).to eq(["Rev. and Dr."])
      end
    end

    context "with joined titles in the :titles field and the same title many times in the :first_name field" do
      let(:fields) { { titles: ["Rev. and Dr."], first_name: "#{'Dr. ' * 100}Meg", last_name: "Smith" } }

      it "leaves out the repeated title" do
        expect(name.titles).to eq(["Rev. and Dr."])
      end
    end

    context "with many words in the :first_name and :middle_name fields" do
      let(:fields) { { first_name: "Mary " * 10_000, middle_name: "Ann " * 10_000, last_name: "Smith" } }

      it "takes less than half a second" do
        expect { name }.to finish_within_seconds(0.5)
      end
    end

    context "with many different joined titles in the :first_name field" do
      let(:joined_titles) { %w[Rev. Dr. Prof. Mr. Mrs. Ms. Hon. Capt. Col. Gen. Sgt. Maj.].permutation(3).map { |titles| titles.join(" and ") } }
      let(:fields) { { titles: ["Dr."], first_name: "#{joined_titles.join(' ')} Meg", last_name: "Smith" } }

      it "takes less than half a second" do
        expect { name }.to finish_within_seconds(0.5)
      end
    end
  end

  describe "Reading the :middle_name field" do
    context "with only initials in capitals" do
      let(:fields) { { first_name: "JOHN", middle_name: "JD", last_name: "SMITH" } }

      it "separates them" do
        expect(name).to have_attributes(first_name: "John", middle_name: "J. D.", last_name: "Smith")
      end
    end

    context "with 'Y' before another first name" do
      let(:fields) { { first_name: "JUAN", middle_name: "Y MARIA", last_name: "GARCIA" } }

      it "keeps the two first names apart" do
        expect(name).to have_attributes(first_name: "Juan", middle_name: "y Maria", last_name: "Garcia", issues: [:multiple_people])
      end
    end

    context "with 'Y' before a Korean name" do
      let(:fields) { { first_name: "KIM", middle_name: "Y SOO", last_name: "LEE" } }

      it "reads it as an initial" do
        expect(name).to have_attributes(first_name: "Kim", middle_name: "Y. Soo", last_name: "Lee", issues: [])
      end
    end

    context "with a middle initial" do
      let(:fields) { { first_name: "John", middle_name: "a", last_name: "Smith" } }

      it "adds the period" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a middle name and an initial" do
      let(:fields) { { first_name: "John", middle_name: "andrew b", last_name: "Smith" } }

      it "corrects both" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Andrew B.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a suffix" do
      let(:fields) { { first_name: "JOHN", middle_name: "ANDREW JR", last_name: "SMITH" } }

      it "moves it to the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Andrew", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with only 'JR'" do
      let(:fields) { { first_name: "JOHN", middle_name: "JR", last_name: "SMITH" } }

      it "moves it to the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with only 'III'" do
      let(:fields) { { first_name: "John", middle_name: "III", last_name: "Smith" } }

      it "moves it to the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "III")
      end
    end

    context "with only 'V'" do
      let(:fields) { { first_name: "John", middle_name: "V", last_name: "Smith" } }

      it "keeps it as an initial" do
        expect(name).to have_attributes(first_name: "John", middle_name: "V.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with only 'Junior'" do
      let(:fields) { { first_name: "John", middle_name: "Junior", last_name: "Smith" } }

      it "keeps it as a middle name" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Junior", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with another suffix in the :last_name" do
      let(:fields) { { first_name: "John", middle_name: "Andrew Jr", last_name: "Smith III" } }

      it "uses the one in the :last_name" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Andrew", last_name: "Smith", name_suffix: "III")
      end
    end

    context "with a credential" do
      let(:fields) { { first_name: "John", middle_name: "Andrew MD", last_name: "Smith" } }

      it "moves it to the :credentials" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Andrew", last_name: "Smith", credentials: ["MD"])
      end
    end

    context "with a title" do
      let(:fields) { { first_name: "John", middle_name: "Dr. Andrew", last_name: "Smith" } }

      it "moves it to the :titles" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "John", middle_name: "Andrew", last_name: "Smith")
      end
    end

    context "with a preferred name in quotes" do
      let(:fields) { { first_name: "John", middle_name: 'Andrew "Jack"', last_name: "Smith" } }

      it "moves it to the preferred name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "Jack", middle_name: "Andrew", last_name: "Smith")
      end
    end

    context "with only a preferred name in parentheses" do
      let(:fields) { { first_name: "John", middle_name: "(Jack)", last_name: "Smith" } }

      it "leaves no middle name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "Jack", middle_name: nil, last_name: "Smith")
      end
    end

    context "with 'V' as the last word" do
      let(:fields) { { first_name: "John", middle_name: "Andrew V", last_name: "Smith" } }

      it "reads it as a middle initial" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Andrew V.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with two words in the :first_name field" do
      let(:fields) { { first_name: "Mary Ann", middle_name: "Louise", last_name: "Smith" } }

      it "keeps both as the first name" do
        expect(name).to have_attributes(first_name: "Mary Ann", middle_name: "Louise", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when it is blank" do
      let(:fields) { { first_name: "John A", middle_name: " ", last_name: "Smith" } }

      it "uses the one in the :first_name field" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: nil)
      end
    end
  end

  ##############################################################################
  ## Blank fields
  ##############################################################################

  describe "Keeping blank fields blank" do
    context "when the :last_name is nil" do
      let(:fields) { { first_name: "John A", last_name: nil } }

      it "does not take it from the first name" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: nil, name_suffix: nil)
      end

      it "has the 'incomplete_name' issue" do
        expect(name.issues).to eq([:incomplete_name])
      end
    end

    context "when the :last_name is empty" do
      let(:fields) { { first_name: "John A", last_name: "" } }

      it "does not take it from the first name" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: nil, name_suffix: nil)
      end

      it "has the 'incomplete_name' issue" do
        expect(name.issues).to eq([:incomplete_name])
      end
    end

    context "when the :last_name is a hyphen" do
      let(:fields) { { first_name: "John A", last_name: "-" } }

      it "does not take it from the first name" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: nil, name_suffix: nil)
      end

      it "has the 'incomplete_name' issue" do
        expect(name.issues).to eq([:incomplete_name])
      end
    end

    context "when the :first_name field is nil" do
      let(:fields) { { first_name: nil, last_name: "Smith Jr" } }

      it "does not take it from the last name" do
        expect(name).to have_attributes(first_name: nil, middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end

      it "has the 'incomplete_name' issue" do
        expect(name.issues).to eq([:incomplete_name])
      end
    end

    context "when the :middle_name field is 'N/A'" do
      let(:fields) { { first_name: "John", middle_name: "N/A", last_name: "Smith" } }

      it "leaves no middle name" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith")
      end

      it "keeps it in the raw input" do
        expect(name.raw_input).to eq({ first_name: "John", middle_name: "N/A", last_name: "Smith" })
      end
    end

    context "when the :preferred_name field is 'N/A'" do
      let(:fields) { { first_name: "John", preferred_name: "N/A", last_name: "Smith" } }

      it "leaves no preferred name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith")
      end
    end

    context "when the :name_suffix field is 'N/A'" do
      let(:fields) { { first_name: "John", last_name: "Smith", name_suffix: "N/A" } }

      it "leaves no :name_suffix" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when the :name_suffix field is a hyphen" do
      let(:fields) { { first_name: "John", last_name: "Smith Jr", name_suffix: "-" } }

      it "uses the one in the :last_name field" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "when the :middle_name field is 'NMN'" do
      let(:fields) { { first_name: "JOHN", middle_name: "NMN", last_name: "SMITH" } }

      it "leaves it blank" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith")
      end
    end

    context "when the :middle_name field is 'NMI'" do
      let(:fields) { { first_name: "JOHN", middle_name: "NMI", last_name: "SMITH" } }

      it "leaves it blank" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith")
      end
    end

    context "when the :middle_name field is 'NONE'" do
      let(:fields) { { first_name: "JOHN", middle_name: "NONE", last_name: "SMITH" } }

      it "leaves it blank" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith")
      end
    end

    context "when the :middle_name field is 'UNKNOWN'" do
      let(:fields) { { first_name: "JOHN", middle_name: "UNKNOWN", last_name: "SMITH" } }

      it "leaves it blank" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith")
      end
    end

    context "when the :middle_name field is 'NA'" do
      let(:fields) { { first_name: "MI", middle_name: "NA", last_name: "KIM" } }

      it "keeps it as a name" do
        expect(name).to have_attributes(first_name: "Mi", middle_name: "Na", last_name: "Kim")
      end
    end

    context "when the :preferred_name field is 'NONE'" do
      let(:fields) { { first_name: "JOHN", preferred_name: "NONE", last_name: "SMITH" } }

      it "leaves it blank" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith")
      end
    end

    context "when the :name_suffix field is 'NONE'" do
      let(:fields) { { first_name: "JOHN", last_name: "SMITH", name_suffix: "NONE" } }

      it "leaves it blank" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when the :name_suffix field is 'NA'" do
      let(:fields) { { first_name: "JOHN", last_name: "SMITH", name_suffix: "NA" } }

      it "leaves it blank" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when the :name_suffix field is 'UNKNOWN'" do
      let(:fields) { { first_name: "JOHN", last_name: "SMITH", name_suffix: "UNKNOWN" } }

      it "leaves it blank" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when the :name_suffix field is 'NONE' and the :last_name has a suffix" do
      let(:fields) { { first_name: "JOHN", last_name: "SMITH JR", name_suffix: "NONE" } }

      it "uses the suffix in the :last_name" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "when every field is blank" do
      let(:fields) { { first_name: "", last_name: "" } }

      it "has no names" do
        expect(name).to have_attributes(first_name: nil, middle_name: nil, last_name: nil, name_suffix: nil)
      end

      it "has the 'blank_name' issue" do
        expect(name.issues).to eq([:blank_name])
      end
    end
  end

  ##############################################################################
  ## Other fields
  ##############################################################################

  describe "Combining the other fields" do
    context "with :titles and :credentials" do
      let(:fields) { { titles: ["Dr."], first_name: "Ann", last_name: "Lee MD", credentials: ["PhD"] } }

      it "adds the ones found in the names" do
        expect(name).to have_attributes(titles: ["Dr."], last_name: "Lee", credentials: %w[PhD MD])
      end
    end

    context "with the same title and credential twice" do
      let(:fields) { { titles: ["Dr."], first_name: "Dr. Ann", last_name: "Lee MD", credentials: ["MD"] } }

      it "keeps one of each" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "Ann", credentials: ["MD"])
      end
    end

    context "with an untidy title and credential that are also in the names" do
      let(:fields) { { titles: ["DR"], first_name: "Dr. John", last_name: "Smith MD", credentials: ["md"] } }

      it "standardizes them and keeps one of each" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "John", last_name: "Smith", credentials: ["MD"])
      end
    end

    context "with an unknown title and credential" do
      let(:fields) { { titles: ["Archdeacon"], first_name: "Ann", last_name: "Lee", credentials: ["RN-BC"] } }

      it "keeps them as they are" do
        expect(name).to have_attributes(titles: ["Archdeacon"], credentials: ["RN-BC"])
      end
    end

    context "with a :preferred_name name" do
      let(:fields) { { first_name: "Robert (Rob)", preferred_name: "Bob", last_name: "Jones" } }

      it "uses the :preferred_name field" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Bob", last_name: "Jones")
      end
    end

    context "with an all-caps :preferred_name" do
      let(:fields) { { first_name: "ROBERT", preferred_name: "BOB", last_name: "JONES" } }

      it "corrects its capitalization" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Bob", last_name: "Jones")
      end
    end

    context "with initials as the :preferred_name" do
      let(:fields) { { first_name: "David", preferred_name: "DJ", last_name: "Smith" } }

      it "keeps them uppercase" do
        expect(name).to have_attributes(first_name: "David", preferred_name: "DJ", last_name: "Smith")
      end
    end
  end

  describe "Reading fields with different encodings" do
    context "with a UTF-8 first name and a last name in binary" do
      let(:fields) { { first_name: "José", last_name: "Nu\xF1ez".b } }

      it "reads both" do
        expect(name).to have_attributes(first_name: "José", middle_name: nil, last_name: "Nuñez")
      end
    end

    context "with a UTF-8 first name and a last name in ISO-8859-1" do
      let(:fields) { { first_name: "José", last_name: "Nuñez".encode(Encoding::ISO_8859_1) } }

      it "reads both" do
        expect(name).to have_attributes(first_name: "José", middle_name: nil, last_name: "Nuñez")
      end
    end
  end

  describe "Keeping all-caps names that resemble credentials" do
    context "with 'MA DO' as the :first_name" do
      let(:fields) { { first_name: "MA DO", last_name: "NGUYEN" } }

      it "does not read any credentials" do
        expect(name).to have_attributes(first_name: "Ma Do", middle_name: nil, last_name: "Nguyen", credentials: [])
      end
    end

    context "with 'MA DO' as the :middle_name" do
      let(:fields) { { first_name: "ANN", middle_name: "MA DO", last_name: "NGUYEN" } }

      it "does not read any credentials" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: "Ma Do", last_name: "Nguyen", credentials: [])
      end
    end
  end

  describe "Accepting string keys" do
    context "with string keys" do
      let(:fields) { { "first_name" => "JOHN A", "surname" => "SMITH JR" } }

      it "reads them like symbols" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with the same field as a symbol and a string" do
      let(:fields) { { :last_name => "Smith", "last_name" => "Jones" } }

      it "raises an ArgumentError exception without the values" do
        expect { name }.to raise_error(ArgumentError, "More than one value for the name part: last_name")
      end
    end
  end

  describe "Accepting an object that converts to a hash" do
    let(:fields) { Data.define(:to_hash).new(to_hash: { "first_name" => "JOHN A", "last_name" => "SMITH JR" }) }

    it "reads each field" do
      expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
    end

    it "keeps the hash as the raw input" do
      expect(name.raw_input).to eq({ "first_name" => "JOHN A", "last_name" => "SMITH JR" })
    end
  end

  describe "Correcting title-cased fields" do
    context "with a :last_name that starts with 'Mc'" do
      let(:fields) { { first_name: "Ann", last_name: "Mcdonald" } }

      it "corrects its capitalization" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "McDonald")
      end
    end

    context "with a :last_name that starts with 'O' and an apostrophe" do
      let(:fields) { { first_name: "Mary", last_name: "O'brien" } }

      it "corrects its capitalization" do
        expect(name).to have_attributes(first_name: "Mary", last_name: "O'Brien")
      end
    end

    context "with a :first_name that starts with 'D' and an apostrophe" do
      let(:fields) { { first_name: "D'andre", last_name: "Smith" } }

      it "corrects its capitalization" do
        expect(name).to have_attributes(first_name: "D'Andre", last_name: "Smith")
      end
    end

    context "with a hyphenated :last_name" do
      let(:fields) { { first_name: "Ana", last_name: "Garcia-lopez" } }

      it "corrects its capitalization" do
        expect(name).to have_attributes(first_name: "Ana", last_name: "Garcia-Lopez")
      end
    end

    context "with a lowercase particle after the hyphen in the :last_name" do
      let(:fields) { { first_name: "Ana", last_name: "Garcia-de la Cruz" } }

      it "keeps the particle lowercase" do
        expect(name).to have_attributes(first_name: "Ana", last_name: "Garcia-de la Cruz")
      end
    end
  end

  describe "Capitalizing fields with Mac names" do
    context "with an unlisted :last_name that has a vowel after 'Mac'" do
      let(:fields) { { first_name: "Ann", last_name: "MACOMB" } }

      it "capitalizes only the first letter" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "Macomb")
      end
    end

    context "with an unlisted :last_name that has a 'C' after 'Mac'" do
      let(:fields) { { first_name: "Ann", last_name: "MACCHIAVELLO" } }

      it "capitalizes only the first letter" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "Macchiavello")
      end
    end

    context "with an unlisted :last_name that has an 'H' after 'Mac'" do
      let(:fields) { { first_name: "Ann", last_name: "MACHAC" } }

      it "capitalizes only the first letter" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "Machac")
      end
    end

    context "with a listed :last_name that has a vowel after 'Mac'" do
      let(:fields) { { first_name: "Ann", last_name: "MACINTYRE" } }

      it "capitalizes the letter after 'Mac'" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "MacIntyre")
      end
    end

    context "with a listed :last_name that has an 'H' after 'Mac'" do
      let(:fields) { { first_name: "Ann", last_name: "MACHUGH" } }

      it "capitalizes the letter after 'Mac'" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "MacHugh")
      end
    end

    context "with a :last_name that has a 'D' after 'Mac'" do
      let(:fields) { { first_name: "Ann", last_name: "MACDONALD" } }

      it "capitalizes the letter after 'Mac'" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "MacDonald")
      end
    end

    context "with a 'Mac' name after a hyphen in the :last_name" do
      let(:fields) { { first_name: "Ann", last_name: "SMITH-MACOMB" } }

      it "capitalizes only the first letter of each piece" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "Smith-Macomb")
      end
    end

    context "with the same name as the :first_name and the :last_name" do
      let(:fields) { { first_name: "MACARTHUR", last_name: "MACARTHUR" } }

      it "capitalizes the letter after 'Mac' only in the :last_name" do
        expect(name).to have_attributes(first_name: "Macarthur", last_name: "MacArthur")
      end
    end

    context "with a listed name as the :middle_name" do
      let(:fields) { { first_name: "ANN", middle_name: "MACARTHUR", last_name: "SMITH" } }

      it "capitalizes only the first letter" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: "Macarthur", last_name: "Smith")
      end
    end

    context "with a listed name as the :preferred_name" do
      let(:fields) { { first_name: "ANN", preferred_name: "MACARTHUR", last_name: "SMITH" } }

      it "capitalizes only the first letter" do
        expect(name).to have_attributes(first_name: "Ann", preferred_name: "Macarthur", last_name: "Smith")
      end
    end
  end

  describe "Capitalizing fields with particles" do
    context "with 'VAN DER' in the :last_name" do
      let(:fields) { { first_name: "Maria", last_name: "VAN DER BERG" } }

      it "capitalizes both particles" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "Van Der Berg")
      end
    end

    context "with 'VAN DE' in the :last_name" do
      let(:fields) { { first_name: "Maria", last_name: "VAN DE BERG" } }

      it "capitalizes both particles" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "Van De Berg")
      end
    end

    context "with a lowercase :last_name" do
      let(:fields) { { first_name: "Maria", last_name: "de la cruz" } }

      it "capitalizes both particles" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "De La Cruz")
      end
    end

    context "with a sentence-case :last_name" do
      let(:fields) { { first_name: "Maria", last_name: "De la cruz" } }

      it "capitalizes both particles" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "De La Cruz")
      end
    end

    context "with particles after a hyphen in the :last_name" do
      let(:fields) { { first_name: "Maria", last_name: "GARCIA-DE LA CRUZ" } }

      it "capitalizes both particles" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "Garcia-De La Cruz")
      end
    end

    context "with particles after another word in the :last_name" do
      let(:fields) { { first_name: "Maria", last_name: "GARCIA DE LA CRUZ" } }

      it "makes both lowercase" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "Garcia de la Cruz")
      end
    end

    context "with only the first particle of the :last_name capitalized" do
      let(:fields) { { first_name: "Maria", last_name: "De la Cruz" } }

      it "keeps the particles as written" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "De la Cruz")
      end
    end

    context "with lowercase particles in a mixed-case :last_name" do
      let(:fields) { { first_name: "Maria", last_name: "de la Cruz" } }

      it "keeps the particles as written" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "de la Cruz")
      end
    end

    context "with all-caps particles in a mixed-case :last_name" do
      let(:fields) { { first_name: "Maria", last_name: "DE LA Cruz" } }

      it "capitalizes both particles" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "De La Cruz")
      end
    end

    context "with a particle in the :first_name" do
      let(:fields) { { first_name: "MARIA DEL CARMEN", last_name: "SMITH" } }

      it "makes the particle lowercase" do
        expect(name).to have_attributes(first_name: "Maria del Carmen", middle_name: nil, last_name: "Smith")
      end
    end

    context "with a particle in the :first_name and a :middle_name" do
      let(:fields) { { first_name: "MARIA DEL CARMEN", middle_name: "ELENA", last_name: "SMITH" } }

      it "makes the particle lowercase" do
        expect(name).to have_attributes(first_name: "Maria del Carmen", middle_name: "Elena", last_name: "Smith")
      end
    end

    context "with two names joined by 'y' in the :first_name and a :middle_name" do
      let(:fields) { { first_name: "JUAN Y MARIA", middle_name: "ELENA", last_name: "GARCIA" } }

      it "makes the 'y' lowercase" do
        expect(name).to have_attributes(first_name: "Juan y Maria", middle_name: "Elena", last_name: "Garcia")
      end
    end

    context "with a particle at the start of an all-caps :first_name" do
      let(:fields) { { first_name: "VAN ANH", last_name: "NGUYEN" } }

      it "capitalizes the particle" do
        expect(name).to have_attributes(first_name: "Van Anh", middle_name: nil, last_name: "Nguyen")
      end
    end

    context "with a lowercase particle at the start of a mixed-case :first_name" do
      let(:fields) { { first_name: "van Anh", last_name: "Nguyen" } }

      it "keeps the particle as it is" do
        expect(name).to have_attributes(first_name: "van Anh", middle_name: nil, last_name: "Nguyen")
      end
    end
  end

  describe "Repairing stray capitals in fields" do
    context "with two capitals at the start of the :first_name" do
      let(:fields) { { first_name: "JOhn", last_name: "Smith" } }

      it "uses title case" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith")
      end
    end

    context "with a capital at the end of the :first_name" do
      let(:fields) { { first_name: "JohN", last_name: "Smith" } }

      it "uses title case" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith")
      end
    end

    context "with only the first letter of the :first_name in lowercase" do
      let(:fields) { { first_name: "jOHN", last_name: "Smith" } }

      it "uses title case" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith")
      end
    end

    context "with two capitals at the start of the :last_name" do
      let(:fields) { { first_name: "Ann", last_name: "HIll" } }

      it "uses title case" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "Hill")
      end
    end

    context "with only the last letter of the :last_name in lowercase" do
      let(:fields) { { first_name: "Ann", last_name: "SMITh" } }

      it "uses title case" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "Smith")
      end
    end

    context "with capitals after 'Mc' in the :last_name" do
      let(:fields) { { first_name: "Ann", last_name: "McDONALD" } }

      it "capitalizes only the letter after the prefix" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "McDonald")
      end
    end

    context "with 'MC' at the start of a mixed-case :last_name" do
      let(:fields) { { first_name: "Ann", last_name: "MCCoy" } }

      it "capitalizes only the letter after the prefix" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "McCoy")
      end
    end

    context "with two capitals after an apostrophe in the :last_name" do
      let(:fields) { { first_name: "Ann", last_name: "O'BRien" } }

      it "capitalizes only the letter after the prefix" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "O'Brien")
      end
    end

    context "with an all-caps piece in the :last_name" do
      let(:fields) { { first_name: "Ann", last_name: "SMITH-Jones" } }

      it "uses title case for the first piece" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "Smith-Jones")
      end
    end

    context "with stray capitals in the :middle_name" do
      let(:fields) { { first_name: "Ann", middle_name: "ELizabeth", last_name: "Smith" } }

      it "uses title case" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: "Elizabeth", last_name: "Smith")
      end
    end

    context "with stray capitals in the :preferred_name" do
      let(:fields) { { first_name: "William", preferred_name: "BIlly", last_name: "Smith" } }

      it "uses title case" do
        expect(name).to have_attributes(first_name: "William", preferred_name: "Billy", last_name: "Smith")
      end
    end

    context "with a missing apostrophe in the :last_name" do
      let(:fields) { { first_name: "Ann", last_name: "OBrien" } }

      it "keeps the capitals" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "OBrien")
      end
    end

    context "with a missing apostrophe in the :first_name" do
      let(:fields) { { first_name: "DJuan", last_name: "Smith" } }

      it "keeps the capitals" do
        expect(name).to have_attributes(first_name: "DJuan", last_name: "Smith")
      end
    end

    context "with a suffix joined to the :last_name" do
      let(:fields) { { first_name: "Ann", last_name: "SmithJR" } }

      it "keeps the capitals" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "SmithJR")
      end
    end

    context "with a two-letter abbreviation in the :last_name" do
      let(:fields) { { first_name: "Ann", last_name: "BH-Maryville" } }

      it "keeps the capitals" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "BH-Maryville")
      end
    end
  end

  describe "Capitalizing fields that are written differently" do
    context "when only the :last_name is in capitals" do
      let(:fields) { { first_name: "Maria", last_name: "GARCIA Y LOPEZ" } }

      it "capitalizes each field" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "Garcia y Lopez")
      end
    end

    context "when only the :first_name is in capitals" do
      let(:fields) { { first_name: "JOAO PAULO", last_name: "Garcia e Souza" } }

      it "keeps the 'e' in the :last_name in lowercase" do
        expect(name).to have_attributes(first_name: "Joao Paulo", middle_name: nil, last_name: "Garcia e Souza")
      end
    end

    context "with 'Y' between two initials" do
      let(:fields) { { first_name: "J Y T", last_name: "SMITH" } }

      it "reads it as an initial" do
        expect(name).to have_attributes(first_name: "J. Y. T.", middle_name: nil, last_name: "Smith", issues: [])
      end
    end

    context "when only two first names joined by 'Y' are in capitals" do
      let(:fields) { { first_name: "JUAN Y MARIA", last_name: "Garcia" } }

      it "keeps the 'y' in lowercase" do
        expect(name).to have_attributes(first_name: "Juan y Maria", middle_name: nil, last_name: "Garcia", issues: [:multiple_people])
      end
    end
  end

  describe "Keeping organization names whole" do
    context "with an organization in the :first_name field" do
      let(:fields) { { first_name: "ACME LLC", last_name: "SMITH" } }

      it "does not change any field" do
        expect(name).to have_attributes(first_name: "ACME LLC", last_name: "SMITH", issues: [:organization_name])
      end
    end

    context "with an organization in the :last_name field" do
      let(:fields) { { first_name: nil, last_name: "Acme LLC" } }

      it "keeps the text" do
        expect(name).to have_attributes(first_name: nil, middle_name: nil, last_name: "Acme LLC", name_suffix: nil)
      end
    end

    context "with other fields" do
      let(:fields) { { titles: ["Dr."], first_name: "Acme", last_name: "Inc", name_suffix: "Jr.", credentials: ["MD"] } }

      it "keeps the other fields" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "Acme", last_name: "Inc", name_suffix: "Jr.", credentials: ["MD"])
      end
    end
  end

  describe "Leaving out an organization in parentheses" do
    context "with the organization in :first_name" do
      let(:fields) { { first_name: "JOHN (ACME LLC)", last_name: "SMITH" } }

      it "reads the person" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", issues: [])
      end
    end

    context "with the organization in :last_name" do
      let(:fields) { { first_name: "JOHN", last_name: "SMITH (ACME LLC)" } }

      it "reads the person" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", issues: [])
      end
    end

    context "with the organization in a field of its own" do
      let(:fields) { { first_name: "JOHN", middle_name: "(ACME LLC)", last_name: "SMITH" } }

      it "leaves the field blank" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", issues: [])
      end
    end

    context "when the other fields are blank" do
      let(:fields) { { first_name: nil, last_name: "(ACME LLC)" } }

      it "keeps the organization" do
        expect(name).to have_attributes(first_name: nil, last_name: "(ACME LLC)", issues: [:organization_name])
      end
    end

    context "with a trust" do
      let(:fields) { { first_name: "JOHN (SMITH FAMILY TRUST)", last_name: "SMITH" } }

      it "does not read it as a preferred name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith")
      end
    end
  end

  describe "Accepting part aliases" do
    context "with :given, :middle and :surname" do
      let(:fields) { { given: "JOHN", middle: "a", surname: "SMITH JR" } }

      it "reads them like the parts they stand for" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
      end

      it "keeps the aliases in the raw input" do
        expect(name.raw_input).to eq({ given: "JOHN", middle: "a", surname: "SMITH JR" })
      end
    end

    context "with :first and :last" do
      let(:fields) { { first: "John A", last: "Smith" } }

      it "reads them like the parts they stand for" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith")
      end
    end

    context "with :preferred and :suffix" do
      let(:fields) { { first_name: "John", preferred: "jack", last_name: "Smith", suffix: "JR" } }

      it "reads them like the parts they stand for" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "Jack", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with :given_informal, :given2, :generation and :title_suffix" do
      let(:fields) { { given: "ROBERT", given_informal: "BOB", given2: "A", surname: "JONES", generation: "JR", title_suffix: ["md"] } }

      it "reads them like the parts they stand for" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Bob", middle_name: "A.", last_name: "Jones", name_suffix: "Jr.", credentials: ["MD"])
      end
    end

    context "when the :preferred, :middle and :suffix fields are 'N/A'" do
      let(:fields) { { first_name: "John", preferred: "N/A", middle: "N/A", last_name: "Smith", suffix: "N/A" } }

      it "leaves the parts blank" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a field and its alias" do
      let(:fields) { { last_name: "Smith", surname: "Jones" } }

      it "raises an ArgumentError exception without the values" do
        expect { name }.to raise_error(ArgumentError, "More than one value for the name part: last_name")
      end
    end

    context "with :forename" do
      let(:fields) { { forename: "JOHN A", surname: "SMITH" } }

      it "reads it like the part it stands for" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith")
      end
    end
  end

  describe "Keeping the raw input" do
    let(:fields) { { first_name: "JOHN A", last_name: "SMITH JR" } }

    it "returns the fields exactly as they arrived" do
      expect(name.raw_input).to eq({ first_name: "JOHN A", last_name: "SMITH JR" })
    end
  end

  describe "Rejecting unknown fields" do
    context "with an unknown name" do
      let(:fields) { { maiden_name: "Jones" } }

      it "raises an ArgumentError exception without the value" do
        expect { name }.to raise_error(ArgumentError, "Unknown name fields: maiden_name")
      end
    end

    context "with a number" do
      let(:fields) { { 1 => "Jones" } }

      it "raises an ArgumentError exception without the value" do
        expect { name }.to raise_error(ArgumentError, "Unknown name fields: 1")
      end
    end
  end

  describe "Rejecting input that is not a hash" do
    context "with nil" do
      let(:fields) { nil }

      it "raises an ArgumentError exception" do
        expect { name }.to raise_error(ArgumentError, "Expected a hash of name parts, got: NilClass")
      end
    end

    context "with text" do
      let(:fields) { "John Smith" }

      it "raises an ArgumentError exception without the text" do
        expect { name }.to raise_error(ArgumentError, "Expected a hash of name parts, got: String")
      end
    end
  end
end
