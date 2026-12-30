# frozen_string_literal: true

RSpec.describe Nomenclator.const_get(:WordCapitalizer) do
  let(:output) { described_class.call(word) }

  describe "Converting words in a single case" do
    context "with an all-caps word" do
      let(:word) { "SMITH" }

      it "returns proper case" do
        expect(output).to eq("Smith")
      end
    end

    context "with an all-lowercase word" do
      let(:word) { "smith" }

      it "returns proper case" do
        expect(output).to eq("Smith")
      end
    end
  end

  describe "Converting words in other alphabets" do
    context "with a Georgian word" do
      let(:word) { "გიორგი" }

      it "returns it unchanged" do
        expect(output).to eq("გიორგი")
      end
    end

    context "with an all-caps Greek word that ends in a sigma" do
      let(:word) { "ΣΩΣΟΣ" }

      it "uses the final form only for the last sigma" do
        expect(output).to eq("Σωσος")
      end
    end

    context "with an all-caps word that has a 'ß'" do
      let(:word) { "GROßMANN" }

      it "returns proper case" do
        expect(output).to eq("Großmann")
      end
    end

    context "with a title-cased word that has a 'ß'" do
      let(:word) { "Großmann" }

      it "returns it unchanged" do
        expect(output).to eq("Großmann")
      end
    end

    context "with only a 'ß'" do
      let(:word) { "ß" }

      it "returns it unchanged" do
        expect(output).to eq("ß")
      end
    end

    context "with a dotted capital 'İ' at the start and inside" do
      let(:word) { "İBRAHİM" }

      it "keeps the first one and makes the other one an ordinary 'i'" do
        expect(output).to eq("İbrahim")
      end
    end

    context "with an all-caps Greek word that has a hyphen" do
      let(:word) { "ΠΑΠΑΣ-ΝΙΚΟΣ" }

      it "uses the final form at the end of each piece" do
        expect(output).to eq("Παπας-Νικος")
      end
    end

    context "with a Turkish word that has both 'I' and 'İ'" do
      let(:word) { "IŞIK-İPEK" }

      it "keeps the dot only where it was" do
        expect(output).to eq("Işik-İpek")
      end
    end
  end

  describe "Correcting title-cased words" do
    context "with a lowercase letter after 'Mc'" do
      let(:word) { "Mcdonald" }

      it "capitalizes it" do
        expect(output).to eq("McDonald")
      end
    end

    context "with a lowercase letter after 'O' and an apostrophe" do
      let(:word) { "O'brien" }

      it "capitalizes it" do
        expect(output).to eq("O'Brien")
      end
    end

    context "with a lowercase letter after 'D' and an apostrophe" do
      let(:word) { "D'andre" }

      it "capitalizes it" do
        expect(output).to eq("D'Andre")
      end
    end

    context "with a typographic apostrophe" do
      let(:word) { "O’brien" }

      it "keeps the apostrophe" do
        expect(output).to eq("O’Brien")
      end
    end

    context "with a lowercase piece after a hyphen" do
      let(:word) { "Anne-marie" }

      it "capitalizes it" do
        expect(output).to eq("Anne-Marie")
      end
    end

    context "with 'mc' after a hyphen" do
      let(:word) { "Smith-mcdonald" }

      it "capitalizes both letters" do
        expect(output).to eq("Smith-McDonald")
      end
    end

    context "with 'Mc' before a hyphen" do
      let(:word) { "Mcdonald-Smith" }

      it "capitalizes the next letter" do
        expect(output).to eq("McDonald-Smith")
      end
    end

    context "with 'Mc' after a hyphen" do
      let(:word) { "Smith-Mcdonald" }

      it "capitalizes the next letter" do
        expect(output).to eq("Smith-McDonald")
      end
    end
  end

  describe "Capitalizing around other dashes and apostrophes" do
    context "with a figure dash" do
      let(:word) { "SMITH‒JONES" }

      it "capitalizes both pieces" do
        expect(output).to eq("Smith‒Jones")
      end
    end

    context "with an en dash" do
      let(:word) { "SMITH–JONES" }

      it "capitalizes both pieces" do
        expect(output).to eq("Smith–Jones")
      end
    end

    context "with an em dash" do
      let(:word) { "SMITH—JONES" }

      it "capitalizes both pieces" do
        expect(output).to eq("Smith—Jones")
      end
    end

    context "with a minus sign" do
      let(:word) { "SMITH−JONES" }

      it "capitalizes both pieces" do
        expect(output).to eq("Smith−Jones")
      end
    end

    context "with a full-width hyphen" do
      let(:word) { "SMITH－JONES" }

      it "capitalizes both pieces" do
        expect(output).to eq("Smith－Jones")
      end
    end

    context "with a grave accent as an apostrophe" do
      let(:word) { "D`ANGELO" }

      it "capitalizes both pieces" do
        expect(output).to eq("D`Angelo")
      end
    end

    context "with an acute accent as an apostrophe" do
      let(:word) { "D´ANGELO" }

      it "capitalizes both pieces" do
        expect(output).to eq("D´Angelo")
      end
    end

    context "with a reversed apostrophe" do
      let(:word) { "D‛ANGELO" }

      it "capitalizes both pieces" do
        expect(output).to eq("D‛Angelo")
      end
    end

    context "with a prime as an apostrophe" do
      let(:word) { "D′ANGELO" }

      it "capitalizes both pieces" do
        expect(output).to eq("D′Angelo")
      end
    end

    context "with a full-width apostrophe" do
      let(:word) { "D＇ANGELO" }

      it "capitalizes both pieces" do
        expect(output).to eq("D＇Angelo")
      end
    end

    context "with one letter after an acute accent" do
      let(:word) { "JOHN´S" }

      it "keeps the last letter lowercase" do
        expect(output).to eq("John´s")
      end
    end

    context "with 'MC' after an en dash" do
      let(:word) { "SMITH–MCDONALD" }

      it "capitalizes the letter after the prefix" do
        expect(output).to eq("Smith–McDonald")
      end
    end

    context "with 'MAC' after an en dash" do
      let(:word) { "SMITH–MACDONALD" }

      it "capitalizes the letter after the prefix" do
        expect(output).to eq("Smith–MacDonald")
      end
    end

    context "with 'MC' after an acute accent" do
      let(:word) { "O´MCDONALD" }

      it "capitalizes the letter after the prefix" do
        expect(output).to eq("O´McDonald")
      end
    end

    context "with 'MAC' after an acute accent" do
      let(:word) { "O´MACDONALD" }

      it "capitalizes the letter after the prefix" do
        expect(output).to eq("O´MacDonald")
      end
    end

    context "with a title-cased word and an acute accent" do
      let(:word) { "O´brien" }

      it "corrects the letter after the accent" do
        expect(output).to eq("O´Brien")
      end
    end

    context "with a title-cased word and an en dash" do
      let(:word) { "Smith–jones" }

      it "corrects the letter after the dash" do
        expect(output).to eq("Smith–Jones")
      end
    end

    context "with a lowercase particle between en dashes" do
      let(:word) { "Garcia–de–Lopez" }

      it "keeps the particle" do
        expect(output).to eq("Garcia–de–Lopez")
      end
    end

    context "with a title-cased prefix after an en dash" do
      let(:word) { "Smith–O'brien" }

      it "corrects the letter after the prefix" do
        expect(output).to eq("Smith–O'Brien")
      end
    end
  end

  describe "Leaving mixed case alone" do
    context "with a capital inside a first name" do
      let(:word) { "DeShawn" }

      it "returns it unchanged" do
        expect(output).to eq("DeShawn")
      end
    end

    context "with a capital inside a last name" do
      let(:word) { "McKenzie" }

      it "returns it unchanged" do
        expect(output).to eq("McKenzie")
      end
    end

    context "with a lowercase letter after 'Mac'" do
      let(:word) { "Macdonald" }

      it "returns it unchanged" do
        expect(output).to eq("Macdonald")
      end
    end

    context "when the word is 'Mackenzie'" do
      let(:word) { "Mackenzie" }

      it "returns it unchanged" do
        expect(output).to eq("Mackenzie")
      end
    end

    context "with an apostrophe after another prefix" do
      let(:word) { "Ka'mari" }

      it "returns it unchanged" do
        expect(output).to eq("Ka'mari")
      end
    end

    context "when the word is 'Ta'nya'" do
      let(:word) { "Ta'nya" }

      it "returns it unchanged" do
        expect(output).to eq("Ta'nya")
      end
    end

    context "with 'L' and an apostrophe" do
      let(:word) { "L'heureux" }

      it "returns it unchanged" do
        expect(output).to eq("L'heureux")
      end
    end

    context "with a lowercase particle between hyphens" do
      let(:word) { "Garcia-de-Leon" }

      it "returns it unchanged" do
        expect(output).to eq("Garcia-de-Leon")
      end
    end

    context "with a lowercase particle after the last hyphen" do
      let(:word) { "Garcia-de" }

      it "returns it unchanged" do
        expect(output).to eq("Garcia-de")
      end
    end

    context "with a lowercase 'y' between hyphens" do
      let(:word) { "Garcia-y-Vega" }

      it "returns it unchanged" do
        expect(output).to eq("Garcia-y-Vega")
      end
    end

    context "with only one letter after 'Mc'" do
      let(:word) { "Mca" }

      it "returns it unchanged" do
        expect(output).to eq("Mca")
      end
    end

    context "with a capital inside a piece that starts with a lowercase letter" do
      let(:word) { "Smith-deVries" }

      it "returns it unchanged" do
        expect(output).to eq("Smith-deVries")
      end
    end

    context "with a sharp s" do
      let(:word) { "Weiß-DeLuca" }

      it "returns it unchanged" do
        expect(output).to eq("Weiß-DeLuca")
      end
    end
  end

  describe "Capitalizing names that start with 'Mc' or 'Mac'" do
    context "when the word starts with 'Mc'" do
      let(:word) { "MCDONALD" }

      it "capitalizes the next letter" do
        expect(output).to eq("McDonald")
      end
    end

    context "when the word starts with 'Mac'" do
      let(:word) { "MACDONALD" }

      it "capitalizes the next letter" do
        expect(output).to eq("MacDonald")
      end
    end

    context "when the word is 'Machelle'" do
      let(:word) { "MACHELLE" }

      it "does not capitalize the letter after 'Mac'" do
        expect(output).to eq("Machelle")
      end
    end

    context "when the word is 'Macayla'" do
      let(:word) { "MACAYLA" }

      it "does not capitalize the letter after 'Mac'" do
        expect(output).to eq("Macayla")
      end
    end

    context "when the word is 'Macaraeg'" do
      let(:word) { "MACARAEG" }

      it "does not capitalize the letter after 'Mac'" do
        expect(output).to eq("Macaraeg")
      end
    end

    context "when the word is 'Machiavelli'" do
      let(:word) { "MACHIAVELLI" }

      it "does not capitalize the letter after 'Mac'" do
        expect(output).to eq("Machiavelli")
      end
    end

    context "when the word is 'MacHugh'" do
      let(:word) { "MACHUGH" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("MacHugh")
      end
    end

    context "when the word is 'Macias'" do
      let(:word) { "MACIAS" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macias")
      end
    end

    context "when the word is 'Machado'" do
      let(:word) { "MACHADO" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machado")
      end
    end

    context "when the word is 'Maciej'" do
      let(:word) { "MACIEJ" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Maciej")
      end
    end

    context "when the word is 'Macarena'" do
      let(:word) { "MACARENA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macarena")
      end
    end

    context "when the word is 'MacHale'" do
      let(:word) { "MACHALE" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("MacHale")
      end
    end

    context "when the word is 'MacHenry'" do
      let(:word) { "MACHENRY" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("MacHenry")
      end
    end

    context "when the word is 'Macandog'" do
      let(:word) { "MACANDOG" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macandog")
      end
    end

    context "when the word is 'Macareno'" do
      let(:word) { "MACARENO" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macareno")
      end
    end

    context "when the word is 'Macaria'" do
      let(:word) { "MACARIA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macaria")
      end
    end

    context "when the word is 'Macartney'" do
      let(:word) { "MACARTNEY" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macartney")
      end
    end

    context "when the word is 'Macary'" do
      let(:word) { "MACARY" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macary")
      end
    end

    context "when the word is 'Macaspac'" do
      let(:word) { "MACASPAC" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macaspac")
      end
    end

    context "when the word is 'Macato'" do
      let(:word) { "MACATO" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macato")
      end
    end

    context "when the word is 'Maccarone'" do
      let(:word) { "MACCARONE" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Maccarone")
      end
    end

    context "when the word is 'Macchi'" do
      let(:word) { "MACCHI" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macchi")
      end
    end

    context "when the word is 'Macedonia'" do
      let(:word) { "MACEDONIA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macedonia")
      end
    end

    context "when the word is 'Macera'" do
      let(:word) { "MACERA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macera")
      end
    end

    context "when the word is 'Machain'" do
      let(:word) { "MACHAIN" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machain")
      end
    end

    context "when the word is 'Machak'" do
      let(:word) { "MACHAK" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machak")
      end
    end

    context "when the word is 'Machamer'" do
      let(:word) { "MACHAMER" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machamer")
      end
    end

    context "when the word is 'Machan'" do
      let(:word) { "MACHAN" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machan")
      end
    end

    context "when the word is 'Macharia'" do
      let(:word) { "MACHARIA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macharia")
      end
    end

    context "when the word is 'Machcinski'" do
      let(:word) { "MACHCINSKI" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machcinski")
      end
    end

    context "when the word is 'Machia'" do
      let(:word) { "MACHIA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machia")
      end
    end

    context "when the word is 'Machida'" do
      let(:word) { "MACHIDA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machida")
      end
    end

    context "when the word is 'Machiko'" do
      let(:word) { "MACHIKO" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machiko")
      end
    end

    context "when the word is 'Machon'" do
      let(:word) { "MACHON" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machon")
      end
    end

    context "when the word is 'Machorro'" do
      let(:word) { "MACHORRO" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machorro")
      end
    end

    context "when the word is 'Maciolek'" do
      let(:word) { "MACIOLEK" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Maciolek")
      end
    end

    context "when the word is 'Maclay'" do
      let(:word) { "MACLAY" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Maclay")
      end
    end

    context "with 'MAC' after a hyphen" do
      let(:word) { "SMITH-MACDONALD" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("Smith-MacDonald")
      end
    end
  end

  describe "Capitalizing after apostrophes and hyphens" do
    context "with an apostrophe and a hyphen" do
      let(:word) { "O'BRIEN-SMITH" }

      it "capitalizes each piece" do
        expect(output).to eq("O'Brien-Smith")
      end
    end

    context "when one letter follows the last apostrophe" do
      let(:word) { "NG'ANG'A" }

      it "keeps that letter lowercase" do
        expect(output).to eq("Ng'Ang'a")
      end
    end
  end
end
