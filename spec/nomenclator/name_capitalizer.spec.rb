# frozen_string_literal: true

RSpec.describe Nomenclator.const_get(:NameCapitalizer) do
  ##############################################################################
  ## Full names
  ##############################################################################

  describe "Capitalizing full names" do
    let(:output) { Nomenclator.capitalize(text) }

    context "with an all-caps name" do
      let(:text) { "MARY ANN SMITH" }

      it "capitalizes each word" do
        expect(output).to eq("Mary Ann Smith")
      end
    end

    context "with a lowercase name" do
      let(:text) { "mary ann smith" }

      it "capitalizes each word" do
        expect(output).to eq("Mary Ann Smith")
      end
    end

    context "with initials, a particle and a suffix" do
      let(:text) { "TJ DEL ROSARIO JR" }

      it "keeps the initials in capitals" do
        expect(output).to eq("TJ Del Rosario Jr")
      end
    end

    context "with a name in sort order" do
      let(:text) { "SMITH,JOHN A JR" }

      it "keeps the order and punctuation" do
        expect(output).to eq("Smith,John A Jr")
      end
    end

    context "with initials after the last name" do
      let(:text) { "DEL ROSARIO, TJ" }

      it "keeps the initials in capitals" do
        expect(output).to eq("Del Rosario, TJ")
      end
    end

    context "with punctuated initials after the last name" do
      let(:text) { "SMITH, J.R." }

      it "does not read them as a suffix" do
        expect(output).to eq("Smith, J.R.")
      end
    end

    context "with a title, preferred name, suffix and credentials" do
      let(:text) { "DR. ROBERT \"BOB\" JONES JR., MD, PHD" }

      it "keeps every part" do
        expect(output).to eq("Dr. Robert \"Bob\" Jones Jr., MD, PhD")
      end
    end

    context "with a punctuated credential" do
      let(:text) { "JANE SMITH PH.D." }

      it "uses its usual capitalization" do
        expect(output).to eq("Jane Smith Ph.D.")
      end
    end

    context "with a title before a name that is also a title" do
      let(:text) { "DR MD ABDUL KHAN" }

      it "reads the second one as the first name" do
        expect(output).to eq("Dr Md Abdul Khan")
      end
    end

    context "with two titles joined by a word" do
      let(:text) { "MR AND MRS SMITH" }

      it "keeps the connecting word lowercase" do
        expect(output).to eq("Mr and Mrs Smith")
      end
    end

    context "with two title-cased titles joined by a capitalized word" do
      let(:text) { "Mr. And Mrs. Smith" }

      it "changes the connecting word to lowercase" do
        expect(output).to eq("Mr. and Mrs. Smith")
      end
    end

    context "with two titles joined by an ampersand" do
      let(:text) { "MR & MRS SMITH" }

      it "keeps the ampersand" do
        expect(output).to eq("Mr & Mrs Smith")
      end
    end

    context "with two first names joined by a word" do
      let(:text) { "JOHN AND MARY SMITH" }

      it "capitalizes the connecting word" do
        expect(output).to eq("John And Mary Smith")
      end
    end

    context "with a note in parentheses" do
      let(:text) { "ROBERT (D) SMITH" }

      it "keeps the note" do
        expect(output).to eq("Robert (D) Smith")
      end
    end

    context "with a middle name that is also a numeral" do
      let(:text) { "THI VI NGUYEN" }

      it "reads it as a word" do
        expect(output).to eq("Thi Vi Nguyen")
      end
    end

    context "with a numeral after the last name" do
      let(:text) { "JOHN SMITH VI" }

      it "keeps the numeral in capitals" do
        expect(output).to eq("John Smith VI")
      end
    end

    context "with a last name that looks like initials" do
      let(:text) { "AJ NG" }

      it "reads the last name as a word" do
        expect(output).to eq("AJ Ng")
      end
    end

    context "with the same first and last name" do
      let(:text) { "JAMES JAMES" }

      it "capitalizes both" do
        expect(output).to eq("James James")
      end
    end

    context "with title-cased pieces" do
      let(:text) { "Anne-marie O'brien-mcdonald" }

      it "corrects each piece" do
        expect(output).to eq("Anne-Marie O'Brien-McDonald")
      end
    end

    context "with a lowercase particle in a mixed-case name" do
      let(:text) { "Maria de la Cruz" }

      it "returns it unchanged" do
        expect(output).to eq("Maria de la Cruz")
      end
    end

    context "with joined last names" do
      let(:text) { "JUAN GARCIA Y VEGA" }

      it "makes the 'y' lowercase" do
        expect(output).to eq("Juan Garcia y Vega")
      end
    end

    context "with two names joined by '&'" do
      let(:text) { "JOHN & MARY SMITH" }

      it "keeps both names" do
        expect(output).to eq("John & Mary Smith")
      end
    end

    context "with an organization" do
      let(:text) { "SAMPLE FAMILY HOSPITAL" }

      it "capitalizes each word" do
        expect(output).to eq("Sample Family Hospital")
      end
    end

    context "with an organization that starts with two letters" do
      let(:text) { "TJ SERVICES LLC" }

      it "reads them as a word" do
        expect(output).to eq("Tj Services LLC")
      end
    end

    context "with only one word that looks like initials" do
      let(:text) { "TJ" }

      it "reads it as a last name" do
        expect(output).to eq("Tj")
      end
    end

    context "with 'DEL' in both the middle and last names" do
      let(:text) { "MARIA DEL CARMEN DE LA CRUZ" }

      it "starts the last name at the first particle" do
        expect(output).to eq("Maria Del Carmen de la Cruz")
      end
    end

    context "with initials that are the same as the last name" do
      let(:text) { "TJ TJ" }

      it "reads the second word as the last name" do
        expect(output).to eq("TJ Tj")
      end
    end

    context "with initials that are the same as the last name in sort order" do
      let(:text) { "TJ, TJ" }

      it "reads the first word as the last name" do
        expect(output).to eq("Tj, TJ")
      end
    end

    context "with a first name that is the same as the credential" do
      let(:text) { "MD SMITH MD" }

      it "keeps only the credential in capitals" do
        expect(output).to eq("Md Smith MD")
      end
    end

    context "with a suffix and initials that look like it" do
      let(:text) { "SMITH JR, J.R." }

      it "keeps the initials in capitals" do
        expect(output).to eq("Smith Jr, J.R.")
      end
    end

    context "with only a symbol after the last particle" do
      let(:text) { "MARIA VAN DER #" }

      it "capitalizes the particle" do
        expect(output).to eq("Maria Van Der #")
      end
    end

    context "with a symbol" do
      let(:text) { :"JOHN SMITH" }

      it "capitalizes each word" do
        expect(output).to eq("John Smith")
      end
    end
  end

  ##############################################################################
  ## Words that appear in more than one part
  ##############################################################################

  describe "Capitalizing words that appear in more than one part" do
    let(:output) { Nomenclator.capitalize(text) }

    context "with a middle name that is the same as the suffix" do
      let(:text) { "THI VI NGUYEN VI" }

      it "keeps only the suffix in capitals" do
        expect(output).to eq("Thi Vi Nguyen VI")
      end
    end

    context "with initials that are the same as the last name before a credential" do
      let(:text) { "TJ TJ, MD" }

      it "reads the second word as the last name" do
        expect(output).to eq("TJ Tj, MD")
      end
    end

    context "with a last name that is the same as the credential" do
      let(:text) { "JOHN MA, MA" }

      it "keeps only the credential in capitals" do
        expect(output).to eq("John Ma, MA")
      end
    end

    context "with the last name repeated in an organization in parentheses" do
      let(:text) { "JOHN VAN DYKE (VAN DYKE LLC)" }

      it "capitalizes the particle in both" do
        expect(output).to eq("John Van Dyke (Van Dyke LLC)")
      end
    end

    context "with the last name repeated in an organization before it" do
      let(:text) { "(VAN DYKE LLC) JOHN VAN DYKE" }

      it "capitalizes the particle in both" do
        expect(output).to eq("(Van Dyke LLC) John Van Dyke")
      end
    end

    context "with a dash before a last name with a particle" do
      let(:text) { "- VAN DYKE, JOHN" }

      it "reads the particle as the start of the last name" do
        expect(output).to eq("- Van Dyke, John")
      end
    end

    context "with a title after the last name" do
      let(:text) { "SMITH, DR. JOHN" }

      it "reads it as a title" do
        expect(output).to eq("Smith, Dr. John")
      end
    end
  end

  ##############################################################################
  ## Words joined by a period
  ##############################################################################

  describe "Capitalizing words joined by a period" do
    let(:output) { Nomenclator.capitalize(text) }

    context "with a title joined to initials" do
      let(:text) { "MR.TJ SMITH" }

      it "keeps the initials in capitals" do
        expect(output).to eq("Mr.TJ Smith")
      end
    end

    context "with a title joined to a last name" do
      let(:text) { "MR.MCDONALD" }

      it "capitalizes each piece of the last name" do
        expect(output).to eq("Mr.McDonald")
      end
    end

    context "with an initial joined to a last name" do
      let(:text) { "J.MCDONALD" }

      it "capitalizes each piece of the last name" do
        expect(output).to eq("J.McDonald")
      end
    end

    context "with a title joined to a last name with a slash" do
      let(:text) { "DR.SMITH / JONES" }

      it "capitalizes each word" do
        expect(output).to eq("Dr.Smith / Jones")
      end
    end

    context "with a title joined to a lowercase name after a slash" do
      let(:text) { "Mary / Mr.jones" }

      it "capitalizes the name" do
        expect(output).to eq("Mary / Mr.Jones")
      end
    end

    context "with a title joined to a title-cased last name after a slash" do
      let(:text) { "Mary Smith / Dr.Mcdonald" }

      it "adds the second capital" do
        expect(output).to eq("Mary Smith / Dr.McDonald")
      end
    end
  end

  ##############################################################################
  ## Suffixes and credentials
  ##############################################################################

  describe "Capitalizing suffixes and credentials in full names" do
    let(:output) { Nomenclator.capitalize(text) }

    context "with a suffix before the first name" do
      let(:text) { "JR, JOHN" }

      it "reads it as a suffix" do
        expect(output).to eq("Jr, John")
      end
    end

    context "with a lowercase numeral of one letter" do
      let(:text) { "john smith v" }

      it "puts the numeral in capitals" do
        expect(output).to eq("John Smith V")
      end
    end

    context "with a suffix in parentheses" do
      let(:text) { "JOHN SMITH (JR)" }

      it "reads it as a suffix" do
        expect(output).to eq("John Smith (Jr)")
      end
    end

    context "with a suffix that has a period after each letter" do
      let(:text) { "JOHN SMITH J.R." }

      it "keeps both letters in capitals" do
        expect(output).to eq("John Smith J.R.")
      end
    end

    context "with a suffix that is longer than its standard form" do
      let(:text) { "JOHN SMITH JNR" }

      it "reads it as a word" do
        expect(output).to eq("John Smith Jnr")
      end
    end

    context "with a credential that has a space" do
      let(:text) { "JOHN SMITH, PH. D." }

      it "uses its usual capitalization" do
        expect(output).to eq("John Smith, Ph. D.")
      end
    end

    context "with a credential that is longer than its standard form" do
      let(:text) { "JOHN SMITH, ESQUIRE" }

      it "reads it as a word" do
        expect(output).to eq("John Smith, Esquire")
      end
    end

    context "with a Korean credential in decomposed Unicode" do
      let(:text) { "JOHN SMITH, #{'의학박사'.unicode_normalize(:nfd)}" }

      before { Nomenclator.configure { |config| config.add_credentials("의학박사") } }

      it "keeps the credential as it was written" do
        expect(output).to eq("John Smith, #{'의학박사'.unicode_normalize(:nfd)}")
      end
    end

    context "with Korean and Latin letters in a decomposed credential" do
      let(:text) { "john smith, #{'의md'.unicode_normalize(:nfd)}" }

      before { Nomenclator.configure { |config| config.add_credentials("의MD") } }

      it "uses its usual capitalization" do
        expect(output).to eq("John Smith, #{'의MD'.unicode_normalize(:nfd)}")
      end
    end

    context "with a suffix in single quotes" do
      let(:text) { "john smith 'jr.'" }

      it "capitalizes the suffix" do
        expect(output).to eq("John Smith 'Jr.'")
      end
    end

    context "with a numeral in single quotes" do
      let(:text) { "john smith 'iv'" }

      it "makes the numeral uppercase" do
        expect(output).to eq("John Smith 'IV'")
      end
    end

    context "with a lowercase numeral written as one character" do
      let(:text) { "john smith ⅲ" }

      it "makes the numeral uppercase" do
        expect(output).to eq("John Smith Ⅲ")
      end
    end

    context "with an uppercase numeral written as one character" do
      let(:text) { "John Smith Ⅲ" }

      it "keeps the numeral uppercase" do
        expect(output).to eq("John Smith Ⅲ")
      end
    end

    context "with an invisible character inside a suffix" do
      let(:text) { "john smith j\u200Br" }

      it "capitalizes the suffix" do
        expect(output).to eq("John Smith J\u200Br")
      end
    end

    context "with an invisible character inside a suffix that has a period after each letter" do
      let(:text) { "JOHN SMITH J.\u200BR." }

      it "keeps both letters in capitals" do
        expect(output).to eq("John Smith J.\u200BR.")
      end
    end

    context "with a mixed-case suffix that has a period after each letter" do
      let(:text) { "John Smith J.r." }

      it "returns it unchanged" do
        expect(output).to eq("John Smith J.r.")
      end
    end

    context "with an invisible character inside a credential" do
      let(:text) { "JOHN SMITH F\u200BACS" }

      it "keeps the credential uppercase" do
        expect(output).to eq("John Smith F\u200BACS")
      end
    end
  end

  ##############################################################################
  ## Preferred names and notes
  ##############################################################################

  describe "Capitalizing preferred names and notes in full names" do
    let(:output) { Nomenclator.capitalize(text) }

    context "with initials in parentheses" do
      let(:text) { "JOHN (AJ) SMITH" }

      it "keeps the initials in capitals" do
        expect(output).to eq("John (AJ) Smith")
      end
    end

    context "with initials in quotes" do
      let(:text) { "JOHN \"AJ\" SMITH" }

      it "keeps the initials in capitals" do
        expect(output).to eq("John \"AJ\" Smith")
      end
    end

    context "with initials in single quotes" do
      let(:text) { "JOHN 'AJ' SMITH" }

      it "keeps the initials in capitals" do
        expect(output).to eq("John 'AJ' Smith")
      end
    end

    context "with initials in typographic single quotes" do
      let(:text) { "JOHN ‘AJ’ SMITH" }

      it "keeps the initials in capitals" do
        expect(output).to eq("John ‘AJ’ Smith")
      end
    end

    context "with a preferred name that is also a credential" do
      let(:text) { "JOHN SMITH (MD)" }

      it "keeps the letters in capitals" do
        expect(output).to eq("John Smith (MD)")
      end
    end

    context "with a two-letter preferred name" do
      let(:text) { "EDWARD (ED) SMITH" }

      it "reads it as a word" do
        expect(output).to eq("Edward (Ed) Smith")
      end
    end

    context "with a title as the preferred name" do
      let(:text) { "MARY (MRS) SMITH" }

      it "reads it as a word" do
        expect(output).to eq("Mary (Mrs) Smith")
      end
    end

    context "with a note that is an abbreviation" do
      let(:text) { "MARY SMITH (DNR)" }

      it "keeps the letters in capitals" do
        expect(output).to eq("Mary Smith (DNR)")
      end
    end

    context "with initials after an accented first name" do
      let(:text) { "JOSÉ (AJ) SMITH" }

      it "keeps the initials in capitals" do
        expect(output).to eq("José (AJ) Smith")
      end
    end

    context "with initials after an accented preferred name" do
      let(:text) { "JOHN (ÉÉÉÉ) TJ VAN DYKE" }

      it "keeps the initials in capitals" do
        expect(output).to eq("John (Éééé) TJ Van Dyke")
      end
    end

    context "with initials between a preferred name in quotes and the last name" do
      let(:text) { "JOHN \"BOB\" (AJ) SMITH" }

      it "reads the initials as a note" do
        expect(output).to eq("John \"Bob\" (Aj) Smith")
      end
    end

    context "with a note that starts with a two-letter word" do
      let(:text) { "MARY (EX WIFE) SMITH" }

      it "reads it as a word" do
        expect(output).to eq("Mary (Ex Wife) Smith")
      end
    end

    context "with initials before a note" do
      let(:text) { "AJ (DECEASED) SMITH" }

      it "keeps the initials in capitals" do
        expect(output).to eq("AJ (Deceased) Smith")
      end
    end

    context "with initials after a note" do
      let(:text) { "(DECEASED) AJ SMITH" }

      it "keeps the initials in capitals" do
        expect(output).to eq("(Deceased) AJ Smith")
      end
    end

    context "with a parenthesis that is not closed" do
      let(:text) { "JOHN SMITH (VAN DYKE" }

      it "reads the rest as a note" do
        expect(output).to eq("John Smith (Van Dyke")
      end
    end

    context "with a title-cased preferred name in single quotes" do
      let(:text) { "John 'Mcdonald' Smith" }

      it "adds the second capital" do
        expect(output).to eq("John 'McDonald' Smith")
      end
    end

    context "with 'bb' in single quotes" do
      let(:text) { "john 'bb' smith" }

      it "makes the letters uppercase" do
        expect(output).to eq("John 'BB' Smith")
      end
    end

    context "with a title joined to a last name in single quotes" do
      let(:text) { "John Smith ('Dr.smith')" }

      it "capitalizes both words" do
        expect(output).to eq("John Smith ('Dr.Smith')")
      end
    end

    context "with a particle inside a preferred name" do
      let(:text) { "MARY (ANNA DEL CARMEN) SMITH" }

      it "makes the particle lowercase" do
        expect(output).to eq("Mary (Anna del Carmen) Smith")
      end
    end

    context "with a particle as the preferred name before a note" do
      let(:text) { "MARIA (DEL) SMITH (WIFE)" }

      it "capitalizes the preferred name" do
        expect(output).to eq("Maria (Del) Smith (Wife)")
      end
    end
  end

  ##############################################################################
  ## Company abbreviations
  ##############################################################################

  describe "Keeping company abbreviations uppercase" do
    let(:output) { Nomenclator.capitalize(text) }

    context "with 'LLC' in uppercase text" do
      let(:text) { "ACME LLC" }

      it "keeps it uppercase" do
        expect(output).to eq("Acme LLC")
      end
    end

    context "with 'llc' in lowercase text" do
      let(:text) { "JOHN (something llc)" }

      it "makes it uppercase" do
        expect(output).to eq("John (Something LLC)")
      end
    end

    context "with 'Llp' in title-cased text" do
      let(:text) { "Smith & Jones Llp" }

      it "makes it uppercase" do
        expect(output).to eq("Smith & Jones LLP")
      end
    end

    context "with 'PLLC' after a comma" do
      let(:text) { "SMITH DENTAL, PLLC" }

      it "keeps it uppercase" do
        expect(output).to eq("Smith Dental, PLLC")
      end
    end

    context "with a period after 'LLC'" do
      let(:text) { "ACME LLC." }

      it "keeps it uppercase" do
        expect(output).to eq("Acme LLC.")
      end
    end

    context "with a period after 'LLP'" do
      let(:text) { "SMITH LLP." }

      it "keeps it uppercase" do
        expect(output).to eq("Smith LLP.")
      end
    end

    context "with a period after 'PLLC'" do
      let(:text) { "SMITH DENTAL PLLC." }

      it "keeps it uppercase" do
        expect(output).to eq("Smith Dental PLLC.")
      end
    end

    context "with 'LLC' in single quotes" do
      let(:text) { "SMITH 'LLC'" }

      it "keeps it uppercase" do
        expect(output).to eq("Smith 'LLC'")
      end
    end
  end

  ##############################################################################
  ## Last names
  ##############################################################################

  describe "Correcting title-cased last names" do
    let(:output) { Nomenclator.capitalize(text, as: :last_name) }

    context "with 'Mcdonald'" do
      let(:text) { "Mcdonald" }

      it "corrects its capitalization" do
        expect(output).to eq("McDonald")
      end
    end

    context "with 'Garcia-lopez'" do
      let(:text) { "Garcia-lopez" }

      it "corrects its capitalization" do
        expect(output).to eq("Garcia-Lopez")
      end
    end

    context "with 'Smith-mcdonald'" do
      let(:text) { "Smith-mcdonald" }

      it "corrects its capitalization" do
        expect(output).to eq("Smith-McDonald")
      end
    end

    context "with 'O'brien'" do
      let(:text) { "O'brien" }

      it "corrects its capitalization" do
        expect(output).to eq("O'Brien")
      end
    end

    context "with 'D'angelo'" do
      let(:text) { "D'angelo" }

      it "corrects its capitalization" do
        expect(output).to eq("D'Angelo")
      end
    end

    context "with 'D'amico'" do
      let(:text) { "D'amico" }

      it "corrects its capitalization" do
        expect(output).to eq("D'Amico")
      end
    end

    context "with 'Garcia lopez'" do
      let(:text) { "Garcia lopez" }

      it "corrects its capitalization" do
        expect(output).to eq("Garcia Lopez")
      end
    end

    context "with 'Smith Iii'" do
      let(:text) { "Smith Iii" }

      it "corrects its capitalization" do
        expect(output).to eq("Smith III")
      end
    end
  end

  describe "Capitalizing all-caps last names" do
    let(:output) { Nomenclator.capitalize(text, as: :last_name) }

    context "with 'MACERA'" do
      let(:text) { "MACERA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macera")
      end
    end

    context "with 'MACIAS'" do
      let(:text) { "MACIAS" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macias")
      end
    end

    context "with 'MACHADO'" do
      let(:text) { "MACHADO" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machado")
      end
    end

    context "with 'MACEDO'" do
      let(:text) { "MACEDO" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macedo")
      end
    end

    context "with 'MACHUCA'" do
      let(:text) { "MACHUCA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machuca")
      end
    end

    context "with 'DELGADO'" do
      let(:text) { "DELGADO" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Delgado")
      end
    end

    context "with 'LEMIEUX'" do
      let(:text) { "LEMIEUX" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Lemieux")
      end
    end

    context "with 'DUPRE'" do
      let(:text) { "DUPRE" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Dupre")
      end
    end

    context "with 'LEMOINE'" do
      let(:text) { "LEMOINE" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Lemoine")
      end
    end

    context "with 'LAVALLEE'" do
      let(:text) { "LAVALLEE" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Lavallee")
      end
    end

    context "with 'DESJARDINS'" do
      let(:text) { "DESJARDINS" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Desjardins")
      end
    end

    context "with 'NG'" do
      let(:text) { "NG" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Ng")
      end
    end

    context "with 'D'ANGELO'" do
      let(:text) { "D'ANGELO" }

      it "capitalizes each piece" do
        expect(output).to eq("D'Angelo")
      end
    end

    context "with 'D'AMICO'" do
      let(:text) { "D'AMICO" }

      it "capitalizes each piece" do
        expect(output).to eq("D'Amico")
      end
    end

    context "with 'MCDONALD'" do
      let(:text) { "MCDONALD" }

      it "capitalizes each piece" do
        expect(output).to eq("McDonald")
      end
    end

    context "with 'O'BRIEN'" do
      let(:text) { "O'BRIEN" }

      it "capitalizes each piece" do
        expect(output).to eq("O'Brien")
      end
    end

    context "with 'O'CONNOR'" do
      let(:text) { "O'CONNOR" }

      it "capitalizes each piece" do
        expect(output).to eq("O'Connor")
      end
    end

    context "with 'SMITH-JONES'" do
      let(:text) { "SMITH-JONES" }

      it "capitalizes each piece" do
        expect(output).to eq("Smith-Jones")
      end
    end

    context "with 'SMITH-MCDONALD'" do
      let(:text) { "SMITH-MCDONALD" }

      it "capitalizes each piece" do
        expect(output).to eq("Smith-McDonald")
      end
    end

    context "with 'MACDONALD'" do
      let(:text) { "MACDONALD" }

      it "capitalizes each piece" do
        expect(output).to eq("MacDonald")
      end
    end

    context "with 'JOSÉ-MUÑOZ'" do
      let(:text) { "JOSÉ-MUÑOZ" }

      it "capitalizes each piece" do
        expect(output).to eq("José-Muñoz")
      end
    end

    context "with 'ST. JOHN'" do
      let(:text) { "ST. JOHN" }

      it "capitalizes each piece" do
        expect(output).to eq("St. John")
      end
    end

    context "with 'ST CLAIR'" do
      let(:text) { "ST CLAIR" }

      it "capitalizes each piece" do
        expect(output).to eq("St Clair")
      end
    end

    context "with 'MC DONALD'" do
      let(:text) { "MC DONALD" }

      it "capitalizes each piece" do
        expect(output).to eq("Mc Donald")
      end
    end

    context "with 'O BRIEN'" do
      let(:text) { "O BRIEN" }

      it "capitalizes each piece" do
        expect(output).to eq("O Brien")
      end
    end
  end

  describe "Capitalizing particles in last names" do
    let(:output) { Nomenclator.capitalize(text, as: :last_name) }

    context "with one particle" do
      let(:text) { "VAN DYKE" }

      it "capitalizes it" do
        expect(output).to eq("Van Dyke")
      end
    end

    context "with a particle that is lowercase inside a name" do
      let(:text) { "DEL ROSARIO" }

      it "capitalizes it" do
        expect(output).to eq("Del Rosario")
      end
    end

    context "with two particles" do
      let(:text) { "DE LA CRUZ" }

      it "capitalizes only the first one" do
        expect(output).to eq("De la Cruz")
      end
    end

    context "with two particles in a lowercase last name" do
      let(:text) { "de la cruz" }

      it "capitalizes only the first one" do
        expect(output).to eq("De la Cruz")
      end
    end

    context "with a particle after the first word" do
      let(:text) { "GARCIA DE LEON" }

      it "makes it lowercase" do
        expect(output).to eq("Garcia de Leon")
      end
    end

    context "with a lowercase particle in a mixed-case last name" do
      let(:text) { "van Dyke" }

      it "returns it unchanged" do
        expect(output).to eq("van Dyke")
      end
    end

    context "with an invisible character inside a particle" do
      let(:text) { "MARIA D\u200BE LA CRUZ" }

      it "makes the particle lowercase" do
        expect(output).to eq("Maria d\u200Be la Cruz")
      end
    end
  end

  describe "Capitalizing suffixes in last names" do
    let(:output) { Nomenclator.capitalize(text, as: :last_name) }

    context "with a generational suffix" do
      let(:text) { "SMITH JR" }

      it "capitalizes it without adding a period" do
        expect(output).to eq("Smith Jr")
      end
    end

    context "with a numeral" do
      let(:text) { "SMITH III" }

      it "keeps it in capitals" do
        expect(output).to eq("Smith III")
      end
    end

    context "with a numeral that is also a name" do
      let(:text) { "SMITH VI" }

      it "keeps it in capitals" do
        expect(output).to eq("Smith VI")
      end
    end

    context "with only a numeral that is also a name" do
      let(:text) { "VI" }

      it "reads it as a word" do
        expect(output).to eq("Vi")
      end
    end

    context "with a credential" do
      let(:text) { "SMITH MD" }

      it "reads it as a word" do
        expect(output).to eq("Smith Md")
      end
    end

    context "with a title-cased numeral that is also a name" do
      let(:text) { "Smith Vi" }

      it "returns it unchanged" do
        expect(output).to eq("Smith Vi")
      end
    end
  end

  describe "Leaving mixed-case last names alone" do
    let(:output) { Nomenclator.capitalize(text, as: :last_name) }

    context "with 'DeWitt'" do
      let(:text) { "DeWitt" }

      it "returns it unchanged" do
        expect(output).to eq("DeWitt")
      end
    end

    context "with 'LaRue'" do
      let(:text) { "LaRue" }

      it "returns it unchanged" do
        expect(output).to eq("LaRue")
      end
    end

    context "with 'LeRoy'" do
      let(:text) { "LeRoy" }

      it "returns it unchanged" do
        expect(output).to eq("LeRoy")
      end
    end

    context "with 'DeLuca'" do
      let(:text) { "DeLuca" }

      it "returns it unchanged" do
        expect(output).to eq("DeLuca")
      end
    end

    context "with 'DiPietro'" do
      let(:text) { "DiPietro" }

      it "returns it unchanged" do
        expect(output).to eq("DiPietro")
      end
    end

    context "with 'VanMeter'" do
      let(:text) { "VanMeter" }

      it "returns it unchanged" do
        expect(output).to eq("VanMeter")
      end
    end

    context "with 'Macdonald'" do
      let(:text) { "Macdonald" }

      it "returns it unchanged" do
        expect(output).to eq("Macdonald")
      end
    end

    context "with 'Mackenzie'" do
      let(:text) { "Mackenzie" }

      it "returns it unchanged" do
        expect(output).to eq("Mackenzie")
      end
    end

    context "with 'D'Andre'" do
      let(:text) { "D'Andre" }

      it "returns it unchanged" do
        expect(output).to eq("D'Andre")
      end
    end

    context "with 'McDonald'" do
      let(:text) { "McDonald" }

      it "returns it unchanged" do
        expect(output).to eq("McDonald")
      end
    end

    context "with 'de Leon'" do
      let(:text) { "de Leon" }

      it "returns it unchanged" do
        expect(output).to eq("de Leon")
      end
    end
  end

  ##############################################################################
  ## First and middle names
  ##############################################################################

  describe "Correcting title-cased first names" do
    let(:output) { Nomenclator.capitalize(text, as: :first_name) }

    context "with 'Mckenzie'" do
      let(:text) { "Mckenzie" }

      it "corrects its capitalization" do
        expect(output).to eq("McKenzie")
      end
    end

    context "with 'Anne-marie'" do
      let(:text) { "Anne-marie" }

      it "corrects its capitalization" do
        expect(output).to eq("Anne-Marie")
      end
    end

    context "with 'D'andre'" do
      let(:text) { "D'andre" }

      it "corrects its capitalization" do
        expect(output).to eq("D'Andre")
      end
    end
  end

  describe "Capitalizing all-caps first names" do
    let(:output) { Nomenclator.capitalize(text, as: :first_name) }

    context "with 'MACARIA'" do
      let(:text) { "MACARIA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macaria")
      end
    end

    context "with 'MACHIKO'" do
      let(:text) { "MACHIKO" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machiko")
      end
    end

    context "with 'MACIE'" do
      let(:text) { "MACIE" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macie")
      end
    end

    context "with 'MACARIO'" do
      let(:text) { "MACARIO" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Macario")
      end
    end

    context "with 'MACHELLE'" do
      let(:text) { "MACHELLE" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Machelle")
      end
    end

    context "with 'MACKENNA'" do
      let(:text) { "MACKENNA" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Mackenna")
      end
    end

    context "with 'LEROY'" do
      let(:text) { "LEROY" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Leroy")
      end
    end

    context "with 'LAMONT'" do
      let(:text) { "LAMONT" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Lamont")
      end
    end

    context "with 'DEWITT'" do
      let(:text) { "DEWITT" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Dewitt")
      end
    end

    context "with 'VI'" do
      let(:text) { "VI" }

      it "capitalizes only the first letter" do
        expect(output).to eq("Vi")
      end
    end

    context "with 'MCKENZIE'" do
      let(:text) { "MCKENZIE" }

      it "capitalizes each piece" do
        expect(output).to eq("McKenzie")
      end
    end

    context "with 'D'ANDRE'" do
      let(:text) { "D'ANDRE" }

      it "capitalizes each piece" do
        expect(output).to eq("D'Andre")
      end
    end
  end

  describe "Capitalizing first names with more than one word" do
    let(:output) { Nomenclator.capitalize(text, as: :first_name) }

    context "with two words" do
      let(:text) { "MARY ANN" }

      it "capitalizes both" do
        expect(output).to eq("Mary Ann")
      end
    end

    context "with a middle initial" do
      let(:text) { "JOHN A" }

      it "keeps the initial without adding a period" do
        expect(output).to eq("John A")
      end
    end

    context "with a particle inside" do
      let(:text) { "MARIA DEL CARMEN" }

      it "makes it lowercase" do
        expect(output).to eq("Maria del Carmen")
      end
    end

    context "with a note in parentheses" do
      let(:text) { "ROBERT (D)" }

      it "keeps the note" do
        expect(output).to eq("Robert (D)")
      end
    end

    context "with a suffix" do
      let(:text) { "STEVE JR" }

      it "reads it as a word" do
        expect(output).to eq("Steve Jr")
      end
    end

    context "with a numeral" do
      let(:text) { "JOHN III" }

      it "keeps the numeral uppercase" do
        expect(output).to eq("John III")
      end
    end

    context "with only a numeral" do
      let(:text) { "III" }

      it "keeps the numeral uppercase" do
        expect(output).to eq("III")
      end
    end

    context "with a particle in single quotes" do
      let(:text) { "MARIA 'DI' ROSSI" }

      it "capitalizes the particle" do
        expect(output).to eq("Maria 'Di' Rossi")
      end
    end

    context "with a particle in double quotes" do
      let(:text) { "MARIA \"DI\" ROSSI" }

      it "capitalizes the particle" do
        expect(output).to eq("Maria \"Di\" Rossi")
      end
    end

    context "with a particle in typographic double quotes" do
      let(:text) { "MARIA “DI” ROSSI" }

      it "capitalizes the particle" do
        expect(output).to eq("Maria “Di” Rossi")
      end
    end

    context "with a particle before another word in double quotes" do
      let(:text) { "MARIA \"DEL CARMEN\" ROSSI" }

      it "makes the particle lowercase" do
        expect(output).to eq("Maria \"del Carmen\" Rossi")
      end
    end

    context "with a particle after another word in double quotes" do
      let(:text) { "MARIA \"ANNA DEL\" ROSSI" }

      it "makes the particle lowercase" do
        expect(output).to eq("Maria \"Anna del\" Rossi")
      end
    end
  end

  describe "Capitalizing initials" do
    let(:output) { Nomenclator.capitalize(text, as: :first_name) }

    context "with one initial" do
      let(:text) { "J" }

      it "returns it unchanged" do
        expect(output).to eq("J")
      end
    end

    context "with two initials" do
      let(:text) { "TJ" }

      it "returns it unchanged" do
        expect(output).to eq("TJ")
      end
    end

    context "with 'AJ'" do
      let(:text) { "AJ" }

      it "returns it unchanged" do
        expect(output).to eq("AJ")
      end
    end

    context "with lowercase initials" do
      let(:text) { "tj" }

      it "puts them in capitals" do
        expect(output).to eq("TJ")
      end
    end

    context "with punctuated initials" do
      let(:text) { "J.R." }

      it "does not add a space" do
        expect(output).to eq("J.R.")
      end
    end

    context "with initials joined by a typographic hyphen" do
      let(:text) { "j\u2010P." }

      it "puts them in capitals" do
        expect(output).to eq("J\u2010P.")
      end
    end

    context "with an invisible character inside initials" do
      let(:text) { "T\u200BJ" }

      it "keeps the initials in capitals" do
        expect(output).to eq("T\u200BJ")
      end
    end

    context "with initials before a word" do
      let(:text) { "CJ MARIE" }

      it "keeps the initials in capitals" do
        expect(output).to eq("CJ Marie")
      end
    end

    context "with initials that are also a suffix" do
      let(:text) { "JR" }

      it "returns it unchanged" do
        expect(output).to eq("JR")
      end
    end

    context "with a first name that looks like initials" do
      let(:text) { "MD ABDUL" }

      it "reads it as a word" do
        expect(output).to eq("Md Abdul")
      end
    end

    context "with a second word that looks like initials" do
      let(:text) { "SUN EB" }

      it "reads it as a word" do
        expect(output).to eq("Sun Eb")
      end
    end

    context "with a title with a period" do
      let(:text) { "MR." }

      it "reads it as a word" do
        expect(output).to eq("Mr.")
      end
    end

    context "with a title without a period" do
      let(:text) { "MRS" }

      it "reads it as a word" do
        expect(output).to eq("Mrs")
      end
    end
  end

  describe "Leaving mixed-case first names alone" do
    let(:output) { Nomenclator.capitalize(text, as: :first_name) }

    context "with 'LeRoy'" do
      let(:text) { "LeRoy" }

      it "returns it unchanged" do
        expect(output).to eq("LeRoy")
      end
    end

    context "with 'Ka'mari'" do
      let(:text) { "Ka'mari" }

      it "returns it unchanged" do
        expect(output).to eq("Ka'mari")
      end
    end

    context "with 'Tj'" do
      let(:text) { "Tj" }

      it "returns it unchanged" do
        expect(output).to eq("Tj")
      end
    end
  end

  describe "Capitalizing middle names" do
    let(:output) { Nomenclator.capitalize(text, as: :middle_name) }

    context "with a particle before the last word" do
      let(:text) { "DEL CARMEN" }

      it "makes the particle lowercase" do
        expect(output).to eq("del Carmen")
      end
    end

    context "with initials" do
      let(:text) { "TJ" }

      it "returns it unchanged" do
        expect(output).to eq("TJ")
      end
    end
  end

  ##############################################################################
  ## Text that never changes
  ##############################################################################

  describe "Changing only the case of letters" do
    let(:output) { Nomenclator.capitalize(text) }

    context "with more than one space" do
      let(:text) { "MARY  ANN " }

      it "keeps the spacing" do
        expect(output).to eq("Mary  Ann ")
      end
    end

    context "with a line break" do
      let(:text) { "MARY\nANN" }

      it "keeps the line break" do
        expect(output).to eq("Mary\nAnn")
      end
    end

    context "with a control character between words" do
      let(:text) { "JOHN\u0000SMITH" }

      it "keeps the control character" do
        expect(output).to eq("John\u0000Smith")
      end
    end

    context "with a non-breaking space" do
      let(:text) { "MARY\u00A0ANN" }

      it "keeps the space" do
        expect(output).to eq("Mary\u00A0Ann")
      end
    end

    context "with a typographic apostrophe" do
      let(:text) { "MARY O’BRIEN" }

      it "keeps the apostrophe" do
        expect(output).to eq("Mary O’Brien")
      end
    end

    context "with a typographic apostrophe in a title-cased name" do
      let(:text) { "Mary O’brien" }

      it "keeps the apostrophe" do
        expect(output).to eq("Mary O’Brien")
      end
    end

    context "with a typographic hyphen" do
      let(:text) { "ANN SMITH‐JONES" }

      it "keeps the hyphen" do
        expect(output).to eq("Ann Smith‐Jones")
      end
    end

    context "with typographic quotes" do
      let(:text) { "ROBERT “BOB” JONES" }

      it "keeps the quotes" do
        expect(output).to eq("Robert “Bob” Jones")
      end
    end

    context "with a low opening quote" do
      let(:text) { "ROBERT „BOB“ JONES" }

      it "keeps the quotes" do
        expect(output).to eq("Robert „Bob“ Jones")
      end
    end

    context "with a reversed opening quote" do
      let(:text) { "ROBERT ‟BOB” JONES" }

      it "keeps the quotes" do
        expect(output).to eq("Robert ‟Bob” Jones")
      end
    end

    context "with double primes as quotes" do
      let(:text) { "ROBERT ″BOB″ JONES" }

      it "keeps the quotes" do
        expect(output).to eq("Robert ″Bob″ Jones")
      end
    end

    context "with full-width quotes" do
      let(:text) { "ROBERT ＂BOB＂ JONES" }

      it "keeps the quotes" do
        expect(output).to eq("Robert ＂Bob＂ Jones")
      end
    end

    context "with a full-width comma without a space" do
      let(:text) { "SMITH，JOHN" }

      it "keeps the comma" do
        expect(output).to eq("Smith，John")
      end
    end

    context "with an Arabic comma without a space" do
      let(:text) { "SMITH،JOHN" }

      it "keeps the comma" do
        expect(output).to eq("Smith،John")
      end
    end

    context "with an en dash" do
      let(:text) { "ANN SMITH–JONES" }

      it "keeps the dash" do
        expect(output).to eq("Ann Smith–Jones")
      end
    end

    context "with an acute accent as an apostrophe" do
      let(:text) { "ANA D´ANGELO" }

      it "keeps the accent" do
        expect(output).to eq("Ana D´Angelo")
      end
    end

    context "with typographic single quotes" do
      let(:text) { "ROBERT ‘BOB’ JONES" }

      it "keeps the quotes" do
        expect(output).to eq("Robert ‘Bob’ Jones")
      end
    end

    context "with angle quotes" do
      let(:text) { "JOHN «BOB» SMITH" }

      it "keeps the quotes" do
        expect(output).to eq("John «Bob» Smith")
      end
    end

    context "with square brackets" do
      let(:text) { "JOHN [BOB] SMITH" }

      it "keeps the brackets" do
        expect(output).to eq("John [Bob] Smith")
      end
    end

    context "with curly brackets" do
      let(:text) { "JOHN {BOB} SMITH" }

      it "keeps the brackets" do
        expect(output).to eq("John {Bob} Smith")
      end
    end

    context "with a semicolon between words" do
      let(:text) { "SMITH;JOHN" }

      it "keeps the semicolon" do
        expect(output).to eq("Smith;John")
      end
    end

    context "with a 'ß' in an initial" do
      let(:text) { "ß. SMITH" }

      it "keeps the letter" do
        expect(output).to eq("ß. Smith")
      end
    end

    context "with '&' between two names without spaces" do
      let(:text) { "JOHN&MARY SMITH" }

      it "keeps the symbol" do
        expect(output).to eq("John&Mary Smith")
      end
    end

    context "with combining accents" do
      let(:text) { "JOSE\u0301 MUN\u0303OZ" }

      it "keeps the accents separate" do
        expect(output).to eq("Jose\u0301 Mun\u0303oz")
      end
    end

    context "with digits" do
      let(:text) { "JOHN SMITH 2ND" }

      it "keeps the digits" do
        expect(output).to eq("John Smith 2nd")
      end
    end

    context "with only digits" do
      let(:text) { "12345" }

      it "returns it unchanged" do
        expect(output).to eq("12345")
      end
    end

    context "with symbols" do
      let(:text) { "***NO LAST NAME***" }

      it "keeps the symbols" do
        expect(output).to eq("***No Last Name***")
      end
    end

    context "with empty text" do
      let(:text) { "" }

      it "returns it unchanged" do
        expect(output).to eq("")
      end
    end

    context "with only spaces" do
      let(:text) { "  " }

      it "returns it unchanged" do
        expect(output).to eq("  ")
      end
    end
  end

  describe "Capitalizing text that is already capitalized" do
    let(:capitalized_text) { Nomenclator.capitalize(text) }
    let(:output) { Nomenclator.capitalize(capitalized_text) }

    context "with initials, a particle and a suffix" do
      let(:text) { "TJ DE LA CRUZ JR" }

      it "changes nothing" do
        expect(output).to eq(capitalized_text)
      end
    end

    context "with a title and credentials" do
      let(:text) { "DR. ANN MCDONALD, MD, PHD" }

      it "changes nothing" do
        expect(output).to eq(capitalized_text)
      end
    end
  end

  describe "Handling long text" do
    context "with a last name that is repeated many times" do
      let(:text) { "#{'SMITH ' * 5_000}, #{'SMITH ' * 5_000}" }
      let(:output) { Nomenclator.capitalize(text) }

      it "finishes quickly" do
        expect { output }.to finish_within_seconds(0.5)
      end
    end
  end

  describe "Repairing invalid bytes" do
    let(:output) { Nomenclator.capitalize(text) }

    context "with text in another encoding" do
      let(:text) { "ANA MU\xD1OZ" }

      it "converts it to UTF-8" do
        expect(output).to eq("Ana Muñoz")
      end
    end
  end

  ##############################################################################
  ## Options
  ##############################################################################

  describe "Handling the :as option" do
    context "without :as" do
      let(:output) { Nomenclator.capitalize("MARY NG") }

      it "reads the text as a full name" do
        expect(output).to eq("Mary Ng")
      end
    end

    context "when :as is ':full_name'" do
      let(:output) { Nomenclator.capitalize("TJ NG", as: :full_name) }

      it "reads the text as a full name" do
        expect(output).to eq("TJ Ng")
      end
    end

    context "when :as is ':first'" do
      let(:output) { Nomenclator.capitalize("TJ", as: :first) }

      it "reads the text as a first name" do
        expect(output).to eq("TJ")
      end
    end

    context "when :as is ':given'" do
      let(:output) { Nomenclator.capitalize("TJ", as: :given) }

      it "reads the text as a first name" do
        expect(output).to eq("TJ")
      end
    end

    context "when :as is ':given_name'" do
      let(:output) { Nomenclator.capitalize("TJ", as: :given_name) }

      it "reads the text as a first name" do
        expect(output).to eq("TJ")
      end
    end

    context "when :as is ':forename'" do
      let(:output) { Nomenclator.capitalize("TJ", as: :forename) }

      it "reads the text as a first name" do
        expect(output).to eq("TJ")
      end
    end

    context "when :as is ':middle'" do
      let(:output) { Nomenclator.capitalize("DEL CARMEN", as: :middle) }

      it "reads the text as a middle name" do
        expect(output).to eq("del Carmen")
      end
    end

    context "when :as is ':last'" do
      let(:output) { Nomenclator.capitalize("NG", as: :last) }

      it "reads the text as a last name" do
        expect(output).to eq("Ng")
      end
    end

    context "when :as is ':surname'" do
      let(:output) { Nomenclator.capitalize("NG", as: :surname) }

      it "reads the text as a last name" do
        expect(output).to eq("Ng")
      end
    end

    context "when :as is a part that cannot be capitalized" do
      let(:output) { Nomenclator.capitalize("DR", as: :titles) }

      it "raises an ArgumentError exception" do
        expect { output }.to raise_error(ArgumentError, "Unknown name part: :titles")
      end
    end
  end
end
