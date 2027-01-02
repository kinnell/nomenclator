# frozen_string_literal: true

RSpec.describe "Comparing two Person Names" do
  let(:name1) { Nomenclator.parse(input1) }
  let(:name2) { Nomenclator.parse(input2) }
  let(:comparison) { name1.compare(name2) }

  ##############################################################################
  ## Names that agree
  ##############################################################################

  describe "Ignoring differences in how a name is written" do
    context "when case, accents and order differ" do
      let(:input1) { "GARCIA, JOSE" }
      let(:input2) { "José García" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when only one Greek name is in capitals" do
      let(:input1) { "ΓΙΩΡΓΟΣ ΠΑΠΑΣ" }
      let(:input2) { "Γιωργος Παπας" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when one name has stray capitals" do
      let(:input1) { "JOhn McDONALD" }
      let(:input2) { "John McDonald" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when the particles have different capitals" do
      let(:input1) { "MARIA DE LA CRUZ" }
      let(:input2) { "Maria de la Cruz" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when an apostrophe is missing" do
      let(:input1) { "Ann O'Brien" }
      let(:input2) { "Ann OBrien" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when only one name has a title and credentials" do
      let(:input1) { "Dr. Ann Lee, MD" }
      let(:input2) { "Ann Lee" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when a last name has a hyphen or a space" do
      let(:input1) { "Smith-Jones, Mary" }
      let(:input2) { "Smith Jones, Mary" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when a last name has particles or is one word" do
      let(:input1) { "Anna van den Berg" }
      let(:input2) { "Anna Vandenberg" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when a first name has a hyphen or a space" do
      let(:input1) { "Mary-Kate Smith" }
      let(:input2) { "Mary Kate Smith" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when a first name is one word or two" do
      let(:input1) { "Maryann Smith" }
      let(:input2) { "Mary Ann Smith" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when both names have the same first initial" do
      let(:input1) { "J. Smith" }
      let(:input2) { "J Smith" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when a first name of four words is joined" do
      let(:input1) { "Anna Marie Jo Lee Smith" }
      let(:input2) { "Annamariejolee Smith" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when a last name in another script has a hyphen or a space" do
      let(:input1) { "Иванова-Петрова, Анна" }
      let(:input2) { "Иванова Петрова, Анна" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end
  end

  ##############################################################################
  ## First names
  ##############################################################################

  describe "Matching an initial to a first name" do
    context "when the initial agrees" do
      let(:input1) { "J. Smith" }
      let(:input2) { "John Smith" }

      it "is 'possible' because of 'first_initial'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:first_initial])
      end
    end

    context "when the initial is a letter that becomes two ASCII letters" do
      let(:input1) { "Þ. Jonsson" }
      let(:input2) { "Þór Jonsson" }

      it "is 'possible' because of 'first_initial'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:first_initial])
      end
    end

    context "when the initial differs" do
      let(:input1) { "J. Smith" }
      let(:input2) { "Robert Smith" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when two initials agree and one name has a middle initial" do
      let(:input1) { "J. Smith" }
      let(:input2) { "J. A. Smith" }

      it "is 'possible' because of 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:middle_name_missing])
      end
    end

    context "when a first name in a script without capital letters has one character" do
      let(:input1) { "김, 준" }
      let(:input2) { "김, 준호" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end
  end

  describe "Matching unbroken initials to a first name" do
    context "when the other initials have periods" do
      let(:name1) { Nomenclator.parse_fields(first_name: "TJ", last_name: "Smith") }
      let(:name2) { Nomenclator.parse_fields(first_name: "T.J.", last_name: "Smith") }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, score: 1.0, reasons: [])
      end
    end

    context "when the other initials have a space" do
      let(:name1) { Nomenclator.parse_fields(first_name: "TJ", last_name: "Smith") }
      let(:name2) { Nomenclator.parse_fields(first_name: "T J", last_name: "Smith") }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, score: 1.0, reasons: [])
      end
    end

    context "when only the first letter of the other name is a capital" do
      let(:name1) { Nomenclator.parse_fields(first_name: "TJ", last_name: "Smith") }
      let(:name2) { Nomenclator.parse_fields(first_name: "Tj", last_name: "Smith") }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, score: 1.0, reasons: [])
      end
    end

    context "when the initials before another first name have a space" do
      let(:name1) { Nomenclator.parse_fields(first_name: "DJ MARIE", last_name: "Smith") }
      let(:name2) { Nomenclator.parse_fields(first_name: "D J Marie", last_name: "Smith") }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, score: 1.0, reasons: [])
      end
    end

    context "when they stand for a first and middle name" do
      let(:name1) { Nomenclator.parse_fields(first_name: "TJ", last_name: "Smith") }
      let(:name2) { Nomenclator.parse_fields(first_name: "Thomas James", last_name: "Smith") }

      it "is 'possible' because of 'first_initial' and 'middle_initial'" do
        expect(comparison).to have_attributes(level: :possible, score: 0.8105, reasons: %i[first_initial middle_initial])
      end
    end

    context "when only the first one stands for a name" do
      let(:name1) { Nomenclator.parse_fields(first_name: "TJ", last_name: "Smith") }
      let(:name2) { Nomenclator.parse_fields(first_name: "Thomas", last_name: "Smith") }

      it "is 'possible' because of 'first_initial' and 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :possible, score: 0.7789, reasons: %i[first_initial middle_name_missing])
      end
    end

    context "when the other name has only the first initial" do
      let(:name1) { Nomenclator.parse_fields(first_name: "TJ", last_name: "Smith") }
      let(:name2) { Nomenclator.parse_fields(first_name: "T", last_name: "Smith") }

      it "is 'possible' because of 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :possible, score: 0.84, reasons: [:middle_name_missing])
      end
    end
  end

  describe "Comparing names with a title and a preferred name in the :first_name field" do
    context "when only the titles are the same" do
      let(:name1) { Nomenclator.parse_fields(first_name: "Dr. (Meg)", last_name: "Smith") }
      let(:name2) { Nomenclator.parse_fields(first_name: "Dr. (Tom)", last_name: "Smith") }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end
  end

  describe "Keeping a middle initial out of the first name" do
    context "with 'Eric A.' and 'Erica'" do
      let(:input1) { "Eric A. Smith" }
      let(:input2) { "Erica Smith" }

      it "is 'none' because of 'first_name_conflict' and 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[first_name_conflict middle_name_missing])
      end
    end

    context "with 'ROBERT A' and 'ROBERTA' in sort order" do
      let(:input1) { "SMITH, ROBERT A" }
      let(:input2) { "SMITH, ROBERTA" }

      it "is 'none' because of 'first_name_conflict' and 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[first_name_conflict middle_name_missing])
      end
    end

    context "with 'Louis E.' and 'Louise'" do
      let(:input1) { "Louis E. Smith" }
      let(:input2) { "Louise Smith" }

      it "is 'none' because of 'first_name_conflict' and 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[first_name_conflict middle_name_missing])
      end
    end

    context "with 'Eric A. B.' and 'Erica B.'" do
      let(:input1) { "Eric A. B. Smith" }
      let(:input2) { "Erica B. Smith" }

      it "is 'none' because of 'first_name_conflict' and 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[first_name_conflict middle_name_missing])
      end
    end

    context "with 'A.L.' and 'Al'" do
      let(:input1) { "A.L. Smith" }
      let(:input2) { "Al Smith" }

      it "is 'possible' because of 'first_initial' and 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :possible, reasons: %i[first_initial middle_name_missing])
      end
    end

    context "with 'J.O.' and 'Jo'" do
      let(:input1) { "J.O. Smith" }
      let(:input2) { "Jo Smith" }

      it "is 'possible' because of 'first_initial' and 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :possible, reasons: %i[first_initial middle_name_missing])
      end
    end

    context "with 'T. Ng' and 'Tng'" do
      let(:input1) { "T. Ng Smith" }
      let(:input2) { "Tng Smith" }

      it "is 'possible' because of 'first_initial' and 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :possible, reasons: %i[first_initial middle_name_missing])
      end
    end

    context "with 'T.J.' and 'Tj'" do
      let(:input1) { "T.J. Smith" }
      let(:input2) { "Tj Smith" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "with 'A.J.' and 'Aj'" do
      let(:input1) { "A.J. Smith" }
      let(:input2) { "Aj Smith" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end
  end

  describe "Comparing all-caps names with two-letter words" do
    context "with 'UR' and another middle name" do
      let(:name1) { Nomenclator.parse_fields(first_name: "HABIB UR", last_name: "REHMAN") }
      let(:name2) { Nomenclator.parse_fields(first_name: "HABIB RAZA", last_name: "REHMAN") }

      it "is 'possible' because of 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:middle_name_conflict])
      end
    end

    context "with 'UD' and another middle name" do
      let(:name1) { Nomenclator.parse_fields(first_name: "SALAH UD", last_name: "DIN") }
      let(:name2) { Nomenclator.parse_fields(first_name: "SALAH DAWOOD", last_name: "DIN") }

      it "is 'possible' because of 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:middle_name_conflict])
      end
    end

    context "with 'EB' and a middle name that starts with the same letter" do
      let(:name1) { Nomenclator.parse_fields(first_name: "SUN EB", last_name: "KIM") }
      let(:name2) { Nomenclator.parse_fields(first_name: "SUN EUNICE", last_name: "KIM") }

      it "is 'possible' because of 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:middle_name_conflict])
      end
    end

    context "with 'EB' and another middle name" do
      let(:name1) { Nomenclator.parse_fields(first_name: "SUN EB", last_name: "KIM") }
      let(:name2) { Nomenclator.parse_fields(first_name: "SUN BORA", last_name: "KIM") }

      it "is 'possible' because of 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:middle_name_conflict])
      end
    end

    context "when the middle names differ" do
      let(:name1) { Nomenclator.parse_fields(first_name: "SUN AH", last_name: "KIM") }
      let(:name2) { Nomenclator.parse_fields(first_name: "SUN HEE", last_name: "KIM") }

      it "is 'possible' because of 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:middle_name_conflict])
      end
    end

    context "when the middle names differ in the :middle_name field" do
      let(:name1) { Nomenclator.parse_fields(first_name: "SUNG", middle_name: "IL", last_name: "KIM") }
      let(:name2) { Nomenclator.parse_fields(first_name: "SUNG", middle_name: "LEE", last_name: "KIM") }

      it "is 'possible' because of 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:middle_name_conflict])
      end
    end
  end

  describe "Matching preferred names" do
    context "with 'Bob' and 'Robert'" do
      let(:input1) { "Bob Jones" }
      let(:input2) { "Robert Jones" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Bill' and 'William'" do
      let(:input1) { "Bill Jones" }
      let(:input2) { "William Jones" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Peggy' and 'Margaret'" do
      let(:input1) { "Peggy Hall" }
      let(:input2) { "Margaret Hall" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with a preferred name and another spelling of the first name" do
      let(:input1) { "Kathy Lee" }
      let(:input2) { "Catherine Lee" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "when only one name has a middle initial" do
      let(:input1) { "Robert J. Smith" }
      let(:input2) { "Bob Smith" }

      it "is 'likely' because of 'preferred_name' and 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :likely, reasons: %i[preferred_name middle_name_missing])
      end
    end

    context "when only one name has a middle name" do
      let(:input1) { "Robert James Smith" }
      let(:input2) { "Bob Smith" }

      it "is 'likely' because of 'preferred_name' and 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :likely, reasons: %i[preferred_name middle_name_missing])
      end
    end

    context "with a preferred name for another first name" do
      let(:input1) { "Bob Jones" }
      let(:input2) { "William Jones" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with 'Liz' and 'Elizabeth'" do
      let(:input1) { "Liz Hill" }
      let(:input2) { "Elizabeth Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Betsy' and 'Elizabeth'" do
      let(:input1) { "Betsy Hill" }
      let(:input2) { "Elizabeth Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Jack' and 'John'" do
      let(:input1) { "Jack Hill" }
      let(:input2) { "John Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Amanda' and 'Manda'" do
      let(:input1) { "Amanda Hill" }
      let(:input2) { "Manda Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Andi' and 'Andrea'" do
      let(:input1) { "Andi Hill" }
      let(:input2) { "Andrea Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Andrea' and 'Drea'" do
      let(:input1) { "Andrea Hill" }
      let(:input2) { "Drea Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Ashley' and 'Ash'" do
      let(:input1) { "Ashley Hill" }
      let(:input2) { "Ash Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Barbara' and 'Barby'" do
      let(:input1) { "Barbara Hill" }
      let(:input2) { "Barby Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Benjamin' and 'Benjy'" do
      let(:input1) { "Benjamin Hill" }
      let(:input2) { "Benjy Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Britt' and 'Brittney'" do
      let(:input1) { "Britt Hill" }
      let(:input2) { "Brittney Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Camille' and 'Cammie'" do
      let(:input1) { "Camille Hill" }
      let(:input2) { "Cammie Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Candace' and 'Candy'" do
      let(:input1) { "Candace Hill" }
      let(:input2) { "Candy Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Char' and 'Charlotte'" do
      let(:input1) { "Char Hill" }
      let(:input2) { "Charlotte Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Cher' and 'Cheryl'" do
      let(:input1) { "Cher Hill" }
      let(:input2) { "Cheryl Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Clem' and 'Clementine'" do
      let(:input1) { "Clem Hill" }
      let(:input2) { "Clementine Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Court' and 'Courtney'" do
      let(:input1) { "Court Hill" }
      let(:input2) { "Courtney Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Daniel' and 'Dann'" do
      let(:input1) { "Daniel Hill" }
      let(:input2) { "Dann Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Diana' and 'Di'" do
      let(:input1) { "Diana Hill" }
      let(:input2) { "Di Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Dorothy' and 'Dotty'" do
      let(:input1) { "Dorothy Hill" }
      let(:input2) { "Dotty Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Earnest' and 'Ernie'" do
      let(:input1) { "Earnest Hill" }
      let(:input2) { "Ernie Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Edythe' and 'Edye'" do
      let(:input1) { "Edythe Hill" }
      let(:input2) { "Edye Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Evangeline' and 'Vangie'" do
      let(:input1) { "Evangeline Hill" }
      let(:input2) { "Vangie Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Geoff' and 'Geoffrey'" do
      let(:input1) { "Geoff Hill" }
      let(:input2) { "Geoffrey Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Geraldine' and 'Gerri'" do
      let(:input1) { "Geraldine Hill" }
      let(:input2) { "Gerri Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Geraldine' and 'Gerrie'" do
      let(:input1) { "Geraldine Hill" }
      let(:input2) { "Gerrie Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Gert' and 'Gertrude'" do
      let(:input1) { "Gert Hill" }
      let(:input2) { "Gertrude Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Gregg' and 'Greggory'" do
      let(:input1) { "Gregg Hill" }
      let(:input2) { "Greggory Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Jacqueline' and 'Jacqui'" do
      let(:input1) { "Jacqueline Hill" }
      let(:input2) { "Jacqui Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Jenn' and 'Jennifer'" do
      let(:input1) { "Jenn Hill" }
      let(:input2) { "Jennifer Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Jenni' and 'Jennifer'" do
      let(:input1) { "Jenni Hill" }
      let(:input2) { "Jennifer Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Jennie' and 'Jennifer'" do
      let(:input1) { "Jennie Hill" }
      let(:input2) { "Jennifer Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Jill' and 'Jillian'" do
      let(:input1) { "Jill Hill" }
      let(:input2) { "Jillian Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Jonny' and 'John'" do
      let(:input1) { "Jonny Hill" }
      let(:input2) { "John Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Jud' and 'Judson'" do
      let(:input1) { "Jud Hill" }
      let(:input2) { "Judson Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Judie' and 'Judith'" do
      let(:input1) { "Judie Hill" }
      let(:input2) { "Judith Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Kym' and 'Kymberly'" do
      let(:input1) { "Kym Hill" }
      let(:input2) { "Kymberly Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Latisha' and 'Tish'" do
      let(:input1) { "Latisha Hill" }
      let(:input2) { "Tish Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Lem' and 'Lemuel'" do
      let(:input1) { "Lem Hill" }
      let(:input2) { "Lemuel Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Lissa' and 'Melissa'" do
      let(:input1) { "Lissa Hill" }
      let(:input2) { "Melissa Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Lonny' and 'Lon'" do
      let(:input1) { "Lonny Hill" }
      let(:input2) { "Lon Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Lorraine' and 'Lorie'" do
      let(:input1) { "Lorraine Hill" }
      let(:input2) { "Lorie Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Lorraine' and 'Lorrie'" do
      let(:input1) { "Lorraine Hill" }
      let(:input2) { "Lorrie Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Lucille' and 'Lu'" do
      let(:input1) { "Lucille Hill" }
      let(:input2) { "Lu Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Mal' and 'Malcolm'" do
      let(:input1) { "Mal Hill" }
      let(:input2) { "Malcolm Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Margaret' and 'Margy'" do
      let(:input1) { "Margaret Hill" }
      let(:input2) { "Margy Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Margarita' and 'Margo'" do
      let(:input1) { "Margarita Hill" }
      let(:input2) { "Margo Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Marv' and 'Marvin'" do
      let(:input1) { "Marv Hill" }
      let(:input2) { "Marvin Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Melinda' and 'Mindy'" do
      let(:input1) { "Melinda Hill" }
      let(:input2) { "Mindy Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Michelle' and 'Chelle'" do
      let(:input1) { "Michelle Hill" }
      let(:input2) { "Chelle Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Mimi' and 'Miriam'" do
      let(:input1) { "Mimi Hill" }
      let(:input2) { "Miriam Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Montgomery' and 'Monty'" do
      let(:input1) { "Montgomery Hill" }
      let(:input2) { "Monty Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Myrtle' and 'Myrt'" do
      let(:input1) { "Myrtle Hill" }
      let(:input2) { "Myrt Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Nat' and 'Nathaniel'" do
      let(:input1) { "Nat Hill" }
      let(:input2) { "Nathaniel Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Newton' and 'Newt'" do
      let(:input1) { "Newton Hill" }
      let(:input2) { "Newt Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Prudence' and 'Prue'" do
      let(:input1) { "Prudence Hill" }
      let(:input2) { "Prue Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Rebecca' and 'Reba'" do
      let(:input1) { "Rebecca Hill" }
      let(:input2) { "Reba Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Roxanne' and 'Roxie'" do
      let(:input1) { "Roxanne Hill" }
      let(:input2) { "Roxie Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Scotty' and 'Scott'" do
      let(:input1) { "Scotty Hill" }
      let(:input2) { "Scott Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Shirl' and 'Shirley'" do
      let(:input1) { "Shirl Hill" }
      let(:input2) { "Shirley Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Stu' and 'Stuart'" do
      let(:input1) { "Stu Hill" }
      let(:input2) { "Stuart Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Thom' and 'Thomas'" do
      let(:input1) { "Thom Hill" }
      let(:input2) { "Thomas Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Vickie' and 'Victoria'" do
      let(:input1) { "Vickie Hill" }
      let(:input2) { "Victoria Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Westley' and 'West'" do
      let(:input1) { "Westley Hill" }
      let(:input2) { "West Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Wil' and 'Wilfred'" do
      let(:input1) { "Wil Hill" }
      let(:input2) { "Wilfred Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'William' and 'Willy'" do
      let(:input1) { "William Hill" }
      let(:input2) { "Willy Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Winnifred' and 'Winnie'" do
      let(:input1) { "Winnifred Hill" }
      let(:input2) { "Winnie Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Woodrow' and 'Woody'" do
      let(:input1) { "Woodrow Hill" }
      let(:input2) { "Woody Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Zebedee' and 'Zeb'" do
      let(:input1) { "Zebedee Hill" }
      let(:input2) { "Zeb Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end
  end

  describe "Matching preferred names shared by several first names" do
    context "with 'Pat' and 'Patricia'" do
      let(:input1) { "Pat Doyle" }
      let(:input2) { "Patricia Doyle" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Pat' and 'Patrick'" do
      let(:input1) { "Pat Doyle" }
      let(:input2) { "Patrick Doyle" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Pat' and 'Patty'" do
      let(:input1) { "Pat Doyle" }
      let(:input2) { "Patty Doyle" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Adrienne' and 'Addie'" do
      let(:input1) { "Adrienne Hill" }
      let(:input2) { "Addie Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Alex' and 'Alexandria'" do
      let(:input1) { "Alex Hill" }
      let(:input2) { "Alexandria Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Alexis' and 'Lexi'" do
      let(:input1) { "Alexis Hill" }
      let(:input2) { "Lexi Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Angelica' and 'Angie'" do
      let(:input1) { "Angelica Hill" }
      let(:input2) { "Angie Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Cam' and 'Campbell'" do
      let(:input1) { "Cam Hill" }
      let(:input2) { "Campbell Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Don' and 'Donovan'" do
      let(:input1) { "Don Hill" }
      let(:input2) { "Donovan Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Ed' and 'Eduardo'" do
      let(:input1) { "Ed Hill" }
      let(:input2) { "Eduardo Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Eddy' and 'Ed'" do
      let(:input1) { "Eddy Hill" }
      let(:input2) { "Ed Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Elbert' and 'Bert'" do
      let(:input1) { "Elbert Hill" }
      let(:input2) { "Bert Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Alexandra (Alex)' and 'Sandra (Sandy)'" do
      let(:input1) { "Alexandra (Alex) Hill" }
      let(:input2) { "Sandra (Sandy) Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Harry' and 'Harrison'" do
      let(:input1) { "Harry Hill" }
      let(:input2) { "Harrison Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Jefferson' and 'Jeff'" do
      let(:input1) { "Jefferson Hill" }
      let(:input2) { "Jeff Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Kristoffer' and 'Kris'" do
      let(:input1) { "Kristoffer Hill" }
      let(:input2) { "Kris Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Les' and 'Lester'" do
      let(:input1) { "Les Hill" }
      let(:input2) { "Lester Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Marge' and 'Margery'" do
      let(:input1) { "Marge Hill" }
      let(:input2) { "Margery Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Margie' and 'Margery'" do
      let(:input1) { "Margie Hill" }
      let(:input2) { "Margery Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Max' and 'Maximillian'" do
      let(:input1) { "Max Hill" }
      let(:input2) { "Maximillian Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Melissa' and 'Mel'" do
      let(:input1) { "Melissa Hill" }
      let(:input2) { "Mel Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Sal' and 'Salvador'" do
      let(:input1) { "Sal Hill" }
      let(:input2) { "Salvador Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Sally' and 'Sal'" do
      let(:input1) { "Sally Hill" }
      let(:input2) { "Sal Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Valentina' and 'Val'" do
      let(:input1) { "Valentina Hill" }
      let(:input2) { "Val Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Vic' and 'Vickie'" do
      let(:input1) { "Vic Hill" }
      let(:input2) { "Vickie Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Vicky' and 'Vic'" do
      let(:input1) { "Vicky Hill" }
      let(:input2) { "Vic Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Wallace' and 'Wally'" do
      let(:input1) { "Wallace Hill" }
      let(:input2) { "Wally Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Win' and 'Winfield'" do
      let(:input1) { "Win Hill" }
      let(:input2) { "Winfield Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Zach' and 'Zachariah'" do
      let(:input1) { "Zach Hill" }
      let(:input2) { "Zachariah Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Mel' and 'Melvin'" do
      let(:input1) { "Mel Hill" }
      let(:input2) { "Melvin Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Vic' and 'Victor'" do
      let(:input1) { "Vic Hill" }
      let(:input2) { "Victor Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end
  end

  describe "Matching preferred names that are also names of their own" do
    context "with 'Alexandria' and 'Alexandra'" do
      let(:input1) { "Alexandria Hill" }
      let(:input2) { "Alexandra Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Ari' and 'Ariadne'" do
      let(:input1) { "Ari Hill" }
      let(:input2) { "Ariadne Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Gail' and 'Abigail'" do
      let(:input1) { "Gail Hill" }
      let(:input2) { "Abigail Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Gail' and 'Abby'" do
      let(:input1) { "Gail Hill" }
      let(:input2) { "Abby Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Greta' and 'Margaret'" do
      let(:input1) { "Greta Hill" }
      let(:input2) { "Margaret Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Greta' and 'Peggy'" do
      let(:input1) { "Greta Hill" }
      let(:input2) { "Peggy Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Jamie' and 'James'" do
      let(:input1) { "Jamie Hill" }
      let(:input2) { "James Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Jamie' and 'Jimmy'" do
      let(:input1) { "Jamie Hill" }
      let(:input2) { "Jimmy Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Kay' and 'Katherine'" do
      let(:input1) { "Kay Hill" }
      let(:input2) { "Katherine Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Leo' and 'Leonard'" do
      let(:input1) { "Leo Hill" }
      let(:input2) { "Leonard Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Liam' and 'William'" do
      let(:input1) { "Liam Hill" }
      let(:input2) { "William Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Liam' and 'Bill'" do
      let(:input1) { "Liam Hill" }
      let(:input2) { "Bill Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Lucy' and 'Lucille'" do
      let(:input1) { "Lucy Hill" }
      let(:input2) { "Lucille Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Lynn' and 'Carolyn'" do
      let(:input1) { "Lynn Hill" }
      let(:input2) { "Carolyn Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Rose' and 'Rosemary'" do
      let(:input1) { "Rose Hill" }
      let(:input2) { "Rosemary Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Alexa' and 'Alexandra'" do
      let(:input1) { "Alexa Hill" }
      let(:input2) { "Alexandra Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Celia' and 'Cecilia'" do
      let(:input1) { "Celia Hill" }
      let(:input2) { "Cecilia Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Dora' and 'Theodora'" do
      let(:input1) { "Dora Hill" }
      let(:input2) { "Theodora Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Dora' and 'Thea'" do
      let(:input1) { "Dora Hill" }
      let(:input2) { "Thea Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Drew' and 'Andrew'" do
      let(:input1) { "Drew Hill" }
      let(:input2) { "Andrew Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Drew' and 'Andy'" do
      let(:input1) { "Drew Hill" }
      let(:input2) { "Andy Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Eliza' and 'Elizabeth'" do
      let(:input1) { "Eliza Hill" }
      let(:input2) { "Elizabeth Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Elsie' and 'Elizabeth'" do
      let(:input1) { "Elsie Hill" }
      let(:input2) { "Elizabeth Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Elsie' and 'Betty'" do
      let(:input1) { "Elsie Hill" }
      let(:input2) { "Betty Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Gina' and 'Regina'" do
      let(:input1) { "Gina Hill" }
      let(:input2) { "Regina Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Jon' and 'John'" do
      let(:input1) { "Jon Hill" }
      let(:input2) { "John Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Jon' and 'Jack'" do
      let(:input1) { "Jon Hill" }
      let(:input2) { "Jack Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Jon' and 'Jonny'" do
      let(:input1) { "Jon Hill" }
      let(:input2) { "Jonny Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Kim' and 'Kimberley'" do
      let(:input1) { "Kim Hill" }
      let(:input2) { "Kimberley Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Mina' and 'Wilhelmina'" do
      let(:input1) { "Mina Hill" }
      let(:input2) { "Wilhelmina Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Mina' and 'Willa'" do
      let(:input1) { "Mina Hill" }
      let(:input2) { "Willa Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Rae' and 'Rachel'" do
      let(:input1) { "Rae Hill" }
      let(:input2) { "Rachel Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Ginger' and 'Virginia'" do
      let(:input1) { "Ginger Hill" }
      let(:input2) { "Virginia Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Helen' and 'Helene'" do
      let(:input1) { "Helen Hill" }
      let(:input2) { "Helene Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Jaclyn' and 'Jacqueline'" do
      let(:input1) { "Jaclyn Hill" }
      let(:input2) { "Jacqueline Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Jules' and 'Julian'" do
      let(:input1) { "Jules Hill" }
      let(:input2) { "Julian Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Shari' and 'Sharon'" do
      let(:input1) { "Shari Hill" }
      let(:input2) { "Sharon Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Shelly' and 'Michelle'" do
      let(:input1) { "Shelly Hill" }
      let(:input2) { "Michelle Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Tessa' and 'Theresa'" do
      let(:input1) { "Tessa Hill" }
      let(:input2) { "Theresa Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end
  end

  describe "Matching the most common first name for a shared preferred name" do
    context "with 'Jeff' and 'Jeffrey'" do
      let(:input1) { "Jeff Hill" }
      let(:input2) { "Jeffrey Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Zach' and 'Zachary'" do
      let(:input1) { "Zach Hill" }
      let(:input2) { "Zachary Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Angie' and 'Angela'" do
      let(:input1) { "Angie Hill" }
      let(:input2) { "Angela Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Don' and 'Donald'" do
      let(:input1) { "Don Hill" }
      let(:input2) { "Donald Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Les' and 'Leslie'" do
      let(:input1) { "Les Hill" }
      let(:input2) { "Leslie Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Marge' and 'Margaret'" do
      let(:input1) { "Marge Hill" }
      let(:input2) { "Margaret Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Margie' and 'Margaret'" do
      let(:input1) { "Margie Hill" }
      let(:input2) { "Margaret Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Val' and 'Valerie'" do
      let(:input1) { "Val Hill" }
      let(:input2) { "Valerie Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Wally' and 'Walter'" do
      let(:input1) { "Wally Hill" }
      let(:input2) { "Walter Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Win' and 'Winston'" do
      let(:input1) { "Win Hill" }
      let(:input2) { "Winston Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Cam' and 'Cameron'" do
      let(:input1) { "Cam Hill" }
      let(:input2) { "Cameron Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Lexi' and 'Alexandra'" do
      let(:input1) { "Lexi Hill" }
      let(:input2) { "Alexandra Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Addie' and 'Adelaide'" do
      let(:input1) { "Addie Hill" }
      let(:input2) { "Adelaide Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "with 'Jon' and 'Jonathan'" do
      let(:input1) { "Jon Hill" }
      let(:input2) { "Jonathan Hill" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end
  end

  describe "Matching two different preferred names for the same first name" do
    context "with 'Bob' and 'Rob'" do
      let(:input1) { "Bob Hill" }
      let(:input2) { "Rob Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Bill' and 'Billy'" do
      let(:input1) { "Bill Hill" }
      let(:input2) { "Billy Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Betty' and 'Liz'" do
      let(:input1) { "Betty Hill" }
      let(:input2) { "Liz Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Dolly' and 'Dot'" do
      let(:input1) { "Dolly Hill" }
      let(:input2) { "Dot Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Jen' and 'Jenni'" do
      let(:input1) { "Jen Hill" }
      let(:input2) { "Jenni Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Patty' and 'Tricia'" do
      let(:input1) { "Patty Hill" }
      let(:input2) { "Tricia Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Peggy' and 'Meg'" do
      let(:input1) { "Peggy Hill" }
      let(:input2) { "Meg Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Ron' and 'Ronny'" do
      let(:input1) { "Ron Hill" }
      let(:input2) { "Ronny Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Tess' and 'Tessie'" do
      let(:input1) { "Tess Hill" }
      let(:input2) { "Tessie Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Tish' and 'Tisha'" do
      let(:input1) { "Tish Hill" }
      let(:input2) { "Tisha Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Tori' and 'Vicky'" do
      let(:input1) { "Tori Hill" }
      let(:input2) { "Vicky Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "with 'Trish' and 'Trisha'" do
      let(:input1) { "Trish Hill" }
      let(:input2) { "Trisha Hill" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end
  end

  describe "Matching a preferred name written in the name" do
    context "when the other name uses it as the first name and the first names are related" do
      let(:input1) { "Robert \"Bob\" Jones" }
      let(:input2) { "Bob Jones" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "when the other name uses it as the first name and the first names are unrelated" do
      let(:input1) { "Elizabeth \"Zuzu\" Jones" }
      let(:input2) { "Zuzu Jones" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "when an ambiguous first name and a full first name have the same related preferred name" do
      let(:input1) { "Chris \"Topher\" Jones" }
      let(:input2) { "Christopher \"Topher\" Jones" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "when an ambiguous first name and a full first name have the same unrelated preferred name" do
      let(:input1) { "Ed \"Skip\" Jones" }
      let(:input2) { "Edward \"Skip\" Jones" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "when one name has it in parentheses and the other in quotes" do
      let(:input1) { "Mary \"John\" Smith" }
      let(:input2) { "John (Mary) Smith" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "when both names use it and the first names are related" do
      let(:input1) { "Robert \"Bobcat\" Jones" }
      let(:input2) { "Rob \"Bobcat\" Jones" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "when both names use it and the first names are unrelated" do
      let(:input1) { "Daniel \"DJ\" Lee" }
      let(:input2) { "Derek \"DJ\" Lee" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "when both preferred names are only punctuation" do
      let(:name1) { Nomenclator::PersonName.new(first_name: "John", preferred_name: "-", last_name: "Smith") }
      let(:name2) { Nomenclator::PersonName.new(first_name: "Mary", preferred_name: "-", last_name: "Smith") }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the other name has another first name" do
      let(:input1) { "Elizabeth \"Zuzu\" Jones" }
      let(:input2) { "Mary Jones" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when both names only have '(d)' in parentheses" do
      let(:input1) { "John (d) Smith" }
      let(:input2) { "Mary (d) Smith" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the same preferred name is only related to one of the first names" do
      let(:input1) { "Pat \"Paddy\" Smith" }
      let(:input2) { "Patricia \"Paddy\" Smith" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "when the first names are only related through a name that is often used on its own" do
      let(:input1) { "Lynn \"Carrie\" Smith" }
      let(:input2) { "Carolyn \"Carrie\" Smith" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "when it is in parentheses and unrelated to the first name" do
      let(:input1) { "John Smith (Mary)" }
      let(:input2) { "Mary Smith" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "when the second name has it in parentheses and it is unrelated to the first name" do
      let(:input1) { "Mary Smith" }
      let(:input2) { "John Smith (Mary)" }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "when it is in parentheses and related to the first name" do
      let(:input1) { "Patricia (Pat) Smith" }
      let(:input2) { "Pat Smith" }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "when it is in parentheses in the :last_name field" do
      let(:name1) { Nomenclator.parse_fields(first_name: "John", last_name: "Smith (Mary)") }
      let(:name2) { Nomenclator.parse_fields(first_name: "Mary", last_name: "Smith") }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "when it is in the :preferred_name field and related to the first name" do
      let(:name1) { Nomenclator.parse_fields(first_name: "Robert", preferred_name: "Bob", last_name: "Smith") }
      let(:name2) { Nomenclator.parse_fields(first_name: "Bob", last_name: "Smith") }

      it "is 'likely' because of 'preferred_name'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:preferred_name])
      end
    end

    context "when it is in the :preferred_name field and unrelated to the first name" do
      let(:name1) { Nomenclator.parse_fields(first_name: "John", preferred_name: "Buddy", last_name: "Smith") }
      let(:name2) { Nomenclator.parse_fields(first_name: "Buddy", last_name: "Smith") }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "when a name with it in parentheses is rebuilt from its parts" do
      let(:name1) { Nomenclator.parse_fields(Nomenclator.parse_fields(first_name: "JOHN (MARY)", last_name: "SMITH").to_h) }
      let(:name2) { Nomenclator.parse_fields(first_name: "MARY", last_name: "SMITH") }

      it "is still 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end

    context "when both names have the note '(TWIN)'" do
      let(:name1) { Nomenclator.parse_fields(first_name: "CHRIS (TWIN)", last_name: "SMITH") }
      let(:name2) { Nomenclator.parse_fields(first_name: "CHRISTINA (TWIN)", last_name: "SMITH") }

      it "is 'possible' because of 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:ambiguous_preferred_name])
      end
    end
  end

  describe "Matching spelling variants" do
    context "with 'Catherine' and 'Katherine'" do
      let(:input1) { "Catherine Lee" }
      let(:input2) { "Katherine Lee" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Abby' and 'Abbey'" do
      let(:input1) { "Abby Hill" }
      let(:input2) { "Abbey Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Ashly' and 'Ashley'" do
      let(:input1) { "Ashly Hill" }
      let(:input2) { "Ashley Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Carol' and 'Carole'" do
      let(:input1) { "Carol Hill" }
      let(:input2) { "Carole Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Dian' and 'Diane'" do
      let(:input1) { "Dian Hill" }
      let(:input2) { "Diane Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Dona' and 'Donna'" do
      let(:input1) { "Dona Hill" }
      let(:input2) { "Donna Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Dotty' and 'Dottie'" do
      let(:input1) { "Dotty Hill" }
      let(:input2) { "Dottie Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Eddy' and 'Eddie'" do
      let(:input1) { "Eddy Hill" }
      let(:input2) { "Eddie Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Garret' and 'Garrett'" do
      let(:input1) { "Garret Hill" }
      let(:input2) { "Garrett Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Garry' and 'Gary'" do
      let(:input1) { "Garry Hill" }
      let(:input2) { "Gary Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Hilary' and 'Hillary'" do
      let(:input1) { "Hilary Hill" }
      let(:input2) { "Hillary Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Jennie' and 'Jenni'" do
      let(:input1) { "Jennie Hill" }
      let(:input2) { "Jenni Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Johnathon' and 'Jonathan'" do
      let(:input1) { "Johnathon Hill" }
      let(:input2) { "Jonathan Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Judi' and 'Judie'" do
      let(:input1) { "Judi Hill" }
      let(:input2) { "Judie Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Judie' and 'Judy'" do
      let(:input1) { "Judie Hill" }
      let(:input2) { "Judy Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Kaye' and 'Kay'" do
      let(:input1) { "Kaye Hill" }
      let(:input2) { "Kay Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Kelley' and 'Kelly'" do
      let(:input1) { "Kelley Hill" }
      let(:input2) { "Kelly Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Kelli' and 'Kelly'" do
      let(:input1) { "Kelli Hill" }
      let(:input2) { "Kelly Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Kimberley' and 'Kimberly'" do
      let(:input1) { "Kimberley Hill" }
      let(:input2) { "Kimberly Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'May' and 'Mae'" do
      let(:input1) { "May Hill" }
      let(:input2) { "Mae Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Mollie' and 'Molly'" do
      let(:input1) { "Mollie Hill" }
      let(:input2) { "Molly Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Neil' and 'Niel'" do
      let(:input1) { "Neil Hill" }
      let(:input2) { "Niel Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Rodger' and 'Roger'" do
      let(:input1) { "Rodger Hill" }
      let(:input2) { "Roger Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Savanna' and 'Savannah'" do
      let(:input1) { "Savanna Hill" }
      let(:input2) { "Savannah Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Shelley' and 'Shelly'" do
      let(:input1) { "Shelley Hill" }
      let(:input2) { "Shelly Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Staci' and 'Stacey'" do
      let(:input1) { "Staci Hill" }
      let(:input2) { "Stacey Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Stephani' and 'Stephanie'" do
      let(:input1) { "Stephani Hill" }
      let(:input2) { "Stephanie Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Teri' and 'Terri'" do
      let(:input1) { "Teri Hill" }
      let(:input2) { "Terri Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Tori' and 'Tory'" do
      let(:input1) { "Tori Hill" }
      let(:input2) { "Tory Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Tracie' and 'Tracy'" do
      let(:input1) { "Tracie Hill" }
      let(:input2) { "Tracy Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Tracy' and 'Traci'" do
      let(:input1) { "Tracy Hill" }
      let(:input2) { "Traci Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Tricia' and 'Trisha'" do
      let(:input1) { "Tricia Hill" }
      let(:input2) { "Trisha Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Vicki' and 'Vickie'" do
      let(:input1) { "Vicki Hill" }
      let(:input2) { "Vickie Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Vickie' and 'Vicky'" do
      let(:input1) { "Vickie Hill" }
      let(:input2) { "Vicky Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Cathy' and 'Kathy'" do
      let(:input1) { "Cathy Hill" }
      let(:input2) { "Kathy Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Debbie' and 'Debby'" do
      let(:input1) { "Debbie Hill" }
      let(:input2) { "Debby Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Geoff' and 'Jeff'" do
      let(:input1) { "Geoff Hill" }
      let(:input2) { "Jeff Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Jacqueline' and 'Jacquelyn'" do
      let(:input1) { "Jacqueline Hill" }
      let(:input2) { "Jacquelyn Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Jenny' and 'Jennie'" do
      let(:input1) { "Jenny Hill" }
      let(:input2) { "Jennie Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Thom' and 'Tom'" do
      let(:input1) { "Thom Hill" }
      let(:input2) { "Tom Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end

    context "with 'Zach' and 'Zack'" do
      let(:input1) { "Zach Hill" }
      let(:input2) { "Zack Hill" }

      it "is 'likely' because of 'spelling_variant'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:spelling_variant])
      end
    end
  end

  describe "Keeping similar first names apart" do
    context "with 'Daniel' and 'Danielle'" do
      let(:input1) { "Daniel Lee" }
      let(:input2) { "Danielle Lee" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with 'Eric' and 'Erica'" do
      let(:input1) { "Eric Lee" }
      let(:input2) { "Erica Lee" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with 'Maria' and 'Mario'" do
      let(:input1) { "Maria Garcia" }
      let(:input2) { "Mario Garcia" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with 'Cara' and 'Kara'" do
      let(:input1) { "Cara Hill" }
      let(:input2) { "Kara Hill" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with 'Luc' and 'Luke'" do
      let(:input1) { "Luc Hill" }
      let(:input2) { "Luke Hill" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with 'Marian' and 'Marion'" do
      let(:input1) { "Marian Hill" }
      let(:input2) { "Marion Hill" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with Hindi names that differ only in a vowel sign" do
      let(:input1) { "सीता शर्मा" }
      let(:input2) { "सूता शर्मा" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when five words are joined in the other first name" do
      let(:input1) { "Anna Marie Jo Lee Sue Smith" }
      let(:input2) { "Annamariejoleesue Smith" }

      it "is 'none' because of 'first_name_conflict' and 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[first_name_conflict middle_name_missing])
      end
    end
  end

  describe "Keeping names that were once short forms apart" do
    context "with 'Lisa' and 'Elizabeth'" do
      let(:input1) { "Lisa Hill" }
      let(:input2) { "Elizabeth Hill" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with 'Nancy' and 'Anne'" do
      let(:input1) { "Nancy Hill" }
      let(:input2) { "Anne Hill" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with 'Nora' and 'Eleanor'" do
      let(:input1) { "Nora Hill" }
      let(:input2) { "Eleanor Hill" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with 'Ella' and 'Eleanor'" do
      let(:input1) { "Ella Hill" }
      let(:input2) { "Eleanor Hill" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with 'Anna' and 'Annabelle'" do
      let(:input1) { "Anna Hill" }
      let(:input2) { "Annabelle Hill" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with 'Lily' and 'Lillian'" do
      let(:input1) { "Lily Hill" }
      let(:input2) { "Lillian Hill" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with 'Joy' and 'Joyce'" do
      let(:input1) { "Joy Hill" }
      let(:input2) { "Joyce Hill" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with 'Neil' and 'Cornelius'" do
      let(:input1) { "Neil Hill" }
      let(:input2) { "Cornelius Hill" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "with 'Clancy' and 'Clarence'" do
      let(:input1) { "Clancy Hill" }
      let(:input2) { "Clarence Hill" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end
  end

  ##############################################################################
  ## Middle names
  ##############################################################################

  describe "Comparing middle names" do
    context "when only one name has a middle initial" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John Smith" }

      it "is 'likely' because of 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:middle_name_missing])
      end
    end

    context "when an initial agrees with a middle name" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John Andrew Smith" }

      it "is 'likely' because of 'middle_initial'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:middle_initial])
      end
    end

    context "when a middle initial is a letter that becomes two ASCII letters" do
      let(:input1) { "John Æ. Smith" }
      let(:input2) { "John Ægir Smith" }

      it "is 'likely' because of 'middle_initial'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:middle_initial])
      end
    end

    context "when one name has fewer middle names" do
      let(:input1) { "Mary Ann Smith" }
      let(:input2) { "Mary Ann Louise Smith" }

      it "is 'likely' because of 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:middle_name_missing])
      end
    end

    context "when one name leaves out the first middle name" do
      let(:input1) { "Mary Louise Smith" }
      let(:input2) { "Mary Ann Louise Smith" }

      it "is 'likely' because of 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:middle_name_missing])
      end
    end

    context "when a middle name only agrees with the second of two initials" do
      let(:input1) { "John A. B. Smith" }
      let(:input2) { "John Brian Smith" }

      it "is 'possible' because of 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:middle_name_conflict])
      end
    end

    context "when the second name has the two initials" do
      let(:input1) { "John Brian Smith" }
      let(:input2) { "John A. B. Smith" }

      it "is 'possible' because of 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:middle_name_conflict])
      end
    end

    context "when a middle name agrees with the first of two initials" do
      let(:input1) { "John A. B. Smith" }
      let(:input2) { "John Andrew Smith" }

      it "is 'likely' because of 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:middle_name_missing])
      end
    end

    context "when a middle initial agrees with the second of two initials" do
      let(:input1) { "John A. B. Smith" }
      let(:input2) { "John B. Smith" }

      it "is 'likely' because of 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:middle_name_missing])
      end
    end

    context "when a middle name agrees with a middle name after an initial" do
      let(:input1) { "John A. Brian Smith" }
      let(:input2) { "John Brian Smith" }

      it "is 'likely' because of 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:middle_name_missing])
      end
    end

    context "when three words are joined in the other first name" do
      let(:input1) { "Mary Jo Ann Smith" }
      let(:input2) { "Maryjoann Smith" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when a joined first name has an extra middle initial" do
      let(:input1) { "Maryann Smith" }
      let(:input2) { "Mary Ann B. Smith" }

      it "is 'likely' because of 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:middle_name_missing])
      end
    end

    context "when a middle name is a spelling variant" do
      let(:input1) { "John Steven Smith" }
      let(:input2) { "John Stephen Smith" }

      it "is 'likely' because of 'middle_initial'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:middle_initial])
      end
    end

    context "when the middle initials differ" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John B. Smith" }

      it "is 'possible' because of 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:middle_name_conflict])
      end
    end

    context "when the middle names differ" do
      let(:input1) { "John Andrew Smith" }
      let(:input2) { "John Alan Smith" }

      it "is 'possible' because of 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:middle_name_conflict])
      end
    end

    context "when the middle names are in another order" do
      let(:input1) { "Mary Ann Louise Smith" }
      let(:input2) { "Mary Louise Ann Smith" }

      it "is 'possible' because of 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:middle_name_conflict])
      end
    end

    context "when a first initial agrees and the middle initials differ" do
      let(:input1) { "J. A. Smith" }
      let(:input2) { "John B. Smith" }

      it "is 'none' because of 'first_initial' and 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[first_initial middle_name_conflict])
      end
    end

    context "when only the first of two middle names is an initial" do
      let(:input1) { "Kate J. B. Smith" }
      let(:input2) { "Kate Jane B. Smith" }

      it "is 'likely' because of 'middle_initial'" do
        expect(comparison).to have_attributes(level: :likely, reasons: [:middle_initial])
      end
    end
  end

  ##############################################################################
  ## Last names
  ##############################################################################

  describe "Comparing last names" do
    context "when one is the second half of a double last name" do
      let(:input1) { "Mary Smith-Jones" }
      let(:input2) { "Mary Jones" }

      it "is 'possible' because of 'partial_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:partial_last_name])
      end
    end

    context "when one is the first half of a double last name" do
      let(:input1) { "Mary Smith-Jones" }
      let(:input2) { "Mary Smith" }

      it "is 'possible' because of 'partial_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:partial_last_name])
      end
    end

    context "when only one has particles" do
      let(:input1) { "Maria de la Cruz" }
      let(:input2) { "Maria Cruz" }

      it "is 'possible' because of 'partial_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:partial_last_name])
      end
    end

    context "when one is also a particle and is half of a double last name" do
      let(:input1) { "Mary Do" }
      let(:input2) { "Mary Do-Smith" }

      it "is 'possible' because of 'partial_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:partial_last_name])
      end
    end

    context "when one is also a particle and the other does not include it" do
      let(:input1) { "Mary Do" }
      let(:input2) { "Mary Le-Smith" }

      it "is 'none' because of 'last_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:last_name_conflict])
      end
    end

    context "when double last names share one half" do
      let(:input1) { "Mary Smith-Jones" }
      let(:input2) { "Mary Smith-Brown" }

      it "is 'none' because of 'last_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:last_name_conflict])
      end
    end

    context "when they share only a particle" do
      let(:input1) { "Maria de la Cruz" }
      let(:input2) { "Maria de la Vega" }

      it "is 'none' because of 'last_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:last_name_conflict])
      end
    end

    context "when they differ" do
      let(:input1) { "John Smith" }
      let(:input2) { "John Jones" }

      it "is 'none' because of 'last_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:last_name_conflict])
      end
    end

    context "when a word is repeated" do
      let(:input1) { "Smith Smith, Ann" }
      let(:input2) { "Smith Jones, Ann" }

      it "is 'possible' because of 'partial_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:partial_last_name])
      end
    end

    context "when one has particles and the other is a double last name" do
      let(:input1) { "Maria de la Cruz" }
      let(:input2) { "Cruz-Lopez, Maria" }

      it "is 'possible' because of 'partial_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:partial_last_name])
      end
    end
  end

  describe "Matching similar last names" do
    context "with a different letter" do
      let(:input1) { "John Smith" }
      let(:input2) { "John Smyth" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "with a different vowel in a longer name" do
      let(:input1) { "Michael Johnson" }
      let(:input2) { "Michael Johnsen" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "with a missing letter" do
      let(:input1) { "Ann Okafor" }
      let(:input2) { "Ann Okafr" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "with an extra letter" do
      let(:input1) { "Ann Browne" }
      let(:input2) { "Ann Brown" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "with two letters swapped" do
      let(:input1) { "Ann Patel" }
      let(:input2) { "Ann Patle" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "with a preferred name" do
      let(:input1) { "Bob Smith" }
      let(:input2) { "Robert Smyth" }

      it "is 'possible' because of 'similar_last_name' and 'preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: %i[similar_last_name preferred_name])
      end
    end

    context "when one half of a double last name is misspelled" do
      let(:input1) { "Mary Smith-Jones" }
      let(:input2) { "Mary Smyth-Jones" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "when a last name with particles is misspelled" do
      let(:input1) { "Maria de la Fuente" }
      let(:input2) { "Maria de la Fuante" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "when double last names share one half and the others are not similar" do
      let(:input1) { "García López, Ana" }
      let(:input2) { "García Gómez, Ana" }

      it "is 'none' because of 'last_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:last_name_conflict])
      end
    end

    context "when a last name of three letters has an extra letter" do
      let(:input1) { "Ann Kim" }
      let(:input2) { "Ann Kimm" }

      it "is 'none' because of 'last_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:last_name_conflict])
      end
    end

    context "when last names are only slightly similar" do
      let(:input1) { "Ann Jones" }
      let(:input2) { "Ann James" }

      it "is 'none' because of 'last_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:last_name_conflict])
      end
    end

    context "when one first name is an initial" do
      let(:input1) { "J. Smith" }
      let(:input2) { "John Smyth" }

      it "is 'none' because of 'similar_last_name' and 'first_initial'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[similar_last_name first_initial])
      end
    end

    context "when both first names are the same initial" do
      let(:input1) { "J. Smith" }
      let(:input2) { "J. Smyth" }

      it "is 'none' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:similar_last_name])
      end
    end

    context "when the first names share an ambiguous preferred name" do
      let(:input1) { "Pat Smith" }
      let(:input2) { "Patricia Smyth" }

      it "is 'none' because of 'similar_last_name' and 'ambiguous_preferred_name'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[similar_last_name ambiguous_preferred_name])
      end
    end

    context "when the middle initials differ" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John B. Smyth" }

      it "is 'none' because of 'similar_last_name' and 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[similar_last_name middle_name_conflict])
      end
    end

    context "when only one name has a middle initial" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John Smyth" }

      it "is 'possible' because of 'similar_last_name' and 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :possible, reasons: %i[similar_last_name middle_name_missing])
      end
    end

    context "when only one name has a suffix" do
      let(:input1) { "John Smith Jr." }
      let(:input2) { "John Smyth" }

      it "is 'none' because of 'similar_last_name' and 'name_suffix_missing'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[similar_last_name name_suffix_missing])
      end
    end

    context "when one title is for a man and the other is for a woman" do
      let(:input1) { "Mr. Pat Smith" }
      let(:input2) { "Mrs. Pat Smyth" }

      it "is 'none' because of 'similar_last_name' and 'title_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[similar_last_name title_conflict])
      end
    end

    context "when the first names differ" do
      let(:input1) { "John Smith" }
      let(:input2) { "Mary Smyth" }

      it "is 'none' because of 'similar_last_name' and 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[similar_last_name first_name_conflict])
      end
    end

    context "with four letters" do
      let(:input1) { "Ann Ross" }
      let(:input2) { "Ann Rose" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "when last names are exactly at the minimum similarity" do
      let(:input1) { "Ann Willy" }
      let(:input2) { "Ann Wally" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "when last names are just below the minimum similarity" do
      let(:input1) { "Ann Stewart" }
      let(:input2) { "Ann Stuart" }

      it "is 'none' because of 'last_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:last_name_conflict])
      end
    end

    context "when only one half of a double last name is similar to a single one" do
      let(:input1) { "Ann Smyth" }
      let(:input2) { "Ann Smith-Jones" }

      it "is 'none' because of 'last_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:last_name_conflict])
      end
    end

    context "when only one double last name is joined by 'y'" do
      let(:input1) { "Garcia y Martinez, Ann" }
      let(:input2) { "Garcia Martines, Ann" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end
  end

  ##############################################################################
  ## Truncated names
  ##############################################################################

  describe "Matching truncated last names" do
    context "with one letter missing" do
      let(:input1) { "John Featherstonehaug" }
      let(:input2) { "John Featherstonehaugh" }

      it "is 'possible' because of 'truncated_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:truncated_last_name])
      end
    end

    context "with two letters missing" do
      let(:input1) { "John Montgome" }
      let(:input2) { "John Montgomery" }

      it "is 'possible' because of 'truncated_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:truncated_last_name])
      end
    end

    context "with three letters missing" do
      let(:input1) { "John Featherstoneha" }
      let(:input2) { "John Featherstonehaugh" }

      it "is 'possible' because of 'truncated_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:truncated_last_name])
      end
    end

    context "with four letters missing" do
      let(:input1) { "John Featherstoneh" }
      let(:input2) { "John Featherstonehaugh" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "when the second half of a double last name is truncated" do
      let(:input1) { "Mary Smith-Jo" }
      let(:input2) { "Mary Smith-Jones" }

      it "is 'possible' because of 'truncated_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:truncated_last_name])
      end
    end

    context "when only one letter is left of the second half of a double last name" do
      let(:input1) { "Mary Smith-L" }
      let(:input2) { "Mary Smith-Lee" }

      it "is 'none' because of 'last_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:last_name_conflict])
      end
    end

    context "when four letters are missing from the second half of a double last name" do
      let(:input1) { "Mary Smith-Jo" }
      let(:input2) { "Mary Smith-Jordan" }

      it "is 'none' because of 'last_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:last_name_conflict])
      end
    end

    context "when the first halves of double last names differ" do
      let(:input1) { "Mary Brown-Jo" }
      let(:input2) { "Mary Smith-Jones" }

      it "is 'none' because of 'last_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:last_name_conflict])
      end
    end

    context "when a last name after a particle is too short" do
      let(:input1) { "Ana de la Cru" }
      let(:input2) { "Ana de la Cruz" }

      it "is 'none' because of 'last_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:last_name_conflict])
      end
    end

    context "when a short last name is the start of another one" do
      let(:input1) { "John Smith" }
      let(:input2) { "John Smithson" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "when two letters are missing and only six are left" do
      let(:input1) { "Jose Martin" }
      let(:input2) { "Jose Martinez" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "with a preferred name" do
      let(:input1) { "Bob Montgome" }
      let(:input2) { "Robert Montgomery" }

      it "is 'possible' because of 'truncated_last_name' and 'preferred_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: %i[truncated_last_name preferred_name])
      end
    end

    context "when one first name is an initial" do
      let(:input1) { "J. Montgome" }
      let(:input2) { "John Montgomery" }

      it "is 'none' because of 'truncated_last_name' and 'first_initial'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[truncated_last_name first_initial])
      end
    end

    context "when the middle initials differ" do
      let(:input1) { "John A. Montgome" }
      let(:input2) { "John B. Montgomery" }

      it "is 'none' because of 'truncated_last_name' and 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[truncated_last_name middle_name_conflict])
      end
    end

    context "when one letter is missing and six are left" do
      let(:input1) { "Ann Johnso" }
      let(:input2) { "Ann Johnson" }

      it "is 'possible' because of 'truncated_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:truncated_last_name])
      end
    end

    context "when one letter is missing and five are left" do
      let(:input1) { "Ann Harri" }
      let(:input2) { "Ann Harris" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "when three letters are missing and ten are left" do
      let(:input1) { "Ann Hollingswo" }
      let(:input2) { "Ann Hollingsworth" }

      it "is 'possible' because of 'truncated_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:truncated_last_name])
      end
    end

    context "when three letters are missing and nine are left" do
      let(:input1) { "Ann Featherst" }
      let(:input2) { "Ann Featherstone" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "when a shorter last name is not the start of the longer one" do
      let(:input1) { "Ann Hernande" }
      let(:input2) { "Ann Fernandez" }

      it "is 'possible' because of 'similar_last_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:similar_last_name])
      end
    end

    context "when the second half of a double last name is not the start of the other" do
      let(:input1) { "Ann Smith-Bo" }
      let(:input2) { "Ann Smith-Jones" }

      it "is 'none' because of 'last_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:last_name_conflict])
      end
    end
  end

  describe "Matching truncated first names" do
    context "with one letter missing" do
      let(:input1) { "Elizabet Smith" }
      let(:input2) { "Elizabeth Smith" }

      it "is 'possible' because of 'truncated_first_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:truncated_first_name])
      end
    end

    context "with a complete name that is not listed" do
      let(:input1) { "Christophe Smith" }
      let(:input2) { "Christopher Smith" }

      it "is 'possible' because of 'truncated_first_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:truncated_first_name])
      end
    end

    context "with fewer than six letters left" do
      let(:input1) { "Danie Smith" }
      let(:input2) { "Daniel Smith" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the shorter name is 'Daniel'" do
      let(:input1) { "Daniel Smith" }
      let(:input2) { "Danielle Smith" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the shorter name is 'Christian'" do
      let(:input1) { "Christian Smith" }
      let(:input2) { "Christiana Smith" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the shorter name is 'Gabriel'" do
      let(:input1) { "Gabriel Smith" }
      let(:input2) { "Gabriela Smith" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the shorter name is 'Eric'" do
      let(:input1) { "Eric Smith" }
      let(:input2) { "Erica Smith" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the shorter name is only in the list of complete first names" do
      let(:input1) { "Valentin Smith" }
      let(:input2) { "Valentina Smith" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the last name is truncated too" do
      let(:input1) { "Elizabet Montgome" }
      let(:input2) { "Elizabeth Montgomery" }

      it "is 'none' because of 'truncated_last_name' and 'truncated_first_name'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[truncated_last_name truncated_first_name])
      end
    end

    context "when the last names are similar" do
      let(:input1) { "Elizabet Smith" }
      let(:input2) { "Elizabeth Smyth" }

      it "is 'none' because of 'similar_last_name' and 'truncated_first_name'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[similar_last_name truncated_first_name])
      end
    end

    context "when only one name has a suffix" do
      let(:input1) { "Elizabet Smith" }
      let(:input2) { "Elizabeth Smith Jr." }

      it "is 'none' because of 'truncated_first_name' and 'name_suffix_missing'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[truncated_first_name name_suffix_missing])
      end
    end

    context "when the shorter name is only in the list of common preferred names" do
      let(:input1) { "Amanda Smith" }
      let(:input2) { "Amandah Smith" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the shorter name is only in the list of less common preferred names" do
      let(:input1) { "Angelica Smith" }
      let(:input2) { "Angelicah Smith" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the shorter name is only in the list of spelling variants" do
      let(:input1) { "Caitlin Smith" }
      let(:input2) { "Caitlina Smith" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end

    context "when the shorter name is not the start of the longer one" do
      let(:input1) { "Alizabet Smith" }
      let(:input2) { "Elizabeth Smith" }

      it "is 'none' because of 'first_name_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:first_name_conflict])
      end
    end
  end

  describe "Matching truncated middle names" do
    context "with one letter missing" do
      let(:input1) { "Mary Elizabet Smith" }
      let(:input2) { "Mary Elizabeth Smith" }

      it "is 'possible' because of 'truncated_middle_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:truncated_middle_name])
      end
    end

    context "when the last of two middle names is truncated" do
      let(:input1) { "Mary Ann Elizabet Smith" }
      let(:input2) { "Mary Ann Elizabeth Smith" }

      it "is 'possible' because of 'truncated_middle_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:truncated_middle_name])
      end
    end

    context "when the shorter name is 'Daniel'" do
      let(:input1) { "Mary Daniel Smith" }
      let(:input2) { "Mary Danielle Smith" }

      it "is 'possible' because of 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:middle_name_conflict])
      end
    end

    context "when both first names are the same initial" do
      let(:input1) { "J. Elizabet Smith" }
      let(:input2) { "J. Elizabeth Smith" }

      it "is 'possible' because of 'truncated_middle_name'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:truncated_middle_name])
      end
    end

    context "when only one first name is an initial" do
      let(:input1) { "J. Elizabet Smith" }
      let(:input2) { "John Elizabeth Smith" }

      it "is 'none' because of 'first_initial' and 'truncated_middle_name'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[first_initial truncated_middle_name])
      end
    end

    context "when an earlier middle name differs" do
      let(:input1) { "Ann Rose Elizabet Smith" }
      let(:input2) { "Ann Marie Elizabeth Smith" }

      it "is 'possible' because of 'middle_name_conflict'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:middle_name_conflict])
      end
    end
  end

  ##############################################################################
  ## Suffixes
  ##############################################################################

  describe "Comparing suffixes" do
    context "when they agree" do
      let(:input1) { "John Smith Jr." }
      let(:input2) { "John Smith, Junior" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when only one name has a suffix" do
      let(:input1) { "John Smith" }
      let(:input2) { "John Smith Jr." }

      it "is 'possible' because of 'name_suffix_missing'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:name_suffix_missing])
      end
    end

    context "when one is 'I' and the other is 'Sr.'" do
      let(:input1) { "John Smith I" }
      let(:input2) { "John Smith Sr." }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when 'Jr.' and 'Sr.' differ" do
      let(:input1) { "John Smith Jr." }
      let(:input2) { "John Smith Sr." }

      it "is 'none' because of 'name_suffix_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:name_suffix_conflict])
      end
    end

    context "when 'Jr.' and 'III' differ" do
      let(:input1) { "John Smith Jr." }
      let(:input2) { "John Smith III" }

      it "is 'none' because of 'name_suffix_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:name_suffix_conflict])
      end
    end

    context "when one is in parentheses and the other name has none" do
      let(:input1) { "John Smith (Jr)" }
      let(:input2) { "John Smith" }

      it "is 'possible' because of 'name_suffix_missing'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:name_suffix_missing])
      end
    end

    context "when different suffixes are in parentheses" do
      let(:input1) { "Smith, John (Sr)" }
      let(:input2) { "Smith, John (Jr)" }

      it "is 'none' because of 'name_suffix_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:name_suffix_conflict])
      end
    end

    context "when one is in the :middle_name field and the other name has none" do
      let(:name1) { Nomenclator.parse_fields(first_name: "John", middle_name: "JR", last_name: "Smith") }
      let(:name2) { Nomenclator.parse_fields(first_name: "John", last_name: "Smith") }

      it "is 'possible' because of 'name_suffix_missing'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:name_suffix_missing])
      end
    end

    context "when 'J.R.' and 'Sr.' differ" do
      let(:input1) { "John Smith J.R." }
      let(:input2) { "John Smith Sr." }

      it "is 'none' because of 'name_suffix_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:name_suffix_conflict])
      end
    end

    context "when 'Jnr' and 'Jr.' agree" do
      let(:input1) { "John Smith Jnr" }
      let(:input2) { "John Smith Jr." }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when 'VI' and 'VII' differ" do
      let(:input1) { "John Smith VI" }
      let(:input2) { "John Smith VII" }

      it "is 'none' because of 'name_suffix_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: [:name_suffix_conflict])
      end
    end
  end

  ##############################################################################
  ## Titles
  ##############################################################################

  describe "Comparing titles" do
    context "when one name has a title for a man and one for a woman" do
      let(:name1) { Nomenclator.parse_fields(titles: ["Mr.", "Mrs."], first_name: "Pat", last_name: "Lee") }
      let(:name2) { Nomenclator.parse_fields(titles: ["Mrs."], first_name: "Pat", last_name: "Lee") }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "with 'Mrs.' and 'Mr.'" do
      let(:input1) { "Mrs. John Smith" }
      let(:input2) { "Mr. John Smith" }

      it "is 'possible' because of 'title_conflict'" do
        expect(comparison).to have_attributes(level: :possible, reasons: [:title_conflict])
      end
    end

    context "with 'Mr.' and 'Ms.' and different first names" do
      let(:input1) { "Mr. John Smith" }
      let(:input2) { "Ms. Ann Smith" }

      it "is 'none' because of 'first_name_conflict' and 'title_conflict'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[first_name_conflict title_conflict])
      end
    end

    context "with 'Mrs.' and 'Ms.'" do
      let(:input1) { "Mrs. Ann Smith" }
      let(:input2) { "Ms. Ann Smith" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "with 'Mr.' and 'Dr.'" do
      let(:input1) { "Mr. John Smith" }
      let(:input2) { "Dr. John Smith" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "with 'Mr.' and no title" do
      let(:input1) { "Mr. John Smith" }
      let(:input2) { "John Smith" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "with 'JUSTICE' as a first name and the same initial" do
      let(:input1) { "SMITH, JUSTICE M" }
      let(:input2) { "SMITH, M" }

      it "is 'none' because of 'first_name_conflict' and 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[first_name_conflict middle_name_missing])
      end
    end

    context "with 'Justice' as a first name and the same middle name" do
      let(:input1) { "Justice Marie Smith" }
      let(:input2) { "Marie Smith" }

      it "is 'none' because of 'first_name_conflict' and 'middle_name_missing'" do
        expect(comparison).to have_attributes(level: :none, reasons: %i[first_name_conflict middle_name_missing])
      end
    end

    context "when the first name has titles for a man and a woman and the second for a man" do
      let(:name1) { Nomenclator::PersonName.new(titles: ["Mr.", "Mrs."], first_name: "John", last_name: "Smith") }
      let(:name2) { Nomenclator::PersonName.new(titles: ["Mr."], first_name: "John", last_name: "Smith") }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when the first name has titles for a man and a woman and the second for a woman" do
      let(:name1) { Nomenclator::PersonName.new(titles: ["Mr.", "Mrs."], first_name: "John", last_name: "Smith") }
      let(:name2) { Nomenclator::PersonName.new(titles: ["Mrs."], first_name: "John", last_name: "Smith") }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when the second name has titles for a man and a woman and the first for a man" do
      let(:name1) { Nomenclator::PersonName.new(titles: ["Mr."], first_name: "John", last_name: "Smith") }
      let(:name2) { Nomenclator::PersonName.new(titles: ["Mr.", "Mrs."], first_name: "John", last_name: "Smith") }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when the second name has titles for a man and a woman and the first for a woman" do
      let(:name1) { Nomenclator::PersonName.new(titles: ["Mrs."], first_name: "John", last_name: "Smith") }
      let(:name2) { Nomenclator::PersonName.new(titles: ["Mr.", "Mrs."], first_name: "John", last_name: "Smith") }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when only the second title is for a man" do
      let(:input1) { "Dr. John Smith" }
      let(:input2) { "Mr. John Smith" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when only the first title is for a man" do
      let(:input1) { "Mr. John Smith" }
      let(:input2) { "Dr. John Smith" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when only the second title is for a woman" do
      let(:input1) { "Dr. Ann Smith" }
      let(:input2) { "Mrs. Ann Smith" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end

    context "when only the first title is for a woman" do
      let(:input1) { "Mrs. Ann Smith" }
      let(:input2) { "Dr. Ann Smith" }

      it "is 'exact'" do
        expect(comparison).to have_attributes(level: :exact, reasons: [])
      end
    end
  end

  ##############################################################################
  ## Unmatchable names
  ##############################################################################

  describe "Refusing to compare unmatchable names" do
    context "with two newborn placeholders" do
      let(:input1) { "Baby Boy Smith" }
      let(:input2) { "Baby Boy Smith" }

      it "is not comparable because of 'newborn_placeholder'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: [:newborn_placeholder])
      end
    end

    context "with one newborn placeholder" do
      let(:input1) { "Baby Boy Smith" }
      let(:input2) { "John Smith" }

      it "is not comparable because of 'newborn_placeholder'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: [:newborn_placeholder])
      end
    end

    context "with two test records" do
      let(:input1) { "Test Person" }
      let(:input2) { "Test Person" }

      it "is not comparable because of 'test_record'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: [:test_record])
      end
    end

    context "with an incomplete name and an organization" do
      let(:input1) { "Smith" }
      let(:input2) { "Acme LLC" }

      it "is not comparable because of 'incomplete_name' and 'organization_name'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: %i[incomplete_name organization_name])
      end
    end

    context "with an organization and an incomplete name" do
      let(:input1) { "Acme LLC" }
      let(:input2) { "Smith" }

      it "is not comparable because of 'incomplete_name' and 'organization_name'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: %i[incomplete_name organization_name])
      end
    end

    context "with a possible placeholder and a newborn placeholder" do
      let(:input1) { "John Doe" }
      let(:input2) { "Baby Boy Smith" }

      it "is not comparable because of 'newborn_placeholder'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: [:newborn_placeholder])
      end
    end

    context "with a couple and one of their names" do
      let(:input1) { "Mr. & Mrs. John Smith" }
      let(:input2) { "John Smith" }

      it "is not comparable because of 'multiple_people'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: [:multiple_people])
      end
    end

    context "with 'FNU' and 'LNU' twice" do
      let(:input1) { "LNU, FNU" }
      let(:input2) { "LNU, FNU" }

      it "is not comparable because of 'placeholder_name'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: [:placeholder_name])
      end
    end

    context "with 'Fetus' twice" do
      let(:input1) { "Smith, Fetus" }
      let(:input2) { "Smith, Fetus" }

      it "is not comparable because of 'newborn_placeholder'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: [:newborn_placeholder])
      end
    end

    context "with a newborn placeholder after the mother's first name" do
      let(:input1) { "SMITH, MARY BABY BOY" }
      let(:input2) { "Mary Smith" }

      it "is not comparable because of 'newborn_placeholder'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: [:newborn_placeholder])
      end
    end

    context "with 'BABY BOY' after the last name twice" do
      let(:input1) { "SMITH BABY BOY" }
      let(:input2) { "SMITH BABY BOY" }

      it "is not comparable because of 'newborn_placeholder'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: [:newborn_placeholder])
      end
    end

    context "with 'MR' instead of a first name twice" do
      let(:input1) { "SMITH, MR" }
      let(:input2) { "SMITH, MR" }

      it "is not comparable because of 'incomplete_name'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: [:incomplete_name])
      end
    end

    context "with 'NFN' twice" do
      let(:input1) { "NFN Smith" }
      let(:input2) { "NFN Smith" }

      it "is not comparable because of 'placeholder_name'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: [:placeholder_name])
      end
    end

    context "with 'XXX' twice" do
      let(:input1) { "SMITH, XXX" }
      let(:input2) { "SMITH, XXX" }

      it "is not comparable because of 'placeholder_name'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: [:placeholder_name])
      end
    end

    context "with a couple joined by 'y' and one of their names" do
      let(:input1) { "Juan y Maria Garcia" }
      let(:input2) { "Juan Garcia" }

      it "is not comparable because of 'multiple_people'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: [:multiple_people])
      end
    end

    context "with a name in care of another person" do
      let(:input1) { "John c/o Mary Smith" }
      let(:input2) { "John Smith" }

      it "is not comparable because of 'multiple_people'" do
        expect(comparison).to have_attributes(level: :not_comparable, reasons: [:multiple_people])
      end
    end
  end

  ##############################################################################
  ## Scores
  ##############################################################################

  describe "Scoring a comparison" do
    context "when every part agrees" do
      let(:input1) { "GARCIA, JOSE" }
      let(:input2) { "José García" }

      it "is 1.0" do
        expect(comparison.score).to eq(1.0)
      end
    end

    context "when a middle initial is missing" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John Smith" }

      it "is about 0.95" do
        expect(comparison.score).to be_within(0.01).of(0.95)
      end
    end

    context "with a preferred name" do
      let(:input1) { "Bob Jones" }
      let(:input2) { "Robert Jones" }

      it "is below 1.0" do
        expect(comparison.score).to be_between(0.85, 0.99)
      end
    end

    context "when the middle initials differ" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John B. Smith" }

      it "is below the 'likely' threshold" do
        expect(comparison.score).to be_between(0.75, 0.84)
      end
    end

    context "when only one name has a suffix" do
      let(:input1) { "John Smith" }
      let(:input2) { "John Smith Jr." }

      it "is below the 'likely' threshold" do
        expect(comparison.score).to be_between(0.75, 0.84)
      end
    end

    context "when the suffixes differ" do
      let(:input1) { "John Smith Jr." }
      let(:input2) { "John Smith Sr." }

      it "is 0.0" do
        expect(comparison.score).to eq(0.0)
      end
    end

    context "when the first names and last names differ" do
      let(:input1) { "John Smith" }
      let(:input2) { "Ann Jones" }

      it "is 0.0" do
        expect(comparison.score).to eq(0.0)
      end
    end

    context "when the names are not comparable" do
      let(:input1) { "Baby Boy Smith" }
      let(:input2) { "Baby Boy Smith" }

      it "is nil" do
        expect(comparison.score).to be_nil
      end
    end

    context "when the first names are 'Bob' and 'Robert'" do
      let(:input1) { "Bob Jones" }
      let(:input2) { "Robert Jones" }

      it "is rounded to four decimals" do
        expect(comparison.score).to eq(0.9529)
      end
    end

    context "when a difference limits the level to 'possible'" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John B. Smith" }

      it "is 0.01 below the 'likely' threshold" do
        expect(comparison.score).to eq(0.84)
      end
    end

    context "when two differences limit the level to 'none'" do
      let(:input1) { "J. Smith" }
      let(:input2) { "John Smyth" }

      it "is 0.01 below the 'possible' threshold" do
        expect(comparison.score).to eq(0.74)
      end
    end
  end

  describe "Scoring each part" do
    context "with a first name and a last name" do
      let(:input1) { "Bob Jones" }
      let(:input2) { "Robert Jones" }

      it "scores only the parts that are present" do
        expect(comparison.part_scores).to eq({ last_name: 1.0, first_name: 0.9 })
      end
    end

    context "when a middle name and a suffix are missing" do
      let(:input1) { "John A. Smith Jr." }
      let(:input2) { "John Smith" }

      it "scores the missing parts" do
        expect(comparison.part_scores).to eq({ last_name: 1.0, first_name: 1.0, middle_name: 0.5, name_suffix: 0.5 })
      end
    end

    context "when only the first names agree" do
      let(:input1) { "Mary Smith" }
      let(:input2) { "Mary Johnson" }

      it "shows which part agreed" do
        expect(comparison.part_scores).to eq({ last_name: 0.0, first_name: 1.0 })
      end
    end

    context "when the last names are similar" do
      let(:input1) { "John Smith" }
      let(:input2) { "John Smyth" }

      it "scores how similar the last names are" do
        expect(comparison.part_scores).to eq({ last_name: 0.8933, first_name: 1.0 })
      end
    end

    context "when a last name is truncated" do
      let(:input1) { "Ann Montgome" }
      let(:input2) { "Ann Montgomery" }

      it "scores how similar the last names are" do
        expect(comparison.part_scores).to eq({ last_name: 0.96, first_name: 1.0 })
      end
    end

    context "with part of a double last name" do
      let(:input1) { "John Smith-Jones" }
      let(:input2) { "John Jones" }

      it "scores the last name 0.6" do
        expect(comparison.part_scores).to eq({ last_name: 0.6, first_name: 1.0 })
      end
    end

    context "with a spelling variant" do
      let(:input1) { "Catherine Jones" }
      let(:input2) { "Katherine Jones" }

      it "scores the first name 0.9" do
        expect(comparison.part_scores).to eq({ last_name: 1.0, first_name: 0.9 })
      end
    end

    context "with an ambiguous preferred name" do
      let(:input1) { "Pat Jones" }
      let(:input2) { "Patricia Jones" }

      it "scores the first name 0.7" do
        expect(comparison.part_scores).to eq({ last_name: 1.0, first_name: 0.7 })
      end
    end

    context "with a first initial" do
      let(:input1) { "J. Smith" }
      let(:input2) { "John Smith" }

      it "scores the first name 0.6" do
        expect(comparison.part_scores).to eq({ last_name: 1.0, first_name: 0.6 })
      end
    end

    context "with the same first initial" do
      let(:input1) { "J. Smith" }
      let(:input2) { "J. Smith" }

      it "scores the first name 1.0" do
        expect(comparison.part_scores).to eq({ last_name: 1.0, first_name: 1.0 })
      end
    end

    context "when a first name is truncated" do
      let(:input1) { "Elizabet Smith" }
      let(:input2) { "Elizabeth Smith" }

      it "scores how similar the first names are" do
        expect(comparison.part_scores).to eq({ last_name: 1.0, first_name: 0.9778 })
      end
    end

    context "when the first names differ" do
      let(:input1) { "Ann Smith" }
      let(:input2) { "John Smith" }

      it "scores the first name 0.0" do
        expect(comparison.part_scores).to eq({ last_name: 1.0, first_name: 0.0 })
      end
    end

    context "with a middle initial and a middle name" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John Andrew Smith" }

      it "scores the middle name 0.8" do
        expect(comparison.part_scores).to eq({ last_name: 1.0, first_name: 1.0, middle_name: 0.8 })
      end
    end

    context "when one name has fewer middle names" do
      let(:input1) { "John Andrew Smith" }
      let(:input2) { "John Andrew Paul Smith" }

      it "scores the middle name 0.7" do
        expect(comparison.part_scores).to eq({ last_name: 1.0, first_name: 1.0, middle_name: 0.7 })
      end
    end

    context "when the middle initials differ" do
      let(:input1) { "John A. Smith" }
      let(:input2) { "John B. Smith" }

      it "scores the middle name 0.0" do
        expect(comparison.part_scores).to eq({ last_name: 1.0, first_name: 1.0, middle_name: 0.0 })
      end
    end

    context "when a middle name is truncated" do
      let(:input1) { "Ann Elizabet Smith" }
      let(:input2) { "Ann Elizabeth Smith" }

      it "scores the middle name 0.0" do
        expect(comparison.part_scores).to eq({ last_name: 1.0, first_name: 1.0, middle_name: 0.0 })
      end
    end

    context "when the suffixes differ" do
      let(:input1) { "John Smith Jr." }
      let(:input2) { "John Smith Sr." }

      it "scores the suffix 0.0" do
        expect(comparison.part_scores).to eq({ last_name: 1.0, first_name: 1.0, name_suffix: 0.0 })
      end
    end

    context "when the titles conflict" do
      let(:input1) { "Mr. John Smith" }
      let(:input2) { "Mrs. John Smith" }

      it "leaves out the titles" do
        expect(comparison.part_scores).to eq({ last_name: 1.0, first_name: 1.0 })
      end
    end

    context "when the names are not comparable" do
      let(:input1) { "Baby Boy Smith" }
      let(:input2) { "Baby Boy Smith" }

      it "is empty" do
        expect(comparison.part_scores).to be_empty
      end
    end
  end

  describe "Comparing in either direction" do
    let(:reversed_comparison) { name2.compare(name1) }

    context "with similar last names" do
      let(:input1) { "John Smith" }
      let(:input2) { "John Smyth" }

      it "gives the same result" do
        expect(comparison).to eq(reversed_comparison)
      end
    end

    context "with a truncated last name" do
      let(:input1) { "John Montgome" }
      let(:input2) { "John Montgomery" }

      it "gives the same result" do
        expect(comparison).to eq(reversed_comparison)
      end
    end

    context "with a truncated first name" do
      let(:input1) { "Elizabet Smith" }
      let(:input2) { "Elizabeth Smith" }

      it "gives the same result" do
        expect(comparison).to eq(reversed_comparison)
      end
    end

    context "with a preferred name and a missing middle initial" do
      let(:input1) { "Robert J. Smith" }
      let(:input2) { "Bob Smith" }

      it "gives the same result" do
        expect(comparison).to eq(reversed_comparison)
      end
    end

    context "with a first initial" do
      let(:input1) { "J. Smith" }
      let(:input2) { "John Smith" }

      it "gives the same result" do
        expect(comparison).to eq(reversed_comparison)
      end
    end

    context "with a missing suffix" do
      let(:input1) { "John Smith" }
      let(:input2) { "John Smith Jr." }

      it "gives the same result" do
        expect(comparison).to eq(reversed_comparison)
      end
    end

    context "with part of a double last name" do
      let(:input1) { "Mary Smith-Jones" }
      let(:input2) { "Mary Jones" }

      it "gives the same result" do
        expect(comparison).to eq(reversed_comparison)
      end
    end

    context "with a joined first name" do
      let(:input1) { "Maryann Smith" }
      let(:input2) { "Mary Ann B. Smith" }

      it "gives the same result" do
        expect(comparison).to eq(reversed_comparison)
      end
    end

    context "with a repeated last name word" do
      let(:input1) { "Smith Smith, Ann" }
      let(:input2) { "Smith Jones, Ann" }

      it "gives the same result" do
        expect(comparison).to eq(reversed_comparison)
      end
    end

    context "with an unmatchable name" do
      let(:input1) { "Smith" }
      let(:input2) { "John Smith" }

      it "gives the same result" do
        expect(comparison).to eq(reversed_comparison)
      end
    end
  end
end
