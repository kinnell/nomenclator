# frozen_string_literal: true

RSpec.describe "Parsing text into a Person Name" do
  let(:name) { Nomenclator.parse(input) }

  ##############################################################################
  ## Name order
  ##############################################################################

  describe "Reading names in display order" do
    context "with a first name and a last name" do
      let(:input) { "John Smith" }

      it "reads the first name first" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a middle name" do
      let(:input) { "John Andrew Smith" }

      it "reads the middle name between them" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Andrew", last_name: "Smith", name_suffix: nil)
      end
    end
  end

  describe "Reading names in sort order" do
    context "with a first name and a last name" do
      let(:input) { "Smith, John" }

      it "reads the last name first" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a middle name" do
      let(:input) { "Smith, John Andrew" }

      it "reads the middle name last" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Andrew", last_name: "Smith", name_suffix: nil)
      end
    end

    context "without a space after the comma" do
      let(:input) { "Smith,John" }

      it "reads the last name first" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with several words before the comma" do
      let(:input) { "García López, José" }

      it "keeps them all in the last name" do
        expect(name).to have_attributes(first_name: "José", middle_name: nil, last_name: "García López", name_suffix: nil)
      end
    end
  end

  describe "Ignoring stray punctuation" do
    context "with punctuation around the name" do
      let(:input) { ".  Smith,    John  !" }

      it "reads only the name" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a zero-width joiner after a preferred name" do
      let(:input) { "John Smith (Jack)\u200D" }

      it "does not read it as the last name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "Jack", middle_name: nil, last_name: "Smith")
      end
    end
  end

  ##############################################################################
  ## Middle names
  ##############################################################################

  describe "Reading middle names and initials" do
    context "with a middle initial" do
      let(:input) { "John A. Smith" }

      it "keeps the period" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a middle initial without a period" do
      let(:input) { "John A Smith" }

      it "adds the period" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a lowercase middle initial" do
      let(:input) { "John e Smith" }

      it "capitalizes it" do
        expect(name).to have_attributes(first_name: "John", middle_name: "E.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a Georgian middle initial" do
      let(:input) { "გიორგი ბ. ბერიძე" }

      it "does not capitalize it" do
        expect(name).to have_attributes(first_name: "გიორგი", middle_name: "ბ.", last_name: "ბერიძე", name_suffix: nil)
      end
    end

    context "with two middle initials" do
      let(:input) { "John A. B. Smith" }

      it "keeps both" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A. B.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with joined middle initials" do
      let(:input) { "John A.B. Smith" }

      it "separates them" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A. B.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with middle initials without punctuation" do
      let(:input) { "John MT Smith" }

      it "separates them" do
        expect(name).to have_attributes(first_name: "John", middle_name: "M. T.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with an initial before a middle name" do
      let(:input) { "John A. Kenneth Smith" }

      it "keeps both in order" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A. Kenneth", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a middle name" do
      let(:input) { "Mary Ann Smith" }

      it "reads only the first word as the first name" do
        expect(name).to have_attributes(first_name: "Mary", middle_name: "Ann", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with an initial after a middle name" do
      let(:input) { "Mary Ann B. Smith" }

      it "keeps both in order" do
        expect(name).to have_attributes(first_name: "Mary", middle_name: "Ann B.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with several middle names" do
      let(:input) { "Mary Ann Louise Grace Smith" }

      it "keeps them all" do
        expect(name).to have_attributes(first_name: "Mary", middle_name: "Ann Louise Grace", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when the middle name is 'N/A'" do
      let(:input) { "John N/A Smith" }

      it "leaves no middle name" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end

      it "keeps it in the raw input" do
        expect(name.raw_input).to eq("John N/A Smith")
      end
    end

    context "with a middle initial in sort order" do
      let(:input) { "Smith, John A." }

      it "reads it after the first name" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with an all-caps 'Y' between first names in a mixed-case name" do
      let(:input) { "MARY Y ANN Smith" }

      it "reads the 'Y' as an initial" do
        expect(name).to have_attributes(first_name: "Mary", middle_name: "Y. Ann", last_name: "Smith")
      end
    end
  end

  ##############################################################################
  ## Initials as first names
  ##############################################################################

  describe "Reading a single initial as the first name" do
    context "with a period" do
      let(:input) { "J. Smith" }

      it "keeps the period" do
        expect(name).to have_attributes(first_name: "J.", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "without a period" do
      let(:input) { "J Smith" }

      it "adds the period" do
        expect(name).to have_attributes(first_name: "J.", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "when the initial is joined to the last name" do
      let(:input) { "J.Smith" }

      it "separates them" do
        expect(name).to have_attributes(first_name: "J.", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "when the initial is joined to a middle name" do
      let(:input) { "J.Robert Smith" }

      it "separates them" do
        expect(name).to have_attributes(first_name: "J.", middle_name: "Robert", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when the initial is 'I' in sort order" do
      let(:input) { "Smith, I" }

      it "does not read it as a suffix" do
        expect(name).to have_attributes(first_name: "I.", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "when the initial is 'V' in sort order" do
      let(:input) { "de la Cruz, V" }

      it "does not read it as a suffix" do
        expect(name).to have_attributes(first_name: "V.", middle_name: nil, last_name: "de la Cruz", name_suffix: nil)
      end
    end
  end

  describe "Reading several initials as the first and middle names" do
    context "with spaces and periods" do
      let(:input) { "J. R. Smith" }

      it "separates them" do
        expect(name).to have_attributes(first_name: "J.", middle_name: "R.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with spaces and no periods" do
      let(:input) { "J R Smith" }

      it "separates them" do
        expect(name).to have_attributes(first_name: "J.", middle_name: "R.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with periods and no spaces" do
      let(:input) { "J.R. Smith" }

      it "separates them" do
        expect(name).to have_attributes(first_name: "J.", middle_name: "R.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "without spaces or periods" do
      let(:input) { "TJ Smith" }

      it "keeps them together as the first name" do
        expect(name).to have_attributes(first_name: "TJ", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "without spaces or periods in an all-caps name" do
      let(:input) { "TJ SMITH" }

      it "keeps them together as the first name" do
        expect(name).to have_attributes(first_name: "TJ", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "without spaces or periods in a lowercase name" do
      let(:input) { "tj smith" }

      it "keeps them together as the first name" do
        expect(name).to have_attributes(first_name: "TJ", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "when the first initial is a vowel" do
      let(:input) { "AJ Smith" }

      it "keeps them together as the first name" do
        expect(name).to have_attributes(first_name: "AJ", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a hyphen and periods" do
      let(:input) { "J.-L. Smith" }

      it "separates them" do
        expect(name).to have_attributes(first_name: "J.", middle_name: "L.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a hyphen and no periods" do
      let(:input) { "J-L Smith" }

      it "separates them" do
        expect(name).to have_attributes(first_name: "J.", middle_name: "L.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with periods in sort order" do
      let(:input) { "Smith, J.R." }

      it "does not read them as a suffix" do
        expect(name).to have_attributes(first_name: "J.", middle_name: "R.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "without periods in sort order" do
      let(:input) { "Smith, TJ" }

      it "keeps them together as the first name" do
        expect(name).to have_attributes(first_name: "TJ", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "when the first is 'I' in sort order" do
      let(:input) { "Smith, I G" }

      it "does not read it as a suffix" do
        expect(name).to have_attributes(first_name: "I.", middle_name: "G.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with five initials" do
      let(:input) { "J. P. E. L. D. Smith" }

      it "keeps them all" do
        expect(name).to have_attributes(first_name: "J.", middle_name: "P. E. L. D.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with lowercase letters, periods and no spaces" do
      let(:input) { "j.a. smith" }

      it "puts the initials in capitals" do
        expect(name).to have_attributes(first_name: "J.", middle_name: "A.", last_name: "Smith")
      end
    end

    context "when the first initial is 'Y'" do
      let(:input) { "Y LAN TRAN" }

      it "reads it as an initial" do
        expect(name).to have_attributes(first_name: "Y.", middle_name: "Lan", last_name: "Tran")
      end
    end
  end

  describe "Keeping short names that resemble initials" do
    context "when an all-caps first name has vowels" do
      let(:input) { "JOHN Smith" }

      it "keeps it as a name" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "when an all-caps middle name has vowels" do
      let(:input) { "John PAUL Smith" }

      it "keeps it as a name" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Paul", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when the first name is 'AN'" do
      let(:input) { "AN NGUYEN" }

      it "keeps it as a name" do
        expect(name).to have_attributes(first_name: "An", middle_name: nil, last_name: "Nguyen", name_suffix: nil)
      end
    end

    context "when the first name is 'JO'" do
      let(:input) { "JO SMITH" }

      it "keeps it as a name" do
        expect(name).to have_attributes(first_name: "Jo", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "when the last name is 'Ng'" do
      let(:input) { "Ann Ng" }

      it "keeps it as a name" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Ng", name_suffix: nil)
      end
    end

    context "when the last name is one letter" do
      let(:input) { "Jo O" }

      it "keeps it as a name" do
        expect(name).to have_attributes(first_name: "Jo", middle_name: nil, last_name: "O", name_suffix: nil)
      end
    end

    context "when the first name is 'BB'" do
      let(:input) { "BB Smith" }

      it "keeps the capitals" do
        expect(name).to have_attributes(first_name: "BB", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "when a lowercase first name is a vowel and a consonant" do
      let(:input) { "ab smith" }

      it "keeps it whole" do
        expect(name).to have_attributes(first_name: "Ab", middle_name: nil, last_name: "Smith")
      end
    end
  end

  ##############################################################################
  ## Suffixes
  ##############################################################################

  describe "Finding a suffix in display order" do
    context "when it follows the last name" do
      let(:input) { "John Smith Jr." }

      it "reads the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "when it follows a comma" do
      let(:input) { "John Smith, III" }

      it "reads the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "III")
      end
    end

    context "with a middle initial" do
      let(:input) { "John A. Smith, Jr." }

      it "reads the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with a particle in the last name" do
      let(:input) { "Juan de la Vega, Jr." }

      it "reads the :name_suffix" do
        expect(name).to have_attributes(first_name: "Juan", middle_name: nil, last_name: "de la Vega", name_suffix: "Jr.")
      end
    end

    context "when it is 'V'" do
      let(:input) { "John Andrew Smith V" }

      it "reads the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Andrew", last_name: "Smith", name_suffix: "V")
      end
    end

    context "when it is 'I'" do
      let(:input) { "John Andrew Smith I" }

      it "reads the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Andrew", last_name: "Smith", name_suffix: "I")
      end
    end

    context "when it is 'J.R.'" do
      let(:input) { "John Smith J.R." }

      it "reads it as the suffix" do
        expect(name).to have_attributes(titles: [], first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "when it is 'Jnr'" do
      let(:input) { "John Smith Jnr" }

      it "reads it as the suffix" do
        expect(name).to have_attributes(titles: [], first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "when it is 'S.R.'" do
      let(:input) { "John Smith S.R." }

      it "reads it as the suffix" do
        expect(name).to have_attributes(titles: [], first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Sr.")
      end
    end

    context "when it is 'Snr'" do
      let(:input) { "John Smith Snr" }

      it "reads it as the suffix" do
        expect(name).to have_attributes(titles: [], first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Sr.")
      end
    end

    context "when it is 'VI'" do
      let(:input) { "John Smith VI" }

      it "reads it as the suffix" do
        expect(name).to have_attributes(titles: [], first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "VI")
      end
    end

    context "when it is 'VII'" do
      let(:input) { "John Smith VII" }

      it "reads it as the suffix" do
        expect(name).to have_attributes(titles: [], first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "VII")
      end
    end

    context "when it is 'VIII'" do
      let(:input) { "John Smith VIII" }

      it "reads it as the suffix" do
        expect(name).to have_attributes(titles: [], first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "VIII")
      end
    end
  end

  describe "Finding a suffix in sort order" do
    context "when it follows the last name" do
      let(:input) { "Smith Jr., John" }

      it "reads the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "when it is between the last name and the first name" do
      let(:input) { "Smith, Jr., John" }

      it "reads the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "when it follows the first name" do
      let(:input) { "Smith, John III" }

      it "reads the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "III")
      end
    end

    context "when it follows a second comma" do
      let(:input) { "Smith, John, Jr." }

      it "reads the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with a middle initial" do
      let(:input) { "Smith, John A., Jr." }

      it "reads the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with a particle in the last name" do
      let(:input) { "de la Vega, Juan III" }

      it "reads the :name_suffix" do
        expect(name).to have_attributes(first_name: "Juan", middle_name: nil, last_name: "de la Vega", name_suffix: "III")
      end
    end

    context "when it is 'V' after a second comma" do
      let(:input) { "Smith, John A., V" }

      it "reads the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "V")
      end
    end

    context "with initials as the first name" do
      let(:input) { "TURING SR, AM" }

      it "reads the :name_suffix" do
        expect(name).to have_attributes(first_name: "AM", middle_name: nil, last_name: "Turing", name_suffix: "Sr.")
      end
    end

    context "when it takes the place of the last name" do
      let(:input) { "III, John A." }

      it "reads the :name_suffix and leaves the last name empty" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: nil, name_suffix: "III")
      end
    end

    context "when it takes the place of the last name and another follows the first name" do
      let(:input) { "III, John Jr." }

      it "keeps the one after the first name" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: nil, name_suffix: "Jr.")
      end
    end

    context "when it is the only word" do
      let(:input) { "Jr." }

      it "reads it as the last name" do
        expect(name).to have_attributes(first_name: nil, middle_name: nil, last_name: "Jr.", name_suffix: nil)
      end
    end

    context "when 'J.R.' follows the last name" do
      let(:input) { "SMITH J.R., JOHN" }

      it "reads it as the suffix" do
        expect(name).to have_attributes(titles: [], first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "when 'JUNIOR' follows the first name" do
      let(:input) { "SMITH, JOHN JUNIOR" }

      it "reads it as the suffix" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Jr.")
      end
    end
  end

  describe "Handling more than one suffix" do
    context "when they follow the first name" do
      let(:input) { "Smith, John, III, Jr." }

      it "keeps the first" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "III")
      end
    end

    context "when they follow both names" do
      let(:input) { "Smith III, John Jr." }

      it "keeps the first" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "III")
      end
    end
  end

  describe "Keeping names and initials that resemble a suffix" do
    context "when 'V' is a middle initial" do
      let(:input) { "Roy V Baker" }

      it "does not read a :name_suffix" do
        expect(name).to have_attributes(first_name: "Roy", middle_name: "V.", last_name: "Baker", name_suffix: nil)
      end
    end

    context "when 'I' is a middle initial" do
      let(:input) { "Lily I Jones" }

      it "does not read a :name_suffix" do
        expect(name).to have_attributes(first_name: "Lily", middle_name: "I.", last_name: "Jones", name_suffix: nil)
      end
    end

    context "when 'V' follows a middle initial" do
      let(:input) { "John A. V" }

      it "reads it as the last name" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "V", name_suffix: nil)
      end
    end

    context "when 'V' is a middle initial before a suffix" do
      let(:input) { "Smith, John V, Jr." }

      it "reads only the last as the :name_suffix" do
        expect(name).to have_attributes(first_name: "John", middle_name: "V.", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "when 'Junior' is the first name" do
      let(:input) { "Smith, Junior" }

      it "does not read a :name_suffix" do
        expect(name).to have_attributes(first_name: "Junior", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "when 'Senior' is the last name" do
      let(:input) { "Mary Senior" }

      it "does not read a :name_suffix" do
        expect(name).to have_attributes(first_name: "Mary", middle_name: nil, last_name: "Senior", name_suffix: nil)
      end
    end

    context "when 'J.R.' comes before the last name" do
      let(:input) { "J.R. Smith" }

      it "reads it as initials" do
        expect(name).to have_attributes(titles: [], first_name: "J.", middle_name: "R.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when 'Vi' is the last name" do
      let(:input) { "Nguyen Thuy Vi" }

      it "leaves it alone" do
        expect(name).to have_attributes(titles: [], first_name: "Nguyen", middle_name: "Thuy", last_name: "Vi", name_suffix: nil)
      end
    end

    context "when 'VI' is the first name in sort order" do
      let(:input) { "NGUYEN, VI" }

      it "leaves it alone" do
        expect(name).to have_attributes(titles: [], first_name: "Vi", middle_name: nil, last_name: "Nguyen", name_suffix: nil)
      end
    end

    context "when 'V' is the last name" do
      let(:input) { "John V" }

      it "reads it as the last name" do
        expect(name).to have_attributes(first_name: "John", last_name: "V", name_suffix: nil)
      end
    end

    context "when 'JUNIOR' is the only word after the last name in sort order" do
      let(:input) { "SMITH, JUNIOR" }

      it "reads it as the first name" do
        expect(name).to have_attributes(first_name: "Junior", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when 'V' follows a middle name" do
      let(:input) { "JOHN PAUL V SMITH" }

      it "reads it as an initial" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Paul V.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when 'Junior' comes before a middle name in sort order" do
      let(:input) { "Smith Jones, Junior Lee" }

      it "reads it as the first name" do
        expect(name).to have_attributes(first_name: "Junior", middle_name: "Lee", last_name: "Smith Jones", name_suffix: nil)
      end
    end
  end

  describe "Standardizing suffixes" do
    context "when the suffix is 'jr'" do
      let(:input) { "John Smith jr" }

      it "becomes 'Jr.'" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "when the suffix is 'JUNIOR'" do
      let(:input) { "John Smith JUNIOR" }

      it "becomes 'Jr.'" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "when the suffix is 'Sr'" do
      let(:input) { "John Smith Sr" }

      it "becomes 'Sr.'" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Sr.")
      end
    end

    context "when the suffix is 'Iii'" do
      let(:input) { "John Smith Iii" }

      it "becomes 'III'" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "III")
      end
    end

    context "when the suffix is '3rd'" do
      let(:input) { "John Smith 3rd" }

      it "becomes 'III'" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "III")
      end
    end
  end

  ##############################################################################
  ## Last names with particles
  ##############################################################################

  describe "Keeping particles with the last name" do
    context "with one particle" do
      let(:input) { "Maria del Sur" }

      it "starts the last name at the particle" do
        expect(name).to have_attributes(first_name: "Maria", middle_name: nil, last_name: "del Sur", name_suffix: nil)
      end
    end

    context "with two particles" do
      let(:input) { "Maria de la Cruz" }

      it "starts the last name at the first particle" do
        expect(name).to have_attributes(first_name: "Maria", middle_name: nil, last_name: "de la Cruz", name_suffix: nil)
      end
    end

    context "with an accented particle" do
      let(:input) { "Maria dí Beppo" }

      it "starts the last name at the particle" do
        expect(name).to have_attributes(first_name: "Maria", middle_name: nil, last_name: "dí Beppo", name_suffix: nil)
      end
    end

    context "with a capitalized particle" do
      let(:input) { "Steven Den Beste" }

      it "keeps the capital" do
        expect(name).to have_attributes(first_name: "Steven", middle_name: nil, last_name: "Den Beste", name_suffix: nil)
      end
    end

    context "with two words after the particle" do
      let(:input) { "Elena de Souza Medeiros" }

      it "keeps both in the last name" do
        expect(name).to have_attributes(first_name: "Elena", middle_name: nil, last_name: "de Souza Medeiros", name_suffix: nil)
      end
    end

    context "with a middle name before the particle" do
      let(:input) { "Anna Louise van den Berg" }

      it "leaves the middle name alone" do
        expect(name).to have_attributes(first_name: "Anna", middle_name: "Louise", last_name: "van den Berg", name_suffix: nil)
      end
    end

    context "with a middle initial before the particle" do
      let(:input) { "Juan Q. de la Vega" }

      it "leaves the middle initial alone" do
        expect(name).to have_attributes(first_name: "Juan", middle_name: "Q.", last_name: "de la Vega", name_suffix: nil)
      end
    end

    context "when the name is in sort order" do
      let(:input) { "de la Cruz, Maria" }

      it "keeps them before the last name" do
        expect(name).to have_attributes(first_name: "Maria", middle_name: nil, last_name: "de la Cruz", name_suffix: nil)
      end
    end

    context "with a particle in the middle name" do
      let(:input) { "Medeiros, Elena Maria de Souza" }

      it "keeps them in the middle name" do
        expect(name).to have_attributes(first_name: "Elena", middle_name: "Maria de Souza", last_name: "Medeiros", name_suffix: nil)
      end
    end

    context "when 'ben' is lowercase in a mixed-case name" do
      let(:input) { "Ahmad ben Husain" }

      it "keeps it lowercase" do
        expect(name).to have_attributes(first_name: "Ahmad", middle_name: nil, last_name: "ben Husain", name_suffix: nil)
      end
    end

    context "with only a last name before a comma" do
      let(:input) { "van Dyke," }

      it "keeps the particle" do
        expect(name).to have_attributes(first_name: nil, last_name: "van Dyke")
      end
    end

    context "with only a lowercase last name before a comma" do
      let(:input) { "van dyke," }

      it "reads the particle as the first name" do
        expect(name).to have_attributes(first_name: "Van", last_name: "Dyke")
      end
    end

    context "with only a capitalized last name before a comma" do
      let(:input) { "Van Dyke," }

      it "reads the particle as the first name" do
        expect(name).to have_attributes(first_name: "Van", last_name: "Dyke")
      end
    end

    context "with only two particles" do
      let(:input) { "de la" }

      it "reads them as the first and last names" do
        expect(name).to have_attributes(first_name: "De", last_name: "La")
      end
    end

    context "when a particle ends an all-caps name in sort order" do
      let(:input) { "SMITH, JOHN DE" }

      it "reads it as the middle name" do
        expect(name).to have_attributes(first_name: "John", middle_name: "De", last_name: "Smith")
      end
    end
  end

  describe "Keeping two joined last names" do
    context "when 'y' joins them" do
      let(:input) { "Juan Velasquez y Garcia" }

      it "keeps both" do
        expect(name).to have_attributes(first_name: "Juan", middle_name: nil, last_name: "Velasquez y Garcia", name_suffix: nil)
      end
    end

    context "when 'e' joins them" do
      let(:input) { "Jose Aznar e Lopez" }

      it "keeps both" do
        expect(name).to have_attributes(first_name: "Jose", middle_name: nil, last_name: "Aznar e Lopez", name_suffix: nil)
      end
    end

    context "with a middle name" do
      let(:input) { "Juan Carlos Velasquez y Garcia" }

      it "leaves the middle name alone" do
        expect(name).to have_attributes(first_name: "Juan", middle_name: "Carlos", last_name: "Velasquez y Garcia", name_suffix: nil)
      end
    end

    context "when the name is in sort order" do
      let(:input) { "Velasquez y Garcia, Juan" }

      it "keeps both" do
        expect(name).to have_attributes(first_name: "Juan", middle_name: nil, last_name: "Velasquez y Garcia", name_suffix: nil)
      end
    end

    context "when 'y' is a middle initial" do
      let(:input) { "Amy y Smith" }

      it "reads it as the middle initial" do
        expect(name).to have_attributes(first_name: "Amy", middle_name: "Y.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when 'y' joins two first names" do
      let(:input) { "Juan y Maria Garcia" }

      it "keeps it with the first names" do
        expect(name).to have_attributes(titles: [], first_name: "Juan", middle_name: "y Maria", last_name: "Garcia", name_suffix: nil)
      end
    end

    context "when 'Y' joins two first names in an all-caps name" do
      let(:input) { "JUAN Y MARIA GARCIA" }

      it "keeps it with the first names" do
        expect(name).to have_attributes(titles: [], first_name: "Juan", middle_name: "y Maria", last_name: "Garcia", name_suffix: nil)
      end
    end

    context "when 'Y' is a middle initial in a mixed-case name" do
      let(:input) { "John Y Michael Smith" }

      it "reads it as a middle initial" do
        expect(name).to have_attributes(titles: [], first_name: "John", middle_name: "Y. Michael", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when 'E' joins them in an all-caps name" do
      let(:input) { "JOAO SILVA E COSTA" }

      it "reads 'E' as a middle initial" do
        expect(name).to have_attributes(first_name: "Joao", middle_name: "Silva E.", last_name: "Costa")
      end
    end

    context "when a last name starts with 'y'" do
      let(:input) { "y Lopez, Ana" }

      it "capitalizes it" do
        expect(name).to have_attributes(first_name: "Ana", last_name: "Y Lopez")
      end
    end
  end

  describe "Keeping names that resemble a particle" do
    context "when 'Van' is the first name" do
      let(:input) { "Van Nguyen" }

      it "reads it as the first name" do
        expect(name).to have_attributes(first_name: "Van", middle_name: nil, last_name: "Nguyen", name_suffix: nil)
      end
    end

    context "when 'van' is a lowercase first name" do
      let(:input) { "van Nguyen" }

      it "capitalizes it" do
        expect(name).to have_attributes(first_name: "Van", middle_name: nil, last_name: "Nguyen", name_suffix: nil)
      end
    end

    context "when 'Van' is the first name in sort order" do
      let(:input) { "Nguyen, Van" }

      it "reads it as the first name" do
        expect(name).to have_attributes(first_name: "Van", middle_name: nil, last_name: "Nguyen", name_suffix: nil)
      end
    end

    context "when 'Le' is the last name" do
      let(:input) { "Yin Le" }

      it "reads it as the last name" do
        expect(name).to have_attributes(first_name: "Yin", middle_name: nil, last_name: "Le", name_suffix: nil)
      end
    end

    context "when 'Ben' is the first name" do
      let(:input) { "Ben Alex Johnson" }

      it "reads it as the first name" do
        expect(name).to have_attributes(first_name: "Ben", middle_name: "Alex", last_name: "Johnson", name_suffix: nil)
      end
    end

    context "when 'Ben' is the middle name" do
      let(:input) { "Alex Ben Johnson" }

      it "reads it as the middle name" do
        expect(name).to have_attributes(first_name: "Alex", middle_name: "Ben", last_name: "Johnson", name_suffix: nil)
      end
    end

    context "when 'Al' is the first name" do
      let(:input) { "Al Smith" }

      it "reads it as the first name" do
        expect(name).to have_attributes(first_name: "Al", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "when a middle name follows a first name that is a particle" do
      let(:input) { "Van Thi Nguyen" }

      it "reads the particle as the first name" do
        expect(name).to have_attributes(first_name: "Van", middle_name: "Thi", last_name: "Nguyen")
      end
    end
  end

  ##############################################################################
  ## Punctuation inside names
  ##############################################################################

  describe "Keeping hyphens" do
    context "with a hyphenated first name" do
      let(:input) { "Mary-Kate Smith" }

      it "does not split it" do
        expect(name).to have_attributes(first_name: "Mary-Kate", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a hyphenated last name" do
      let(:input) { "John Smith-Jones" }

      it "does not split it" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith-Jones", name_suffix: nil)
      end
    end
  end

  describe "Keeping apostrophes" do
    context "with an apostrophe in the last name" do
      let(:input) { "Brian O'Connor" }

      it "does not split it" do
        expect(name).to have_attributes(first_name: "Brian", middle_name: nil, last_name: "O'Connor", name_suffix: nil)
      end
    end

    context "with an apostrophe in the first name" do
      let(:input) { "La'tanya Smith" }

      it "keeps its capitalization" do
        expect(name).to have_attributes(first_name: "La'tanya", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with an apostrophe at the end of each name" do
      let(:input) { "Mari' Aube'" }

      it "keeps them" do
        expect(name).to have_attributes(first_name: "Mari'", middle_name: nil, last_name: "Aube'", name_suffix: nil)
      end
    end

    context "with two apostrophes in the last name" do
      let(:input) { "Naomi Ng'ang'a" }

      it "keeps both" do
        expect(name).to have_attributes(first_name: "Naomi", middle_name: nil, last_name: "Ng'ang'a", name_suffix: nil)
      end
    end

    context "with an ʻokina in the last name" do
      let(:input) { "Leilani Nāhiʻenaʻena" }

      it "keeps it" do
        expect(name).to have_attributes(first_name: "Leilani", middle_name: nil, last_name: "Nāhiʻenaʻena", name_suffix: nil)
      end
    end

    context "with an apostrophe and a hyphen" do
      let(:input) { "Mary-Kate O'Brien-Smith" }

      it "keeps both" do
        expect(name).to have_attributes(first_name: "Mary-Kate", middle_name: nil, last_name: "O'Brien-Smith", name_suffix: nil)
      end
    end
  end

  ##############################################################################
  ## Capitalization
  ##############################################################################

  describe "Correcting capitalization" do
    context "with an all-caps name" do
      let(:input) { "SMITH,JOHN A JR" }

      it "capitalizes every part" do
        expect(name).to have_attributes(first_name: "John", middle_name: "A.", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with a lowercase name" do
      let(:input) { "john andrew smith iii" }

      it "capitalizes every part" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Andrew", last_name: "Smith", name_suffix: "III")
      end
    end

    context "with only the last name in capitals" do
      let(:input) { "Jane SMITH" }

      it "capitalizes the last name" do
        expect(name).to have_attributes(first_name: "Jane", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with an all-caps particle" do
      let(:input) { "MARIA DE LA CRUZ" }

      it "capitalizes both particles" do
        expect(name).to have_attributes(first_name: "Maria", middle_name: nil, last_name: "De La Cruz", name_suffix: nil)
      end
    end

    context "with an all-caps particle that is usually capitalized" do
      let(:input) { "JOHN LE CARRE" }

      it "capitalizes the particle" do
        expect(name).to have_attributes(first_name: "John", last_name: "Le Carre")
      end
    end

    context "with a lowercase particle in a lowercase name" do
      let(:input) { "maria von bergen" }

      it "capitalizes the particle" do
        expect(name).to have_attributes(first_name: "Maria", middle_name: nil, last_name: "Von Bergen", name_suffix: nil)
      end
    end

    context "with all-caps joined last names" do
      let(:input) { "VELASQUEZ Y GARCIA, JUAN" }

      it "makes the 'y' lowercase" do
        expect(name).to have_attributes(first_name: "Juan", middle_name: nil, last_name: "Velasquez y Garcia", name_suffix: nil)
      end
    end

    context "with accented letters" do
      let(:input) { "ÉLISE MUÑOZ" }

      it "keeps the accents" do
        expect(name).to have_attributes(first_name: "Élise", middle_name: nil, last_name: "Muñoz", name_suffix: nil)
      end
    end

    context "with a last name that starts with 'Mc'" do
      let(:input) { "donovan mcnabb-smith" }

      it "capitalizes each piece" do
        expect(name).to have_attributes(first_name: "Donovan", middle_name: nil, last_name: "McNabb-Smith", name_suffix: nil)
      end
    end

    context "with a title-cased 'Mc' last name" do
      let(:input) { "Ann Mcdonald" }

      it "corrects its capitalization" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "McDonald")
      end
    end

    context "with a title-cased last name that starts with 'O' and an apostrophe" do
      let(:input) { "Mary O'brien" }

      it "corrects its capitalization" do
        expect(name).to have_attributes(first_name: "Mary", last_name: "O'Brien")
      end
    end

    context "with a title-cased first name that starts with 'D' and an apostrophe" do
      let(:input) { "D'andre Smith" }

      it "corrects its capitalization" do
        expect(name).to have_attributes(first_name: "D'Andre", last_name: "Smith")
      end
    end

    context "with a title-cased hyphenated first name" do
      let(:input) { "Anne-marie Smith" }

      it "corrects its capitalization" do
        expect(name).to have_attributes(first_name: "Anne-Marie", last_name: "Smith")
      end
    end

    context "with title-cased particles" do
      let(:input) { "Maria De La Cruz" }

      it "keeps their capitals" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "De La Cruz")
      end
    end

    context "with all-caps particles in a mixed-case name" do
      let(:input) { "Maria DE LA Cruz" }

      it "capitalizes both" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "De La Cruz")
      end
    end

    context "with all-caps particles after a hyphen in a mixed-case name" do
      let(:input) { "Garcia-DE LA Cruz, Maria" }

      it "capitalizes both particles" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "Garcia-De La Cruz")
      end
    end

    context "with a sentence-case name that has two particles" do
      let(:input) { "Maria de la cruz" }

      it "capitalizes both particles" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "De La Cruz")
      end
    end

    context "with only the last name in capitals and two particles" do
      let(:input) { "DE LA CRUZ, Maria" }

      it "capitalizes both particles" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "De La Cruz")
      end
    end

    context "with two particles after a hyphen" do
      let(:input) { "GARCIA-DE LA CRUZ, MARIA" }

      it "capitalizes both particles" do
        expect(name).to have_attributes(first_name: "Maria", last_name: "Garcia-De La Cruz")
      end
    end

    context "with a listed Mac name as the first and last name" do
      let(:input) { "MACARTHUR MACARTHUR" }

      it "capitalizes the letter after 'Mac' only in the last name" do
        expect(name).to have_attributes(first_name: "Macarthur", last_name: "MacArthur")
      end
    end

    context "with an unlisted Mac last name" do
      let(:input) { "ANN MACOMB" }

      it "capitalizes only the first letter" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "Macomb")
      end
    end

    context "with stray capitals" do
      let(:input) { "JOhn McDONALD" }

      it "corrects both names" do
        expect(name).to have_attributes(first_name: "John", last_name: "McDonald")
      end
    end

    context "with an all-caps piece in a hyphenated last name" do
      let(:input) { "Ann SMITH-Jones" }

      it "corrects the piece" do
        expect(name).to have_attributes(first_name: "Ann", last_name: "Smith-Jones")
      end
    end

    context "with capitals that can be deliberate" do
      let(:input) { "DJuan OBrien" }

      it "keeps them" do
        expect(name).to have_attributes(first_name: "DJuan", last_name: "OBrien")
      end
    end

    context "with an all-caps 'ST' after another particle" do
      let(:input) { "JOHN DE ST CLAIR" }

      it "capitalizes both" do
        expect(name).to have_attributes(first_name: "John", last_name: "De St Clair")
      end
    end

    context "with two lowercase names joined by a slash with spaces" do
      let(:input) { "mary / ann smith" }

      it "capitalizes both names" do
        expect(name).to have_attributes(first_name: "Mary/Ann", last_name: "Smith")
      end
    end

    context "with an all-lowercase last name after an all-caps first name" do
      let(:input) { "JOHN de la cruz" }

      it "keeps the particles as written" do
        expect(name).to have_attributes(first_name: "John", last_name: "de la Cruz")
      end
    end

    context "with all-lowercase particles in the preferred name of a mixed-case name" do
      let(:input) { "Mary Smith (de la cruz)" }

      it "keeps the particles as written" do
        expect(name).to have_attributes(first_name: "Mary", preferred_name: "de la Cruz", last_name: "Smith")
      end
    end
  end

  ##############################################################################
  ## Names that are also titles
  ##############################################################################

  describe "Keeping names that are also titles" do
    context "when 'Ma' is the last name" do
      let(:input) { "Grace Ma" }

      it "reads it as the last name" do
        expect(name).to have_attributes(first_name: "Grace", middle_name: nil, last_name: "Ma", name_suffix: nil)
      end
    end

    context "when 'Doctor' is the last name" do
      let(:input) { "Jane Doctor" }

      it "reads it as the last name" do
        expect(name).to have_attributes(first_name: "Jane", middle_name: nil, last_name: "Doctor", name_suffix: nil)
      end
    end

    context "when 'Esquire' is the last name" do
      let(:input) { "John Esquire" }

      it "reads it as the last name" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Esquire", name_suffix: nil)
      end
    end

    context "when 'King' is the last name" do
      let(:input) { "Mary King" }

      it "reads it as the last name" do
        expect(name).to have_attributes(first_name: "Mary", middle_name: nil, last_name: "King", name_suffix: nil)
      end
    end

    context "when 'Prince' is the first name" do
      let(:input) { "Prince Carter Jr." }

      it "reads it as the first name" do
        expect(name).to have_attributes(first_name: "Prince", middle_name: nil, last_name: "Carter", name_suffix: "Jr.")
      end
    end

    context "when 'Queen' is the first name" do
      let(:input) { "Queen Carter" }

      it "reads it as the first name" do
        expect(name).to have_attributes(first_name: "Queen", middle_name: nil, last_name: "Carter", name_suffix: nil)
      end
    end

    context "when 'Maj' is the first name" do
      let(:input) { "Maj Lindberg" }

      it "reads it as the first name" do
        expect(name).to have_attributes(first_name: "Maj", middle_name: nil, last_name: "Lindberg", name_suffix: nil)
      end
    end
  end

  ##############################################################################
  ## Titles
  ##############################################################################

  describe "Reading titles" do
    context "with one title" do
      let(:input) { "Dr. Ann Lee" }

      it "reads the title" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "with several titles" do
      let(:input) { "Rev. Dr. Ann Lee" }

      it "keeps them in order" do
        expect(name).to have_attributes(titles: ["Rev.", "Dr."], first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "without a period" do
      let(:input) { "Mrs Ann Lee" }

      it "adds the period" do
        expect(name).to have_attributes(titles: ["Mrs."], first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "with an all-caps title" do
      let(:input) { "DR ANN LEE" }

      it "corrects its capitalization" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "with a title written in full" do
      let(:input) { "Professor Ann Lee" }

      it "keeps it in full" do
        expect(name).to have_attributes(titles: ["Professor"], first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "without a space after the title" do
      let(:input) { "Dr.Ann Lee" }

      it "separates them" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "with 'The' before the title" do
      let(:input) { "The Hon. Ann Lee" }

      it "leaves out 'The'" do
        expect(name).to have_attributes(titles: ["Hon."], first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "with a title and a suffix" do
      let(:input) { "Mr. John Smith Jr." }

      it "reads both" do
        expect(name).to have_attributes(titles: ["Mr."], first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with a title and a last name only" do
      let(:input) { "Dr. Lee" }

      it "leaves the first name empty" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: nil, middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "with an all-caps title and a last name only" do
      let(:input) { "DR LEE" }

      it "does not read the title as initials" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: nil, middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "with titles joined by 'and'" do
      let(:input) { "Mr. and Mrs. John Smith" }

      it "keeps them together" do
        expect(name).to have_attributes(titles: ["Mr. and Mrs."], first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "when the first name is also a particle" do
      let(:input) { "Mr. Van Nguyen" }

      it "reads the first name after the title" do
        expect(name).to have_attributes(titles: ["Mr."], first_name: "Van", middle_name: nil, last_name: "Nguyen", name_suffix: nil)
      end
    end

    context "with only titles joined by 'and'" do
      let(:input) { "Rev. and Dr." }

      it "leaves 'and' out of the :titles" do
        expect(name).to have_attributes(titles: ["Rev."], first_name: nil, last_name: "Dr.")
      end
    end

    context "with all-caps titles joined by 'AND'" do
      let(:input) { "MR AND MRS SMITH" }

      it "makes 'and' lowercase" do
        expect(name).to have_attributes(titles: ["Mr. and Mrs."], first_name: nil, last_name: "Smith")
      end
    end

    context "when the title follows the whole name and a comma" do
      let(:input) { "John Smith, Dr." }

      it "reads the name in display order" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "John", last_name: "Smith")
      end
    end

    context "with a title before titles joined by 'and'" do
      let(:input) { "Dr. Rev. and Mrs. Smith" }

      it "keeps only the joined titles together" do
        expect(name).to have_attributes(titles: ["Dr.", "Rev. and Mrs."], first_name: nil, last_name: "Smith")
      end
    end

    context "with a title joined to two last names" do
      let(:input) { "Mr.Jones / Smith" }

      it "reads the title and keeps the last names together" do
        expect(name).to have_attributes(titles: ["Mr."], first_name: nil, last_name: "Jones/Smith")
      end
    end
  end

  describe "Reading titles in sort order" do
    context "when the title is before the first name" do
      let(:input) { "Lee, Dr. Ann" }

      it "reads the title" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "when the title is before the last name" do
      let(:input) { "Dr. Lee, Ann" }

      it "reads the title" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "when the title follows a second comma" do
      let(:input) { "Lee, Ann, Dr." }

      it "reads the title" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "when the title is the only word after the comma" do
      let(:input) { "Lee, Dr." }

      it "leaves the first name empty" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: nil, middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "when 'MR' is the only word after the comma" do
      let(:input) { "LEE, MR" }

      it "leaves the first name empty" do
        expect(name).to have_attributes(titles: ["Mr."], first_name: nil, middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "when 'MRS' is the only word after the comma" do
      let(:input) { "LEE, MRS" }

      it "leaves the first name empty" do
        expect(name).to have_attributes(titles: ["Mrs."], first_name: nil, middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end

    context "when 'LT' is the only word after the comma" do
      let(:input) { "LEE, LT" }

      it "reads it as initials" do
        expect(name).to have_attributes(titles: [], first_name: "LT", middle_name: nil, last_name: "Lee", name_suffix: nil)
      end
    end
  end

  describe "Telling titles from names" do
    context "when 'Judge' comes before a full name" do
      let(:input) { "Judge Mary Jones" }

      it "reads it as a title" do
        expect(name).to have_attributes(titles: ["Judge"], first_name: "Mary", middle_name: nil, last_name: "Jones", name_suffix: nil)
      end
    end

    context "when 'Judge' comes before one word" do
      let(:input) { "Judge Jones" }

      it "reads it as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "Judge", middle_name: nil, last_name: "Jones", name_suffix: nil)
      end
    end

    context "when 'Sen' comes before one word" do
      let(:input) { "Sen Gupta" }

      it "reads it as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "Sen", middle_name: nil, last_name: "Gupta", name_suffix: nil)
      end
    end

    context "when 'Sen.' has a period" do
      let(:input) { "Sen. Gupta" }

      it "reads it as a title" do
        expect(name).to have_attributes(titles: ["Sen."], first_name: nil, middle_name: nil, last_name: "Gupta", name_suffix: nil)
      end
    end

    context "when 'D.R.' has two periods" do
      let(:input) { "D.R. Smith" }

      it "reads it as initials" do
        expect(name).to have_attributes(titles: [], first_name: "D.", middle_name: "R.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when 'Judge' follows the last name in sort order" do
      let(:input) { "Jones, Judge Mary" }

      it "reads it as a title" do
        expect(name).to have_attributes(titles: ["Judge"], first_name: "Mary", middle_name: nil, last_name: "Jones", name_suffix: nil)
      end
    end

    context "when 'Doctor' is the only word" do
      let(:input) { "Doctor" }

      it "reads it as the last name" do
        expect(name).to have_attributes(titles: [], first_name: nil, middle_name: nil, last_name: "Doctor", name_suffix: nil)
      end
    end

    context "when 'Justice' comes before a full name" do
      let(:input) { "Justice Marie Smith" }

      it "reads it as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "Justice", middle_name: "Marie", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when 'JUSTICE' comes before an initial in sort order" do
      let(:input) { "SMITH, JUSTICE M" }

      it "reads it as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "Justice", middle_name: "M.", last_name: "Smith", name_suffix: nil)
      end
    end

    context "when 'Hon' comes before a middle name in sort order" do
      let(:input) { "Nguyen, Hon Van" }

      it "reads it as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "Hon", middle_name: "Van", last_name: "Nguyen", name_suffix: nil)
      end
    end

    context "when 'Hon.' has a period" do
      let(:input) { "Hon. Marie Smith" }

      it "reads it as a title" do
        expect(name).to have_attributes(titles: ["Hon."], first_name: "Marie", middle_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "when 'JUDGE' comes before only an initial in sort order" do
      let(:input) { "JONES, JUDGE M" }

      it "reads it as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "Judge", middle_name: "M.", last_name: "Jones", name_suffix: nil)
      end
    end

    context "when 'The' does not come before a title" do
      let(:input) { "The John Smith" }

      it "reads it as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "The", middle_name: "John", last_name: "Smith")
      end
    end

    context "when a title follows the first name" do
      let(:input) { "Dr. John Mr. Smith" }

      it "reads only the first one as a title" do
        expect(name).to have_attributes(titles: ["Dr."], first_name: "John", middle_name: "Mr.", last_name: "Smith")
      end
    end

    context "when 'The' comes before a name and a last name that is also a title" do
      let(:input) { "The John Judge" }

      it "reads 'The' as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "The", middle_name: "John", last_name: "Judge")
      end
    end

    context "when 'The' is the only word after a last name that is also a title" do
      let(:input) { "Judge, The" }

      it "reads 'The' as the first name" do
        expect(name).to have_attributes(titles: [], first_name: "The", last_name: "Judge")
      end
    end

    context "with a title-cased title of two letters after the last name" do
      let(:input) { "Smith, Lt" }

      it "reads the title" do
        expect(name).to have_attributes(titles: ["Lt."], first_name: nil, last_name: "Smith")
      end
    end

    context "with a word before a period that is not a title" do
      let(:input) { "Jo.Smith Lee" }

      it "keeps the word whole" do
        expect(name).to have_attributes(titles: [], first_name: "Jo.Smith", last_name: "Lee")
      end
    end
  end

  ##############################################################################
  ## Credentials
  ##############################################################################

  describe "Reading credentials" do
    context "with one credential after a comma" do
      let(:input) { "Ann Lee, MD" }

      it "keeps the name in display order" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["MD"])
      end
    end

    context "with several credentials after commas" do
      let(:input) { "Ann Lee, MD, PhD" }

      it "keeps them in order" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: %w[MD PhD])
      end
    end

    context "with several credentials after one comma" do
      let(:input) { "Ann Lee, MD PhD" }

      it "separates them" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: %w[MD PhD])
      end
    end

    context "without a comma" do
      let(:input) { "Ann Lee RN BSN" }

      it "reads them from the end" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: %w[RN BSN])
      end
    end

    context "with a suffix and credentials" do
      let(:input) { "John Smith Jr., MD, PhD" }

      it "keeps them apart" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.", credentials: %w[MD PhD])
      end
    end

    context "with a credential and a suffix after one comma" do
      let(:input) { "John Smith, MD Jr." }

      it "keeps the name in display order" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.", credentials: ["MD"])
      end
    end

    context "with a credential before a suffix and no comma" do
      let(:input) { "John Smith MD Jr." }

      it "keeps them apart" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.", credentials: ["MD"])
      end
    end

    context "with several credentials before a suffix" do
      let(:input) { "John Smith, MD PhD III" }

      it "keeps them in order" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "III", credentials: %w[MD PhD])
      end
    end

    context "with a credential and the suffix 'V' after one comma" do
      let(:input) { "John Smith, MD V" }

      it "keeps the name in display order" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "V", credentials: ["MD"])
      end
    end

    context "with a credential and the suffix 'Junior' after one comma" do
      let(:input) { "John Smith, MD Junior" }

      it "keeps the name in display order" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "Jr.", credentials: ["MD"])
      end
    end

    context "with a credential before the suffix 'V' and no comma" do
      let(:input) { "John Smith MD V" }

      it "keeps them apart" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "V", credentials: ["MD"])
      end
    end

    context "with the suffix 'V' and a credential" do
      let(:input) { "John Smith V, MD" }

      it "keeps them apart" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", name_suffix: "V", credentials: ["MD"])
      end
    end

    context "with periods" do
      let(:input) { "Ann Lee, M.D." }

      it "removes the periods" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["MD"])
      end
    end

    context "with a name joined to 'Ph. D.'" do
      let(:input) { "John Ph. D.O'Brien Smith" }

      it "keeps the capitalization of the name" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Ph.D.O'Brien", last_name: "Smith")
      end
    end

    context "with a name joined to 'Ph. d.'" do
      let(:input) { "John Ph. d.O'Brien Smith" }

      it "capitalizes only the 'd'" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Ph.D.O'Brien", last_name: "Smith")
      end
    end

    context "with a name directly after the period of 'Ph. D.'" do
      let(:input) { "John Ph. D.Smith Jones" }

      it "separates the name" do
        expect(name).to have_attributes(first_name: "John", middle_name: "Ph.D. Smith", last_name: "Jones")
      end
    end

    context "with a space inside 'Ph. D.'" do
      let(:input) { "Ann Lee, Ph. D." }

      it "reads one credential" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["PhD"])
      end
    end

    context "with a lowercase credential" do
      let(:input) { "ann lee, rn" }

      it "corrects its capitalization" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["RN"])
      end
    end

    context "with a hyphenated credential" do
      let(:input) { "Ann Lee, FNP-BC" }

      it "keeps the hyphen" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["FNP-BC"])
      end
    end

    context "with a last name only" do
      let(:input) { "Lee, MD" }

      it "leaves the first name empty" do
        expect(name).to have_attributes(first_name: nil, middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["MD"])
      end
    end

    context "with a last name only and no comma" do
      let(:input) { "Lee RN" }

      it "leaves the first name empty" do
        expect(name).to have_attributes(first_name: nil, middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["RN"])
      end
    end

    context "with a suffix between commas before the credential" do
      let(:input) { "John Smith, Jr., MD" }

      it "reads both" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Jr.", credentials: ["MD"])
      end
    end

    context "with a last name only and a credential of three letters" do
      let(:input) { "Smith, DDS" }

      it "reads the credential" do
        expect(name).to have_attributes(first_name: nil, last_name: "Smith", credentials: ["DDS"])
      end
    end

    context "with a last name that is also a numeral" do
      let(:input) { "V, MD" }

      it "reads the credential" do
        expect(name).to have_attributes(first_name: nil, last_name: "V", credentials: ["MD"])
      end
    end
  end

  describe "Reading credentials in sort order" do
    context "when they follow a second comma" do
      let(:input) { "Lee, Ann, MD" }

      it "reads them" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["MD"])
      end
    end

    context "when they follow the first name" do
      let(:input) { "Lee, Ann MD" }

      it "reads them" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["MD"])
      end
    end

    context "when they follow a middle initial" do
      let(:input) { "Lee, Ann B., MD" }

      it "reads them" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: "B.", last_name: "Lee", name_suffix: nil, credentials: ["MD"])
      end
    end

    context "when they follow the last name" do
      let(:input) { "Lee MD, Ann" }

      it "reads them" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["MD"])
      end
    end

    context "with a last name of several words" do
      let(:input) { "García López, José, MD" }

      it "keeps the whole last name" do
        expect(name).to have_attributes(first_name: "José", middle_name: nil, last_name: "García López", name_suffix: nil, credentials: ["MD"])
      end
    end

    context "with particles and no first name" do
      let(:input) { "de la Cruz, MD" }

      it "keeps the whole last name" do
        expect(name).to have_attributes(first_name: nil, middle_name: nil, last_name: "de la Cruz", name_suffix: nil, credentials: ["MD"])
      end
    end

    context "with all-caps particles and no first name" do
      let(:input) { "DE LA CRUZ, MD" }

      it "keeps the whole last name" do
        expect(name).to have_attributes(first_name: nil, middle_name: nil, last_name: "De La Cruz", name_suffix: nil, credentials: ["MD"])
      end
    end

    context "with one particle and no first name" do
      let(:input) { "de Souza, MD" }

      it "keeps the whole last name" do
        expect(name).to have_attributes(first_name: nil, middle_name: nil, last_name: "de Souza", name_suffix: nil, credentials: ["MD"])
      end
    end

    context "with a suffix between commas before the credential" do
      let(:input) { "Smith, John, Jr., MD" }

      it "reads both" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Jr.", credentials: ["MD"])
      end
    end

    context "when a credential that is also a name follows a second comma" do
      let(:input) { "Smith, John, MA" }

      it "reads the credential" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", credentials: ["MA"])
      end
    end

    context "with periods in a credential that cannot be initials" do
      let(:input) { "Smith, John M.D." }

      it "reads the credential" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith", credentials: ["MD"])
      end
    end
  end

  describe "Telling credentials from names and initials" do
    context "when 'Ma' is the last name" do
      let(:input) { "Grace Ma" }

      it "does not read a credential" do
        expect(name).to have_attributes(first_name: "Grace", middle_name: nil, last_name: "Ma", name_suffix: nil, credentials: [])
      end
    end

    context "when 'MA' is the last name in an all-caps name" do
      let(:input) { "GRACE MA" }

      it "does not read a credential" do
        expect(name).to have_attributes(first_name: "Grace", middle_name: nil, last_name: "Ma", name_suffix: nil, credentials: [])
      end
    end

    context "when 'MA' follows a comma" do
      let(:input) { "Grace Lee, MA" }

      it "reads the credential" do
        expect(name).to have_attributes(first_name: "Grace", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["MA"])
      end
    end

    context "when 'Do' is the first name" do
      let(:input) { "Nguyen, Do" }

      it "does not read a credential" do
        expect(name).to have_attributes(first_name: "Do", middle_name: nil, last_name: "Nguyen", name_suffix: nil, credentials: [])
      end
    end

    context "when 'DO' is in capitals after a mixed-case name" do
      let(:input) { "Ann Lee DO" }

      it "reads the credential" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["DO"])
      end
    end

    context "when 'DO' is the last word of an all-caps name" do
      let(:input) { "LEE, ANN DO" }

      it "does not read a credential" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: "Do", last_name: "Lee", name_suffix: nil, credentials: [])
      end
    end

    context "when 'D.O.' has periods in an all-caps name" do
      let(:input) { "ANN LEE D.O." }

      it "reads the credential" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["DO"])
      end
    end

    context "when 'JD' is the only word after the last name" do
      let(:input) { "Smith, JD" }

      it "reads it as initials" do
        expect(name).to have_attributes(first_name: "JD", middle_name: nil, last_name: "Smith", name_suffix: nil, credentials: [])
      end
    end

    context "when 'V' follows 'MD' in sort order" do
      let(:input) { "Smith, John MD V" }

      it "reads them as initials" do
        expect(name).to have_attributes(first_name: "John", middle_name: "M. D. V.", last_name: "Smith", name_suffix: nil, credentials: [])
      end
    end

    context "when 'RD' comes before a suffix in sort order" do
      let(:input) { "SMITH, JOHN RD JR" }

      it "reads it as initials" do
        expect(name).to have_attributes(first_name: "John", middle_name: "R. D.", last_name: "Smith", name_suffix: "Jr.", credentials: [])
      end
    end

    context "when 'M.A.' follows the first name in sort order" do
      let(:input) { "Smith, John M.A." }

      it "reads it as initials" do
        expect(name).to have_attributes(first_name: "John", middle_name: "M. A.", last_name: "Smith", name_suffix: nil, credentials: [])
      end
    end

    context "when 'Esquire' is the last name" do
      let(:input) { "John Esquire" }

      it "does not read a credential" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Esquire", name_suffix: nil, credentials: [])
      end
    end

    context "when 'Ma' is the last name after a middle name" do
      let(:input) { "Mary Grace Ma" }

      it "does not read a credential" do
        expect(name).to have_attributes(first_name: "Mary", middle_name: "Grace", last_name: "Ma", name_suffix: nil, credentials: [])
      end
    end

    context "when 'D.O.' follows the first name in sort order" do
      let(:input) { "Lee, Ann D.O." }

      it "reads the credential" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: ["DO"])
      end
    end

    context "when 'MA DO' follows the last name in an all-caps name" do
      let(:input) { "NGUYEN, MA DO" }

      it "does not read any credentials" do
        expect(name).to have_attributes(first_name: "Ma", middle_name: "Do", last_name: "Nguyen", name_suffix: nil, credentials: [])
      end
    end

    context "when 'BA MA' is in capitals after a mixed-case last name" do
      let(:input) { "Lee, BA MA" }

      it "reads the credentials" do
        expect(name).to have_attributes(first_name: nil, middle_name: nil, last_name: "Lee", name_suffix: nil, credentials: %w[BA MA])
      end
    end

    context "when 'MD PHD' follows the last name in an all-caps name" do
      let(:input) { "SMITH, MD PHD" }

      it "reads the credentials" do
        expect(name).to have_attributes(first_name: nil, middle_name: nil, last_name: "Smith", name_suffix: nil, credentials: %w[MD PhD])
      end
    end

    context "when 'JD' is the only word after a last name with particles" do
      let(:input) { "de la Cruz, JD" }

      it "reads it as initials" do
        expect(name).to have_attributes(first_name: "JD", middle_name: nil, last_name: "de la Cruz", name_suffix: nil, credentials: [])
      end
    end

    context "when 'PT' follows only one word" do
      let(:input) { "John PT" }

      it "reads it as the last name" do
        expect(name).to have_attributes(first_name: "John", last_name: "Pt", credentials: [])
      end
    end

    context "when 'MBA' follows only one word" do
      let(:input) { "John MBA" }

      it "reads it as the last name" do
        expect(name).to have_attributes(first_name: "John", last_name: "Mba", credentials: [])
      end
    end

    context "when 'MD' follows only one word in an all-caps name" do
      let(:input) { "JOHN MD" }

      it "reads it as the last name" do
        expect(name).to have_attributes(first_name: "John", last_name: "Md", credentials: [])
      end
    end

    context "when 'PA' is the only word after the last name" do
      let(:input) { "Smith, PA" }

      it "reads it as the first name" do
        expect(name).to have_attributes(first_name: "Pa", last_name: "Smith", credentials: [])
      end
    end

    context "when 'MD' comes before the last name" do
      let(:input) { "John MD Smith" }

      it "reads it as initials" do
        expect(name).to have_attributes(first_name: "John", middle_name: "M. D.", last_name: "Smith", credentials: [])
      end
    end

    context "when 'RN' is the only word" do
      let(:input) { "RN" }

      it "reads it as the last name" do
        expect(name).to have_attributes(first_name: nil, last_name: "Rn", credentials: [])
      end
    end

    context "when 'Ma' follows two words and a comma" do
      let(:input) { "John Smith, Ma" }

      it "reads it as the first name" do
        expect(name).to have_attributes(first_name: "Ma", last_name: "John Smith", credentials: [])
      end
    end

    context "when 'MD' and 'Junior' follow a last name of one word" do
      let(:input) { "Smith, MD Junior" }

      it "reads 'MD' as the first name" do
        expect(name).to have_attributes(first_name: "Md", last_name: "Smith", name_suffix: "Jr.", credentials: [])
      end
    end

    context "with a name that is also a credential between the last and middle names" do
      let(:input) { "Smith, MBA, John" }

      it "reads it as the first name" do
        expect(name).to have_attributes(first_name: "Mba", middle_name: "John", last_name: "Smith", credentials: [])
      end
    end

    context "with a credential between a first name and an initial after a comma" do
      let(:input) { "John Smith, Ann CPA V" }

      it "keeps it as a middle name" do
        expect(name).to have_attributes(first_name: "Ann", middle_name: "Cpa V.", last_name: "John Smith", credentials: [])
      end
    end

    context "with 'PH. D.' before another credential and no name" do
      let(:input) { "PH. D. ESQ" }

      it "reads 'Ph.D.' as the last name" do
        expect(name).to have_attributes(first_name: nil, last_name: "Ph.D.", credentials: ["Esq."])
      end
    end
  end

  ##############################################################################
  ## Preferred names
  ##############################################################################

  describe "Reading preferred names" do
    context "with double quotes" do
      let(:input) { "Robert \"Bob\" Jones" }

      it "reads the preferred name" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Bob", last_name: "Jones", name_suffix: nil)
      end
    end

    context "with curly quotes" do
      let(:input) { "Robert “Bob” Jones" }

      it "reads the preferred name" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Bob", last_name: "Jones", name_suffix: nil)
      end
    end

    context "with single quotes" do
      let(:input) { "Robert 'Bob' Jones" }

      it "reads the preferred name" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Bob", last_name: "Jones", name_suffix: nil)
      end
    end

    context "with parentheses" do
      let(:input) { "Robert (Bob) Jones" }

      it "reads the preferred name" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Bob", last_name: "Jones", name_suffix: nil)
      end
    end

    context "with quotes inside parentheses" do
      let(:input) { "Robert (\"Bob\") Jones" }

      it "reads the preferred name" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Bob", last_name: "Jones", name_suffix: nil)
      end
    end

    context "with several words" do
      let(:input) { "Robert (Wild Bill) Jones" }

      it "keeps them all" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Wild Bill", last_name: "Jones", name_suffix: nil)
      end
    end

    context "with initials" do
      let(:input) { "David \"DJ\" Smith" }

      it "keeps them uppercase" do
        expect(name).to have_attributes(first_name: "David", preferred_name: "DJ", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with an all-caps name" do
      let(:input) { "ROBERT (BOB) JONES" }

      it "corrects its capitalization" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Bob", last_name: "Jones", name_suffix: nil)
      end
    end

    context "when the name is in sort order" do
      let(:input) { "Jones, Robert (Bob), Jr." }

      it "reads the preferred name" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Bob", last_name: "Jones", name_suffix: "Jr.")
      end
    end

    context "when it follows the last name" do
      let(:input) { "Robert Jones (Bob)" }

      it "reads the preferred name" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Bob", last_name: "Jones", name_suffix: nil)
      end
    end

    context "with one in quotes and another name in parentheses" do
      let(:input) { "John \"Jack\" Smith (Mary)" }

      it "reads the one in quotes" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "Jack", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a name that starts like a relationship" do
      let(:input) { "John (Sonny) Smith" }

      it "reads it as the preferred name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "Sonny", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with single quotes at the start" do
      let(:input) { "'Jack' John Smith" }

      it "reads the preferred name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "Jack", last_name: "Smith")
      end
    end

    context "with single quotes at the end" do
      let(:input) { "John Smith 'Jack'" }

      it "reads the preferred name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "Jack", last_name: "Smith")
      end
    end

    context "with lowercase initials" do
      let(:input) { "John (dj) Smith" }

      it "puts them in capitals" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "DJ", last_name: "Smith")
      end
    end

    context "with nothing else" do
      let(:input) { "(Bob)" }

      it "has no other names" do
        expect(name).to have_attributes(first_name: nil, preferred_name: "Bob", last_name: nil)
      end
    end
  end

  describe "Reading a suffix in parentheses or quotes" do
    context "with '(Jr)' after the last name" do
      let(:input) { "John Smith (Jr)" }

      it "reads the suffix" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with '(III)' in sort order" do
      let(:input) { "Smith, John (III)" }

      it "reads the suffix" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: "III")
      end
    end

    context "with '(Sr.)' before the comma" do
      let(:input) { "Smith (Sr.), John" }

      it "reads the suffix" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: "Sr.")
      end
    end

    context "with 'N/A' in parentheses" do
      let(:input) { "John (N/A) Smith" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith")
      end
    end

    context "with 'JR' in single quotes" do
      let(:input) { "JOHN SMITH 'JR'" }

      it "reads it as the suffix" do
        expect(name).to have_attributes(preferred_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with 'Jr' in quotes" do
      let(:input) { "John \"Jr\" Smith" }

      it "reads the suffix" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with a preferred name and a suffix" do
      let(:input) { "John (Jack) Smith (Jr)" }

      it "reads both" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "Jack", last_name: "Smith", name_suffix: "Jr.")
      end
    end

    context "with a space before the closing quote" do
      let(:input) { "John Smith ('Jr. ')" }

      it "reads the suffix without the quote" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", name_suffix: "Jr.")
      end
    end
  end

  describe "Leaving out codes for a missing middle name" do
    context "with 'NMN'" do
      let(:input) { "JOHN NMN SMITH" }

      it "has no middle name" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith")
      end
    end

    context "with 'NMI' in sort order" do
      let(:input) { "SMITH, JOHN NMI" }

      it "has no middle name" do
        expect(name).to have_attributes(first_name: "John", middle_name: nil, last_name: "Smith")
      end
    end

    context "when the code is the first word" do
      let(:input) { "NMI Smith" }

      it "keeps it as the first name" do
        expect(name).to have_attributes(first_name: "Nmi", middle_name: nil, last_name: "Smith")
      end
    end
  end

  describe "Ignoring text that is not a preferred name" do
    context "with a former last name in parentheses" do
      let(:input) { "Mary Smith (née Jones)" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "Mary", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Deceased' in parentheses" do
      let(:input) { "John Smith (Deceased)" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'TWIN' in parentheses" do
      let(:input) { "John Smith (TWIN)" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'DNR' in parentheses" do
      let(:input) { "John Smith (DNR)" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Niece' in parentheses" do
      let(:input) { "John Smith (Niece)" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'ex-husband' in parentheses" do
      let(:input) { "John Smith (ex-husband)" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Male' in parentheses" do
      let(:input) { "John Smith (Male)" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Veteran' in parentheses" do
      let(:input) { "John Smith (Veteran)" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Hospice' in parentheses" do
      let(:input) { "John Smith (Hospice)" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Interpreter' in parentheses" do
      let(:input) { "John Smith (Interpreter)" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Mom' in parentheses" do
      let(:input) { "John Smith (Mom)" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Fiancé' in parentheses" do
      let(:input) { "John Smith (Fiancé)" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Born 1950' in parentheses" do
      let(:input) { "John Smith (Born 1950)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Confidential' in parentheses" do
      let(:input) { "John Smith (Confidential)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'DCD' in parentheses" do
      let(:input) { "John Smith (DCD)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'DCSD' in parentheses" do
      let(:input) { "John Smith (DCSD)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Decd' in parentheses" do
      let(:input) { "John Smith (Decd)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Died 2019' in parentheses" do
      let(:input) { "John Smith (Died 2019)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'DNC' in parentheses" do
      let(:input) { "John Smith (DNC)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'DNI' in parentheses" do
      let(:input) { "John Smith (DNI)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'DOB 1950' in parentheses" do
      let(:input) { "John Smith (DOB 1950)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'DOD 2019' in parentheses" do
      let(:input) { "John Smith (DOD 2019)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Dup' in parentheses" do
      let(:input) { "John Smith (Dup)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Duplicate' in parentheses" do
      let(:input) { "John Smith (Duplicate)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Estate' in parentheses" do
      let(:input) { "John Smith (Estate)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Ex' in parentheses" do
      let(:input) { "John Smith (Ex)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Expired' in parentheses" do
      let(:input) { "John Smith (Expired)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Female' in parentheses" do
      let(:input) { "John Smith (Female)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Formerly Jones' in parentheses" do
      let(:input) { "John Smith (Formerly Jones)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'HOH' in parentheses" do
      let(:input) { "John Smith (HOH)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Inactive' in parentheses" do
      let(:input) { "John Smith (Inactive)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Late' in parentheses" do
      let(:input) { "John Smith (Late)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Legal' in parentheses" do
      let(:input) { "John Smith (Legal)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Maiden name' in parentheses" do
      let(:input) { "John Smith (Maiden name)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Married' in parentheses" do
      let(:input) { "John Smith (Married)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Minor' in parentheses" do
      let(:input) { "John Smith (Minor)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'MRN 12345' in parentheses" do
      let(:input) { "John Smith (MRN 12345)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Nee Jones' in parentheses" do
      let(:input) { "John Smith (Nee Jones)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'NMI' in parentheses" do
      let(:input) { "John Smith (NMI)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'NMN' in parentheses" do
      let(:input) { "John Smith (NMN)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'None' in parentheses" do
      let(:input) { "John Smith (None)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Power of Attorney' in parentheses" do
      let(:input) { "John Smith (Power of Attorney)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Resident' in parentheses" do
      let(:input) { "John Smith (Resident)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Retired' in parentheses" do
      let(:input) { "John Smith (Retired)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Significant other' in parentheses" do
      let(:input) { "John Smith (Significant other)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Single' in parentheses" do
      let(:input) { "John Smith (Single)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Spanish' in parentheses" do
      let(:input) { "John Smith (Spanish)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'The late' in parentheses" do
      let(:input) { "John Smith (The late)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Transgender' in parentheses" do
      let(:input) { "John Smith (Transgender)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Triplet' in parentheses" do
      let(:input) { "John Smith (Triplet)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Unknown' in parentheses" do
      let(:input) { "John Smith (Unknown)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'VIP' in parentheses" do
      let(:input) { "John Smith (VIP)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Aunt' in parentheses" do
      let(:input) { "John Smith (Aunt)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Brother' in parentheses" do
      let(:input) { "John Smith (Brother)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Caregiver' in parentheses" do
      let(:input) { "John Smith (Caregiver)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Child' in parentheses" do
      let(:input) { "John Smith (Child)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Cousin' in parentheses" do
      let(:input) { "John Smith (Cousin)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Dad' in parentheses" do
      let(:input) { "John Smith (Dad)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Daughter' in parentheses" do
      let(:input) { "John Smith (Daughter)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Father' in parentheses" do
      let(:input) { "John Smith (Father)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Fiance' in parentheses" do
      let(:input) { "John Smith (Fiance)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Fiancee' in parentheses" do
      let(:input) { "John Smith (Fiancee)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Fiancée' in parentheses" do
      let(:input) { "John Smith (Fiancée)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Friend' in parentheses" do
      let(:input) { "John Smith (Friend)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Guardian' in parentheses" do
      let(:input) { "John Smith (Guardian)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Husband' in parentheses" do
      let(:input) { "John Smith (Husband)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Mother' in parentheses" do
      let(:input) { "John Smith (Mother)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Neighbor' in parentheses" do
      let(:input) { "John Smith (Neighbor)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Nephew' in parentheses" do
      let(:input) { "John Smith (Nephew)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Parent' in parentheses" do
      let(:input) { "John Smith (Parent)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Partner' in parentheses" do
      let(:input) { "John Smith (Partner)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Sister' in parentheses" do
      let(:input) { "John Smith (Sister)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Spouse' in parentheses" do
      let(:input) { "John Smith (Spouse)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Uncle' in parentheses" do
      let(:input) { "John Smith (Uncle)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Widow' in parentheses" do
      let(:input) { "John Smith (Widow)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Widower' in parentheses" do
      let(:input) { "John Smith (Widower)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Stepson' in parentheses" do
      let(:input) { "John Smith (Stepson)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Step-daughter' in parentheses" do
      let(:input) { "John Smith (Step-daughter)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Ex wife' in parentheses" do
      let(:input) { "John Smith (Ex wife)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Grandchild' in parentheses" do
      let(:input) { "John Smith (Grandchild)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Granddaughter' in parentheses" do
      let(:input) { "John Smith (Granddaughter)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Grandfather' in parentheses" do
      let(:input) { "John Smith (Grandfather)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Grandmother' in parentheses" do
      let(:input) { "John Smith (Grandmother)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Grandparent' in parentheses" do
      let(:input) { "John Smith (Grandparent)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Grandson' in parentheses" do
      let(:input) { "John Smith (Grandson)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Great-grandson' in parentheses" do
      let(:input) { "John Smith (Great-grandson)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'he/him' in parentheses" do
      let(:input) { "John Smith (he/him)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'they/them' in parentheses" do
      let(:input) { "John Smith (they/them)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a preferred name that starts like a note" do
      let(:input) { "John Smith (Dexter)" }

      it "reads the preferred name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "Dexter", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with empty parentheses" do
      let(:input) { "John () Smith" }

      it "leaves them out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with only punctuation in quotes" do
      let(:input) { "John \"?\" Smith" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with only punctuation in parentheses before a preferred name" do
      let(:input) { "Robert (?) \"Bob\" Jones" }

      it "reads the preferred name" do
        expect(name).to have_attributes(first_name: "Robert", preferred_name: "Bob", last_name: "Jones", name_suffix: nil)
      end
    end

    context "with an unclosed parenthesis" do
      let(:input) { "John Smith (Bob" }

      it "leaves out the rest" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with apostrophes in both names" do
      let(:input) { "D'Arcy O'Neil" }

      it "does not read a preferred name" do
        expect(name).to have_attributes(first_name: "D'Arcy", preferred_name: nil, last_name: "O'Neil", name_suffix: nil)
      end
    end

    context "with '(d)' after the first name" do
      let(:input) { "John (d) Smith" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with '(d)' joined to the first name" do
      let(:input) { "JOHN(D) SMITH" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with '(deceased)' joined to the first name" do
      let(:input) { "John(deceased) Smith" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with '(dec)'" do
      let(:input) { "John (dec) Smith" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with '(dec'd)'" do
      let(:input) { "John (dec'd) Smith" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with '(d. 2019)'" do
      let(:input) { "John (d. 2019) Smith" }

      it "leaves it out" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with '(d)' after a preferred name" do
      let(:input) { "John (Jack) (d) Smith" }

      it "keeps the preferred name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "Jack", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with '(d)' before a preferred name" do
      let(:input) { "John (d) (Jack) Smith" }

      it "keeps the preferred name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "Jack", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with initials that start with 'D' in parentheses" do
      let(:input) { "John (DJ) Smith" }

      it "reads them as the preferred name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "DJ", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a name that starts with a separate 'D' in parentheses" do
      let(:input) { "John (D'Angelo) Smith" }

      it "reads it as the preferred name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "D'Angelo", last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a relationship in parentheses" do
      let(:input) { "John Smith (son)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with a relationship to another person in parentheses" do
      let(:input) { "Mary Smith (wife of John)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "Mary", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'POA' in parentheses" do
      let(:input) { "John Smith (POA)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with pronouns in parentheses" do
      let(:input) { "Mary Smith (she/her)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "Mary", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'fka' and a former name in parentheses" do
      let(:input) { "Mary Smith (fka Jones)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "Mary", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'f/k/a' and a former name in parentheses" do
      let(:input) { "Mary Smith (f/k/a Jones)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "Mary", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'a.k.a.' and another name in parentheses" do
      let(:input) { "John Smith (a.k.a. Bob)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'Do not contact' in parentheses" do
      let(:input) { "John Smith (Do not contact)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with 'ret.' in parentheses" do
      let(:input) { "John Smith (ret.)" }

      it "leaves the preferred name empty" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", name_suffix: nil)
      end
    end

    context "with an unclosed quote" do
      let(:input) { "John \"Jack Smith" }

      it "leaves out the quote" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, middle_name: "Jack", last_name: "Smith")
      end
    end

    context "with a closing parenthesis that was never opened" do
      let(:input) { "John Smith)" }

      it "leaves out the parenthesis" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith")
      end
    end
  end

  ##############################################################################
  ## Organizations
  ##############################################################################

  describe "Keeping organization names whole" do
    context "with a company" do
      let(:input) { "Acme LLC" }

      it "keeps the text as the last name" do
        expect(name).to have_attributes(first_name: nil, last_name: "Acme LLC")
      end
    end

    context "with a comma" do
      let(:input) { "Acme Corporation, Inc." }

      it "does not reorder it" do
        expect(name).to have_attributes(first_name: nil, last_name: "Acme Corporation, Inc.")
      end
    end
  end

  describe "Leaving out an organization in parentheses" do
    context "with an organization after the name" do
      let(:input) { "JOHN SMITH (ACME LLC)" }

      it "reads the person" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith", issues: [])
      end
    end

    context "with an organization after a name in sort order" do
      let(:input) { "SMITH, JOHN (ACME FOUNDATION)" }

      it "reads the person" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", issues: [])
      end
    end

    context "with an organization in the middle" do
      let(:input) { "SMITH (ACME LLC), JOHN" }

      it "reads the person" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith")
      end
    end

    context "with a comma in the organization" do
      let(:input) { "JOHN SMITH (ACME, INC.)" }

      it "reads the person" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith", credentials: [])
      end
    end

    context "with an organization in quotes" do
      let(:input) { 'JOHN "ACME LLC" SMITH' }

      it "does not read it as a preferred name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith")
      end
    end

    context "without the closing parenthesis" do
      let(:input) { "JOHN SMITH (ACME LLC" }

      it "reads the person" do
        expect(name).to have_attributes(first_name: "John", last_name: "Smith")
      end
    end

    context "with a trust" do
      let(:input) { "JOHN SMITH (SMITH FAMILY TRUST)" }

      it "does not read it as a preferred name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: nil, last_name: "Smith")
      end
    end

    context "with a preferred name too" do
      let(:input) { "JOHN SMITH (JACK) (ACME LLC)" }

      it "keeps the preferred name" do
        expect(name).to have_attributes(first_name: "John", preferred_name: "Jack", last_name: "Smith")
      end
    end

    context "with only a first name" do
      let(:input) { "JOHN (something llc)" }

      it "reads it as an incomplete name" do
        expect(name).to have_attributes(full_name: "John", issues: [:incomplete_name])
      end
    end

    context "when the name in front is an organization too" do
      let(:input) { "ACME LLC (XYZ FOUNDATION)" }

      it "keeps the text as the last name" do
        expect(name).to have_attributes(first_name: nil, last_name: "ACME LLC (XYZ FOUNDATION)", issues: [:organization_name])
      end
    end

    context "when the person is in the parentheses" do
      let(:input) { "ACME LLC (JOHN SMITH)" }

      it "keeps the text as the last name" do
        expect(name).to have_attributes(first_name: nil, last_name: "ACME LLC (JOHN SMITH)", issues: [:organization_name])
      end
    end

    context "when there is nothing else" do
      let(:input) { "(ACME LLC)" }

      it "keeps the text as the last name" do
        expect(name).to have_attributes(first_name: nil, last_name: "(ACME LLC)", issues: [:organization_name])
      end
    end

    context "when the whole text is an organization in quotes" do
      let(:input) { '"ACME LLC"' }

      it "keeps the text as the last name" do
        expect(name).to have_attributes(first_name: nil, last_name: '"ACME LLC"', issues: [:organization_name])
      end
    end

    context "when the whole text is a trust in parentheses" do
      let(:input) { "(SMITH FAMILY TRUST)" }

      it "keeps the text as the last name" do
        expect(name).to have_attributes(first_name: nil, last_name: "(SMITH FAMILY TRUST)", issues: [:incomplete_name])
      end
    end

    context "with an organization that is left out" do
      let(:input) { "JOHN SMITH (ACME LLC)" }

      it "keeps it in the raw input" do
        expect(name.raw_input).to eq("JOHN SMITH (ACME LLC)")
      end
    end
  end

  ##############################################################################
  ## Raw input, incomplete names and hostile input
  ##############################################################################

  describe "Keeping the raw input" do
    let(:input) { "  SMITH,JOHN  A " }

    it "returns it exactly as it arrived" do
      expect(name.raw_input).to eq("  SMITH,JOHN  A ")
    end
  end

  describe "Reading a one-word name" do
    let(:input) { "Smith" }

    it "reads it as the last name" do
      expect(name).to have_attributes(first_name: nil, middle_name: nil, last_name: "Smith", name_suffix: nil)
    end

    it "is incomplete" do
      expect(name).to be_incomplete
    end
  end

  describe "Reading long or hostile input quickly" do
    context "with one long word" do
      let(:input) { "a" * 10_000 }

      it "takes less than half a second" do
        expect { name }.to finish_within_seconds(0.5)
      end
    end

    context "with many short words" do
      let(:input) { "a " * 5_000 }

      it "takes less than half a second" do
        expect { name }.to finish_within_seconds(0.5)
      end
    end

    context "with a repeated word that starts a flagged phrase" do
      let(:input) { "baby " * 10_000 }

      it "takes less than half a second" do
        expect { name }.to finish_within_seconds(0.5)
      end
    end

    context "with many apostrophes" do
      let(:input) { "O'" * 5_000 }

      it "takes less than half a second" do
        expect { name }.to finish_within_seconds(0.5)
      end
    end

    context "with many open quotes" do
      let(:input) { "\"(" * 5_000 }

      it "takes less than half a second" do
        expect { name }.to finish_within_seconds(0.5)
      end
    end

    context "with many combining accents" do
      let(:input) { "e#{"\u0301" * 5_000}" }

      it "takes less than half a second" do
        expect { name }.to finish_within_seconds(0.5)
      end
    end

    context "with many credentials" do
      let(:input) { "John Smith#{' CPA' * 15_000}" }

      it "takes less than half a second" do
        expect { name }.to finish_within_seconds(0.5)
      end
    end

    context "with many titles" do
      let(:input) { "#{'Mr ' * 15_000}John Smith" }

      it "takes less than half a second" do
        expect { name }.to finish_within_seconds(0.5)
      end
    end

    context "with many commas" do
      let(:input) { "a," * 5_000 }

      it "takes less than half a second" do
        expect { name }.to finish_within_seconds(0.5)
      end
    end

    context "with many pairs of names joined by a slash with spaces" do
      let(:input) { "Ann / Bob " * 8_000 }

      it "takes less than half a second" do
        expect { name }.to finish_within_seconds(0.5)
      end
    end

    context "with one long chain of names joined by slashes with spaces" do
      let(:input) { "Ann / " * 20_000 }

      it "takes less than half a second" do
        expect { name }.to finish_within_seconds(0.5)
      end
    end
  end
end
