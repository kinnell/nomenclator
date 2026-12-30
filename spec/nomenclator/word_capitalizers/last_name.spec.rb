# frozen_string_literal: true

RSpec.describe Nomenclator.const_get(:WordCapitalizers)::LastName do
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

  describe "Capitalizing 'Mac' by the letter after it" do
    context "with 'B' after 'Mac'" do
      let(:word) { "MACBETH" }

      it "capitalizes it" do
        expect(output).to eq("MacBeth")
      end
    end

    context "with 'D' after 'Mac'" do
      let(:word) { "MACDOUGALL" }

      it "capitalizes it" do
        expect(output).to eq("MacDougall")
      end
    end

    context "with 'F' after 'Mac'" do
      let(:word) { "MACFARLANE" }

      it "capitalizes it" do
        expect(output).to eq("MacFarlane")
      end
    end

    context "with 'G' after 'Mac'" do
      let(:word) { "MACGREGOR" }

      it "capitalizes it" do
        expect(output).to eq("MacGregor")
      end
    end

    context "with 'L' after 'Mac'" do
      let(:word) { "MACLEOD" }

      it "capitalizes it" do
        expect(output).to eq("MacLeod")
      end
    end

    context "with 'M' after 'Mac'" do
      let(:word) { "MACMILLAN" }

      it "capitalizes it" do
        expect(output).to eq("MacMillan")
      end
    end

    context "with 'N' after 'Mac'" do
      let(:word) { "MACNEIL" }

      it "capitalizes it" do
        expect(output).to eq("MacNeil")
      end
    end

    context "with 'P' after 'Mac'" do
      let(:word) { "MACPHERSON" }

      it "capitalizes it" do
        expect(output).to eq("MacPherson")
      end
    end

    context "with 'Q' after 'Mac'" do
      let(:word) { "MACQUARRIE" }

      it "capitalizes it" do
        expect(output).to eq("MacQuarrie")
      end
    end

    context "with 'R' after 'Mac'" do
      let(:word) { "MACRAE" }

      it "capitalizes it" do
        expect(output).to eq("MacRae")
      end
    end

    context "with 'S' after 'Mac'" do
      let(:word) { "MACSWEEN" }

      it "capitalizes it" do
        expect(output).to eq("MacSween")
      end
    end

    context "with 'T' after 'Mac'" do
      let(:word) { "MACTAVISH" }

      it "capitalizes it" do
        expect(output).to eq("MacTavish")
      end
    end

    context "with 'V' after 'Mac'" do
      let(:word) { "MACVICAR" }

      it "capitalizes it" do
        expect(output).to eq("MacVicar")
      end
    end

    context "with 'W' after 'Mac'" do
      let(:word) { "MACWILLIAMS" }

      it "capitalizes it" do
        expect(output).to eq("MacWilliams")
      end
    end

    context "with an unlisted name that has a vowel after 'Mac'" do
      let(:word) { "MACUGAY" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macugay")
      end
    end

    context "with an unlisted name that has a 'C' after 'Mac'" do
      let(:word) { "MACCAGNO" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Maccagno")
      end
    end

    context "with an unlisted name that has an 'H' after 'Mac'" do
      let(:word) { "MACHNICKI" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machnicki")
      end
    end

    context "with a 'K' after 'Mac'" do
      let(:word) { "MACKAY" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Mackay")
      end
    end

    context "with a 'J' after 'Mac'" do
      let(:word) { "MACJAN" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macjan")
      end
    end

    context "with a 'Y' after 'Mac'" do
      let(:word) { "MACYSHYN" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macyshyn")
      end
    end

    context "with a 'Z' after 'Mac'" do
      let(:word) { "MACZYNSKI" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Maczynski")
      end
    end

    context "with a listed name that has a vowel after 'Mac'" do
      let(:word) { "MACADAM" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("MacAdam")
      end
    end

    context "with a listed name that has a 'C' after 'Mac'" do
      let(:word) { "MACCORMICK" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("MacCormick")
      end
    end

    context "with a listed name that has an 'H' after 'Mac'" do
      let(:word) { "MACHENRY" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("MacHenry")
      end
    end

    context "with a listed name after an apostrophe" do
      let(:word) { "O'MACHUGH" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("O'MacHugh")
      end
    end
  end

  describe "Capitalizing only the first letter of exceptions" do
    context "when the word is 'Macri'" do
      let(:word) { "MACRI" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macri")
      end
    end

    context "when the word is 'Maclin'" do
      let(:word) { "MACLIN" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Maclin")
      end
    end

    context "when the word is 'Macrina'" do
      let(:word) { "MACRINA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macrina")
      end
    end

    context "when the word is 'Maclovia'" do
      let(:word) { "MACLOVIA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Maclovia")
      end
    end

    context "when the word is 'Maclovio'" do
      let(:word) { "MACLOVIO" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Maclovio")
      end
    end

    context "when the word is 'Macwan'" do
      let(:word) { "MACWAN" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macwan")
      end
    end

    context "when the word is 'Macready'" do
      let(:word) { "MACREADY" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macready")
      end
    end

    context "when the word is 'Macsen'" do
      let(:word) { "MACSEN" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macsen")
      end
    end

    context "when the word is 'Maclen'" do
      let(:word) { "MACLEN" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Maclen")
      end
    end

    context "when the word is 'Macrino'" do
      let(:word) { "MACRINO" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macrino")
      end
    end

    context "when the word is 'Macristina'" do
      let(:word) { "MACRISTINA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macristina")
      end
    end
  end

  describe "Rebuilding names after 'Mc', 'O' and 'D'" do
    context "with every letter after 'Mc' in capitals" do
      let(:word) { "McDONALD" }

      it "capitalizes only the letter after the prefix" do
        expect(output).to eq("McDonald")
      end
    end

    context "with two capitals after 'Mc'" do
      let(:word) { "McDOnald" }

      it "capitalizes only the letter after the prefix" do
        expect(output).to eq("McDonald")
      end
    end

    context "with 'MC' before a lowercase letter" do
      let(:word) { "MCdonald" }

      it "capitalizes only the letter after the prefix" do
        expect(output).to eq("McDonald")
      end
    end

    context "with 'MC' before a capital" do
      let(:word) { "MCCoy" }

      it "capitalizes only the letter after the prefix" do
        expect(output).to eq("McCoy")
      end
    end

    context "with 'MC' before two letters" do
      let(:word) { "MCab" }

      it "capitalizes only the letter after the prefix" do
        expect(output).to eq("McAb")
      end
    end

    context "with 'MC' before one letter" do
      let(:word) { "MCa" }

      it "returns it unchanged" do
        expect(output).to eq("MCa")
      end
    end

    context "with one capital after 'O' and an apostrophe" do
      let(:word) { "O'Brien" }

      it "returns it unchanged" do
        expect(output).to eq("O'Brien")
      end
    end

    context "with two capitals after 'O' and an apostrophe" do
      let(:word) { "O'BRien" }

      it "capitalizes only the letter after the prefix" do
        expect(output).to eq("O'Brien")
      end
    end

    context "with two capitals after 'D' and an apostrophe" do
      let(:word) { "D'ANgelo" }

      it "capitalizes only the letter after the prefix" do
        expect(output).to eq("D'Angelo")
      end
    end

    context "with two capitals after another prefix" do
      let(:word) { "L'HEureux" }

      it "returns it unchanged" do
        expect(output).to eq("L'HEureux")
      end
    end

    context "with a capital inside the name after 'Mc'" do
      let(:word) { "McDonaldJR" }

      it "returns it unchanged" do
        expect(output).to eq("McDonaldJR")
      end
    end

    context "with capitals after 'Mc' and more at the end" do
      let(:word) { "McDOnaldJR" }

      it "returns it unchanged" do
        expect(output).to eq("McDOnaldJR")
      end
    end

    context "with capitals after 'O' and an apostrophe and more at the end" do
      let(:word) { "O'BRienJR" }

      it "returns it unchanged" do
        expect(output).to eq("O'BRienJR")
      end
    end

    context "with one lowercase letter after the capitals that follow 'Mc'" do
      let(:word) { "McDONALd" }

      it "capitalizes only the letter after the prefix" do
        expect(output).to eq("McDonald")
      end
    end

    context "with a 'ß' between the capitals after 'Mc'" do
      let(:word) { "McGROßMANN" }

      it "capitalizes only the letter after the prefix" do
        expect(output).to eq("McGroßmann")
      end
    end

    context "with capitals after 'Mc' before a slash" do
      let(:word) { "McDONALD/Smith" }

      it "keeps the word after the slash" do
        expect(output).to eq("McDonald/Smith")
      end
    end

    context "with capitals after 'Mc' in the second piece" do
      let(:word) { "Smith-McDONALD" }

      it "capitalizes only the letter after the prefix" do
        expect(output).to eq("Smith-McDonald")
      end
    end
  end

  describe "Capitalizing all-caps pieces of hyphenated words" do
    context "with three letters" do
      let(:word) { "ANN-Smith" }

      it "uses title case" do
        expect(output).to eq("Ann-Smith")
      end
    end

    context "with two letters" do
      let(:word) { "AL-Smith" }

      it "returns it unchanged" do
        expect(output).to eq("AL-Smith")
      end
    end

    context "with a particle of two letters at the start" do
      let(:word) { "DE-Smith" }

      it "uses title case" do
        expect(output).to eq("De-Smith")
      end
    end

    context "with a particle of two letters at the end" do
      let(:word) { "Garcia-DE" }

      it "uses title case" do
        expect(output).to eq("Garcia-De")
      end
    end

    context "with a lowercase particle of two letters" do
      let(:word) { "Garcia-de" }

      it "returns it unchanged" do
        expect(output).to eq("Garcia-de")
      end
    end

    context "with two letters and periods" do
      let(:word) { "J.R.-Smith" }

      it "returns it unchanged" do
        expect(output).to eq("J.R.-Smith")
      end
    end

    context "with a name that starts with 'Mc'" do
      let(:word) { "Smith-MCDONALD" }

      it "capitalizes the letter after the prefix" do
        expect(output).to eq("Smith-McDonald")
      end
    end

    context "with a name that starts with 'Mac'" do
      let(:word) { "Smith-MACINTYRE" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("Smith-MacIntyre")
      end
    end

    context "with 'III'" do
      let(:word) { "Smith-III" }

      it "keeps it uppercase" do
        expect(output).to eq("Smith-III")
      end
    end

    context "with 'VII'" do
      let(:word) { "Smith-VII" }

      it "keeps it uppercase" do
        expect(output).to eq("Smith-VII")
      end
    end

    context "with 'VIII'" do
      let(:word) { "Smith-VIII" }

      it "keeps it uppercase" do
        expect(output).to eq("Smith-VIII")
      end
    end

    context "with 'XIV'" do
      let(:word) { "Smith-XIV" }

      it "keeps it uppercase" do
        expect(output).to eq("Smith-XIV")
      end
    end

    context "with 'XIX'" do
      let(:word) { "Smith-XIX" }

      it "keeps it uppercase" do
        expect(output).to eq("Smith-XIX")
      end
    end

    context "with 'III' and a period" do
      let(:word) { "Smith-III." }

      it "keeps it uppercase" do
        expect(output).to eq("Smith-III.")
      end
    end

    context "with a name and a period" do
      let(:word) { "Smith-JON." }

      it "uses title case" do
        expect(output).to eq("Smith-Jon.")
      end
    end

    context "with 'LLC'" do
      let(:word) { "Smith-LLC" }

      it "keeps it uppercase" do
        expect(output).to eq("Smith-LLC")
      end
    end

    context "with 'LLP'" do
      let(:word) { "Smith-LLP" }

      it "keeps it uppercase" do
        expect(output).to eq("Smith-LLP")
      end
    end

    context "with 'PLLC'" do
      let(:word) { "Smith-PLLC" }

      it "keeps it uppercase" do
        expect(output).to eq("Smith-PLLC")
      end
    end

    context "with a stray capital in one piece" do
      let(:word) { "Smith-JOnes" }

      it "corrects that piece" do
        expect(output).to eq("Smith-Jones")
      end
    end

    context "with a script that has no capitals" do
      let(:word) { "Smith-გიორგი" }

      it "returns it unchanged" do
        expect(output).to eq("Smith-გიორგი")
      end
    end
  end

  describe "Correcting stray capitals before a period" do
    context "with a known first name" do
      let(:word) { "JOhn." }

      it "uses title case" do
        expect(output).to eq("John.")
      end
    end

    context "with two capitals" do
      let(:word) { "HIll." }

      it "uses title case" do
        expect(output).to eq("Hill.")
      end
    end

    context "with three capitals" do
      let(:word) { "SMIth." }

      it "uses title case" do
        expect(output).to eq("Smith.")
      end
    end

    context "with capitals after the first letter" do
      let(:word) { "jOHN." }

      it "uses title case" do
        expect(output).to eq("John.")
      end
    end

    context "with a name that starts with 'Mac'" do
      let(:word) { "MACDONALd." }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("MacDonald.")
      end
    end

    context "with a piece of a hyphenated word" do
      let(:word) { "Smith-JOnes." }

      it "corrects that piece" do
        expect(output).to eq("Smith-Jones.")
      end
    end

    context "with capitals that can be deliberate" do
      let(:word) { "SmithJR." }

      it "returns it unchanged" do
        expect(output).to eq("SmithJR.")
      end
    end

    context "with 'IIIrd'" do
      let(:word) { "IIIrd." }

      it "returns it unchanged" do
        expect(output).to eq("IIIrd.")
      end
    end
  end

  describe "Capitalizing 'Mac' after correcting stray capitals" do
    context "with a well-known last name that has a vowel after 'Mac'" do
      let(:word) { "MACARTHUr" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("MacArthur")
      end
    end

    context "with a consonant after 'Mac'" do
      let(:word) { "MACDONALd" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("MacDonald")
      end
    end

    context "with a name that never takes a second capital" do
      let(:word) { "MACIAs" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macias")
      end
    end

    context "with a piece of a hyphenated word" do
      let(:word) { "Smith-MACDONALd" }

      it "capitalizes the letter after 'Mac'" do
        expect(output).to eq("Smith-MacDonald")
      end
    end

    context "without stray capitals" do
      let(:word) { "Smith-Macdonald" }

      it "returns it unchanged" do
        expect(output).to eq("Smith-Macdonald")
      end
    end
  end

  describe "Correcting known first names" do
    context "with a name from the complete first names" do
      let(:word) { "BRanislav" }

      it "uses title case" do
        expect(output).to eq("Branislav")
      end
    end

    context "with a first name that has preferred names" do
      let(:word) { "ABraham" }

      it "uses title case" do
        expect(output).to eq("Abraham")
      end
    end

    context "with a preferred name" do
      let(:word) { "BRam" }

      it "uses title case" do
        expect(output).to eq("Bram")
      end
    end

    context "with a less common preferred name" do
      let(:word) { "DRew" }

      it "uses title case" do
        expect(output).to eq("Drew")
      end
    end

    context "with a spelling variant" do
      let(:word) { "BRyan" }

      it "uses title case" do
        expect(output).to eq("Bryan")
      end
    end

    context "with an accent" do
      let(:word) { "JOSé" }

      it "uses title case" do
        expect(output).to eq("José")
      end
    end

    context "with one capital at the end" do
      let(:word) { "JohN" }

      it "uses title case" do
        expect(output).to eq("John")
      end
    end

    context "with only the last letter in capitals" do
      let(:word) { "johN" }

      it "uses title case" do
        expect(output).to eq("John")
      end
    end

    context "with capitals at both ends" do
      let(:word) { "JOhN" }

      it "uses title case" do
        expect(output).to eq("John")
      end
    end

    context "with a known name and a capital in the middle" do
      let(:word) { "JoAnn" }

      it "returns it unchanged" do
        expect(output).to eq("JoAnn")
      end
    end

    context "with a name that is not listed and ends with a capital" do
      let(:word) { "RandyP" }

      it "returns it unchanged" do
        expect(output).to eq("RandyP")
      end
    end

    context "with a name that is not listed and starts with two capitals" do
      let(:word) { "TJay" }

      it "returns it unchanged" do
        expect(output).to eq("TJay")
      end
    end
  end

  describe "Correcting two capitals before lowercase letters" do
    context "with the same letter twice" do
      let(:word) { "LLoyd" }

      it "uses title case" do
        expect(output).to eq("Lloyd")
      end
    end

    context "with the same letter twice and an accent" do
      let(:word) { "EÉva" }

      it "uses title case" do
        expect(output).to eq("Eéva")
      end
    end

    context "with 'IInd'" do
      let(:word) { "IInd" }

      it "returns it unchanged" do
        expect(output).to eq("IInd")
      end
    end

    context "with 'VIth'" do
      let(:word) { "VIth" }

      it "returns it unchanged" do
        expect(output).to eq("VIth")
      end
    end

    context "with the same letter twice in a word of three letters" do
      let(:word) { "LLo" }

      it "uses title case" do
        expect(output).to eq("Llo")
      end
    end

    context "with a consonant and a vowel in a word of four letters" do
      let(:word) { "HIll" }

      it "uses title case" do
        expect(output).to eq("Hill")
      end
    end

    context "with a consonant and a vowel in a word of three letters" do
      let(:word) { "HIl" }

      it "returns it unchanged" do
        expect(output).to eq("HIl")
      end
    end

    context "with a consonant and an accented vowel" do
      let(:word) { "HÍll" }

      it "uses title case" do
        expect(output).to eq("Híll")
      end
    end

    context "with 'Y' before a vowel" do
      let(:word) { "YOung" }

      it "uses title case" do
        expect(output).to eq("Young")
      end
    end

    context "with 'D' before a vowel" do
      let(:word) { "DIll" }

      it "returns it unchanged" do
        expect(output).to eq("DIll")
      end
    end

    context "with 'Y' after a consonant" do
      let(:word) { "TYson" }

      it "returns it unchanged" do
        expect(output).to eq("TYson")
      end
    end

    context "with two different consonants" do
      let(:word) { "SMith" }

      it "returns it unchanged" do
        expect(output).to eq("SMith")
      end
    end

    context "with two different vowels" do
      let(:word) { "OAkes" }

      it "returns it unchanged" do
        expect(output).to eq("OAkes")
      end
    end

    context "with a vowel and a consonant" do
      let(:word) { "OBrien" }

      it "returns it unchanged" do
        expect(output).to eq("OBrien")
      end
    end

    context "with a capital at the end too" do
      let(:word) { "HIlL" }

      it "returns it unchanged" do
        expect(output).to eq("HIlL")
      end
    end
  end

  describe "Correcting three or more capitals before lowercase letters" do
    context "with more capitals than lowercase letters" do
      let(:word) { "SMIth" }

      it "uses title case" do
        expect(output).to eq("Smith")
      end
    end

    context "with as many capitals as lowercase letters" do
      let(:word) { "SMIths" }

      it "returns it unchanged" do
        expect(output).to eq("SMIths")
      end
    end

    context "with 'IIIrd'" do
      let(:word) { "IIIrd" }

      it "returns it unchanged" do
        expect(output).to eq("IIIrd")
      end
    end

    context "with 'XIIth'" do
      let(:word) { "XIIth" }

      it "returns it unchanged" do
        expect(output).to eq("XIIth")
      end
    end

    context "with 'IIIrd' after a hyphen" do
      let(:word) { "Smith-IIIrd" }

      it "returns it unchanged" do
        expect(output).to eq("Smith-IIIrd")
      end
    end

    context "with fewer capitals than lowercase letters" do
      let(:word) { "JTSmith" }

      it "returns it unchanged" do
        expect(output).to eq("JTSmith")
      end
    end
  end

  describe "Correcting capitals after one lowercase letter" do
    context "with two capitals" do
      let(:word) { "sMI" }

      it "uses title case" do
        expect(output).to eq("Smi")
      end
    end

    context "with one capital" do
      let(:word) { "sM" }

      it "returns it unchanged" do
        expect(output).to eq("sM")
      end
    end

    context "with a Greek word that ends in a sigma" do
      let(:word) { "σΩΣΟΣ" }

      it "uses the final form only for the last sigma" do
        expect(output).to eq("Σωσος")
      end
    end

    context "with two lowercase letters" do
      let(:word) { "smITH" }

      it "returns it unchanged" do
        expect(output).to eq("smITH")
      end
    end

    context "with 'mC' at the start" do
      let(:word) { "mCDONALD" }

      it "capitalizes the letter after the prefix" do
        expect(output).to eq("McDonald")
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
