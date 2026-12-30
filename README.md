# Nomenclator

A Ruby gem that parses, formats, validates and compares person names. (Ported from Kinn::Nomenclator)

## Requirements

- Ruby >= 3.3

## Installation

Add this line to your application's Gemfile:

```ruby
gem "nomenclator"
```

And then execute:

```bash
bundle install
```

## Usage

### Parsing

```ruby
name = Nomenclator.parse("SMITH,JOHN A JR")

name.first_name  # => "John"
name.middle_name # => "A."
name.last_name   # => "Smith"
name.name_suffix # => "Jr."
name.raw_input   # => "SMITH,JOHN A JR"
```

The parts also go by other names, for reading and wherever a part is named: `parse_fields`, `PersonName.new`, the `mapping` of `nomenclates` and `composition_options` and the configured `weights`.

| Part             | Aliases                                    |
| ---------------- | ------------------------------------------ |
| `first_name`     | `first`, `given`, `given_name`, `forename` |
| `preferred_name` | `preferred`, `nickname`, `given_informal`  |
| `middle_name`    | `middle`, `given2`                         |
| `last_name`      | `last`, `surname`                          |
| `name_suffix`    | `suffix`, `generation`                     |
| `credentials`    | `title_suffix`                             |

`given`, `given_informal`, `given2`, `surname` and `generation` follow the field names in the [Unicode standard for person names](https://www.unicode.org/reports/tr35/tr35-personNames.html), with an underscore in place of the hyphen in `given-informal`.

A one-word name is read as a last name, and `incomplete?` is true.

Titles, credentials and preferred names are read too:

```ruby
name = Nomenclator.parse('Dr. Robert "Bob" Jones Jr., MD, PhD')

name.titles         # => ["Dr."]
name.first_name     # => "Robert"
name.preferred_name # => "Bob"
name.last_name      # => "Jones"
name.name_suffix    # => "Jr."
name.credentials    # => ["MD", "PhD"]
```

A preferred name can be in quotes or parentheses, and the one in quotes is used when there are both. Common notes, relationships, pronouns and single letters, such as "(deceased)", "(veteran)", "(twin)", "(son)", "(she/her)", "(d)" or "(née Jones)", are left out. A note that is not recognized is read as a preferred name. A suffix in quotes or parentheses, such as "(Jr)", is read as the suffix.

An organization or trust in parentheses or quotes is left out too, so "JOHN SMITH (ACME LLC)" is read as "John Smith". `raw_input` still has it. When there is nothing else, as in "(ACME LLC)", the text is kept as the last name.

Brackets, semicolons, backslashes, ellipses, exclamation marks and question marks are never part of a name, so they are replaced with a space. "JOHN [BOB] SMITH" is read as "John Bob Smith". Other symbols, such as "*" and "#", are kept because they [mark a bad entry](#bad-text-and-placeholders).

Only known titles and credentials are recognized. An unknown one is read as part of the name, so add any others you use in the [configuration](#configuration).

Some titles are also first names. "Deacon", "Elder", "Gen", "General", "Hon", "Justice", "Lady", "Lord", "Maj" and "Sen" are only read as titles with a period, such as "Hon. Marie Smith". Use `add_titles` to also read one as a title before a full name without a period, such as "Justice Marie Smith".

### Separate fields

Use `parse_fields` for names that are stored in separate columns:

```ruby
name = Nomenclator.parse_fields(first_name: "JOHN A", last_name: "SMITH JR")

name.first_name  # => "John"
name.middle_name # => "A."
name.last_name   # => "Smith"
name.name_suffix # => "Jr."
```

- A suffix, title, credential or preferred name inside a name field moves to its own part, and so does a credential in the `name_suffix` field. A value in the `name_suffix` or `preferred_name` field wins over one found in a name.
- A field with only one word is kept as a name, so `first_name: "JR"` is read as the initials "J. R.". Two-letter words that are often names, such as "OM" or "AH", stay whole, and so does "MD" at the start of the first name, as in "MD ABDUL". A middle name of a vowel and a consonant stays whole too, so "SUN EB" has the middle name "Eb". The exceptions are a `middle_name` or `last_name` that is only a suffix, such as "JR" or "III", which moves to `name_suffix`, or a `first_name` that is only a title, such as "MR" or "Mrs", which moves to `titles`. Without a last name, the name is incomplete.
- Extra words in `first_name` become the middle name, unless `middle_name` has a value.
- A blank field stays blank. `parse_fields(first_name: "John A", last_name: nil)` has no last name, so it is incomplete and not matchable.
- "-", "N/A", "None", "Null" and "Unk" count as blank in the `preferred_name`, `middle_name` and `name_suffix` fields. So do "Unknown" as a `preferred_name`, "Unknown", "NMN" and "NMI" as a `middle_name`, and "Unknown", "NA" and "Nil" as a `name_suffix`.
- Permitted Rails params work too.

Use `PersonName.new` when the parts are already clean:

```ruby
name = Nomenclator::PersonName.new(first_name: "Mary Ann", last_name: "Smith Jones")
```

It never splits a part or changes its capitalization, but it still cleans up whitespace, Unicode, punctuation and suffixes.

Both accept `titles`, `first_name`, `preferred_name`, `middle_name`, `last_name`, `name_suffix` and `credentials`, with symbols or strings as keys. Anything that is not a hash, such as `nil`, raises an `ArgumentError`, and so does an unknown key.

### Capitalization

Use `capitalize` to correct the capitalization of a name without splitting it or changing anything else:

```ruby
Nomenclator.capitalize("TJ DEL ROSARIO JR")            # => "TJ Del Rosario Jr"
Nomenclator.capitalize("SMITH,JOHN A JR")              # => "Smith,John A Jr"
Nomenclator.capitalize("MARY ANN", as: :first_name)    # => "Mary Ann"
Nomenclator.capitalize("TJ", as: :first_name)          # => "TJ"
Nomenclator.capitalize("NG", as: :last_name)           # => "Ng"
Nomenclator.capitalize("Smith-mcdonald", as: :last)    # => "Smith-McDonald"
Nomenclator.capitalize("JR", as: :name_suffix)         # => "Jr"
```

Each part that `as` accepts also has a class with the same `capitalize`:

```ruby
Nomenclator::FirstName.capitalize("KINNELL")           # => "Kinnell"
Nomenclator::LastName.capitalize("MACARTHUR")          # => "MacArthur"
```

The classes are `FullName`, `FirstName`, `PreferredName`, `MiddleName`, `LastName` and `NameSuffix`.

- `as` is `:full_name`, `:first_name`, `:preferred_name`, `:middle_name`, `:last_name`, `:name_suffix` or one of their [aliases](#parsing). The default is `:full_name`. Anything else raises an `ArgumentError`.
- Only the case of letters changes. Spaces, punctuation, digits, accents and typographic apostrophes stay as they are. Text with invalid bytes is repaired first, as `parse` does.
- `nil` returns `nil`.
- With `as: :name_suffix`, a suffix that is not recognized is kept as written, so "JR., ESQ" becomes "Jr., ESQ". Lowercase initials with periods are the exception, so "j.d." becomes "J.D."
- Mixed-case words are kept as written, such as "DeShawn", "LaRue" and "Macdonald". The exceptions are a lowercase letter after "Mc", "O'" or "D'", a lowercase word after a hyphen and [stray capitals](#stray-capitals), so "Mcdonald" becomes "McDonald", "Anne-marie" becomes "Anne-Marie" and "JOhn" becomes "John". A lowercase particle after a hyphen is kept, as in "Garcia-de la Cruz".
- Every particle that starts a last name is capitalized when the text is in a single case or in sentence case, so "VAN DYKE" becomes "Van Dyke", and "DE LA CRUZ" and "De la cruz" become "De La Cruz". The same goes for the particles that start the second half of a hyphenated last name, as in "Garcia-De La Cruz". Particles after another name word are lowercase, as in "Garcia de la Cruz" and "Maria del Carmen".
- In any other mixed-case text, particles are kept as written, as in "de la Cruz" and "De la Cruz". All-caps ones are corrected, so "DE LA Cruz" becomes "De La Cruz" and "Garcia-DE LA Cruz" becomes "Garcia-De La Cruz".
- When the text is in a single case or its [stray capitals](#stray-capitals) are corrected, a name that starts with "Mac" gets a second capital only if it usually has one, such as "MacDonald" and "MacGregor", but not "Macias" or "Mackenzie". When the next letter is a vowel, "C" or "H", only well-known last names get it, so "MACARTHUR" becomes "MacArthur" as a last name and "Macarthur" as a first name, and "MACOMB" becomes "Macomb". The names of organizations follow the same rule, so "MACHINE SHOP LLC" becomes "Machine Shop LLC". Names with "J", "K", "X", "Y" or "Z" next never get it.
- In a full name, "and" between two titles is lowercase, so "MR AND MRS SMITH" becomes "Mr and Mrs Smith".

`normalize`, `parse` and `parse_fields` follow these rules too.

A full name is read with `parse` to find its parts, so pass `as` when you know the part. Without it, one word is read as a last name, and "TJ" becomes "Tj". Credentials keep their usual capitalization only in a full name, so "SMITH MD" becomes "Smith Md" as a last name. "LLC", "LLP" and "PLLC" are always uppercase, but other words in an organization name are capitalized one by one, so "UNIVERSITY OF UTAH" becomes "University Of Utah". An organization name keeps its stray capitals and only the first of its particles is capitalized, as in "De la Cruz Foundation".

#### Stray capitals

Capitals that look like typing mistakes are corrected in each word, and in each piece of a hyphenated word:

| Capitals                                                                                             | Example             | Becomes             |
| ---------------------------------------------------------------------------------------------------- | ------------------- | ------------------- |
| Two or more after "Mc", "O'" or "D'", or "MC" at the start of a mixed-case word                      | "McDONALD", "MCCoy" | "McDonald", "McCoy" |
| An all-caps piece of three or more letters, except Roman numerals, "LLC", "LLP" and "PLLC"           | "SMITH-Jones"       | "Smith-Jones"       |
| An all-caps particle, except ones that are also names, such as "AL"                                  | "De-LA Cruz"        | "De-La Cruz"        |
| Two or more at the start, or any at the end, of a known first name                                   | "WIlliam", "JohN"   | "William", "John"   |
| Two at the start that are the same letter                                                            | "LLoyd"             | "Lloyd"             |
| Two at the start that are a consonant other than "D" and a vowel, in a word of at least four letters | "HIll"              | "Hill"              |
| Three or more at the start, when they outnumber the lowercase letters                                | "SMIth"             | "Smith"             |
| Every letter except the first                                                                        | "jOHN"              | "John"              |

Known first names are the ones in `preferred_names.yml`, `spelling_variants.yml` and `complete_first_names.yml`, and any added with `add_preferred_names` or `replace_preferred_names`.

Capitals that could be deliberate are kept, such as "OBrien", "DAngelo", "DJuan", "TJay", "KLee", "JTSmith", "SmithJR", "McDOnaldJR", "RandyP" and "IIIrd". Some mistakes look the same and are kept too, such as "SMith" and "SChumacher".

### Normalization

Use `normalize` to clean up a name or one of its parts before storing or comparing the text:

```ruby
Nomenclator.normalize("  SMITH,JOHN  A JR ")         # => "Smith,John A Jr"
Nomenclator.normalize("O’BRIEN", as: :last_name)     # => "O'Brien"
Nomenclator.normalize("JR", as: :name_suffix)        # => "Jr."
Nomenclator.normalize("", as: :first_name)           # => nil
```

The same classes have `normalize` too:

```ruby
Nomenclator::FirstName.normalize("KINNELL")          # => "Kinnell"
Nomenclator::LastName.normalize("O’BRIEN")           # => "O'Brien"
Nomenclator::NameSuffix.normalize("JR")              # => "Jr."
```

| Method       | Returns                         | Changes                                                                                        |
| ------------ | ------------------------------- | ---------------------------------------------------------------------------------------------- |
| `capitalize` | Text                            | Only the case of letters                                                                       |
| `normalize`  | Text, or `nil` when it is empty | Case, whitespace, Unicode, punctuation, and the form of a suffix with `as: :name_suffix`       |
| `parse`      | A `PersonName`                  | Splits the name into parts                                                                     |

- `as` is `:full_name`, `:first_name`, `:preferred_name`, `:middle_name`, `:last_name`, `:name_suffix` or one of their [aliases](#parsing). The default is `:full_name`. Anything else raises an `ArgumentError`.
- The order of a full name stays as it is, and so do its commas, periods and parentheses. For "John A. Smith Jr.", use `Nomenclator.parse("SMITH,JOHN A JR").full_name`.
- The capitalization follows the rules of `capitalize`, except that an organization name keeps its own.
- Quotes and dashes become plain ones, and the [punctuation that is never part of a name](#parsing) becomes a space, so "JOHN [BOB] SMITH" becomes "John Bob Smith".
- No words are left out, so "JOHN SMITH (ACME LLC)" becomes "John Smith (Acme LLC)".

For Active Record columns, see [Normalizing columns](#normalizing-columns).

### Formats

```ruby
name = Nomenclator::PersonName.new({
  titles: ["Dr."],
  first_name: "John",
  preferred_name: "Jack",
  middle_name: "Andrew B.",
  last_name: "Smith",
  name_suffix: "Jr.",
  credentials: ["MD"],
})
```

| Method                         | Output                                                                                                                                                                             | Notes                                                  |
| ------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------ |
| `full_name`                    | `John Andrew B. Smith Jr.`                                                                                                                                                         | Leaves out titles, preferred name and credentials      |
| `to_s`                         | `John Andrew B. Smith Jr.`                                                                                                                                                         | Alias for `full_name`                                  |
| `formal_name`                  | `Dr. John Andrew B. Smith Jr., MD`                                                                                                                                                 | Includes titles and credentials                        |
| `preferred_name_and_last_name` | `Jack Smith`                                                                                                                                                                       | Uses the first name without a preferred name           |
| `salutation(:formal)`          | `Dr. Smith`                                                                                                                                                                        | Full name without a title, never guesses one           |
| `salutation(:informal)`        | `Jack`                                                                                                                                                                             | Uses the first name without a preferred name           |
| `first_name_and_last_name`     | `John Smith`                                                                                                                                                                       | Leaves out the middle name and suffix                  |
| `sortable_name`                | `Smith, John Andrew B., Jr.`                                                                                                                                                       | Puts the last name first and the suffix last           |
| `initials`                     | `JABS`                                                                                                                                                                             | Accepts a `delimiter`, see below                       |
| `middle_initial`               | `A`                                                                                                                                                                                | First middle initial only, `nil` without a middle name |
| `middle_initials`              | `AB`                                                                                                                                                                               | Every middle initial, `nil` without a middle name      |
| `to_h`                         | `{titles: ["Dr."], first_name: "John", preferred_name: "Jack", middle_name: "Andrew B.", last_name: "Smith", name_suffix: "Jr.", credentials: ["MD"]}`                             | Every part, with symbol keys                           |
| `as_json`                      | `{"titles" => ["Dr."], "first_name" => "John", "preferred_name" => "Jack", "middle_name" => "Andrew B.", "last_name" => "Smith", "name_suffix" => "Jr.", "credentials" => ["MD"]}` | Every part, with string keys                           |

`initials(delimiter: :dots)` returns `J.A.B.S.`, `:spaces` returns `J A B S` and `:dots_and_spaces` returns `J. A. B. S.`. Any text goes between the letters, so `delimiter: "-"` returns `J-A-B-S`.

`format_as` fills in a template for any other layout. Any other values can be passed after the template. A value for a name part is only used when that part is blank, and a blank part without one is left empty. Spaces and punctuation in the template always stay:

```ruby
name.format_as("%{last_name}, %{first_name}")                         # => "Smith, John"
name.format_as("%{first_name} <%{email}>", email: "john@example.com") # => "John <john@example.com>"
```

`to_ascii` returns a copy with accented and special Latin letters converted to ASCII, so "José Núñez" becomes "Jose Nunez". Other scripts are left as they are.

### Bad text and placeholders

`parse` never raises. `parse!` raises `Nomenclator::InvalidNameError` when the name is rejected.

```ruby
name = Nomenclator.parse("12345")

name.valid? # => false
name.issues # => [:non_name_content]
```

A name can be fine to store but unsafe to compare, so there are separate checks:

- `valid?` is false when the name is rejected.
- `blank?` is true when there is no name, as with "" or "N/A".
- `review_required?` is true when a valid name has an issue.
- `matchable?` is false when the name must not be compared with others.

| Issue                   | Example                                                                 | `valid?` | `matchable?` |
| ----------------------- | ----------------------------------------------------------------------- | -------- | ------------ |
| `:blank_name`           | "", "-", "N/A"                                                          | No       | No           |
| `:non_name_content`     | "12345", "foo@example.com", emoji and symbols                           | No       | No           |
| `:placeholder_name`     | "Unknown", "Not Given", "FNU Smith", "John Unk", "Patient Smith"        | No       | No           |
| `:test_record`          | "Test Person", "DO NOT USE"                                             | No       | No           |
| `:name_too_long`        | Over 255 characters                                                     | No       | No           |
| `:organization_name`    | "Acme LLC"                                                              | No       | No           |
| `:incomplete_name`      | "Smith"                                                                 | Yes      | No           |
| `:newborn_placeholder`  | "Baby Boy Smith", "SMITH, MARY BABY BOY", "INFANTBOY SMITH", "NB SMITH" | Yes      | No           |
| `:multiple_people`      | "John & Mary Smith", "Juan y Maria Garcia"                              | Yes      | No           |
| `:possible_placeholder` | "John Doe"                                                              | Yes      | Yes          |

Unknown suffixes are checked for `:non_name_content` too. Titles and credentials are not, because real ones can contain digits, but every part counts toward the 255 characters.

#### Organizations

Nomenclator expects the names of people. If your records can also be organizations, check the type of the record first and only pass on the people.

As a safeguard, a name that contains a word such as "LLC", "Inc", "Foundation" or "University" is rejected with `:organization_name`, and its text is kept as it is. Organizations without such a word cannot be told apart from people, so "Morgan Stanley" and "Wells Fargo" are read as people. Use `add_flagged_phrases` and `remove_flagged_phrases` in the [configuration](#configuration) to change the words.

### Comparing names

```ruby
name = Nomenclator.parse("Bob Jones")
other_name = Nomenclator.parse("Robert Jones")

comparison = name.compare(other_name)
comparison.level       # => :likely
comparison.score       # => 0.9529
comparison.reasons     # => [:preferred_name]
comparison.part_scores # => {last_name: 1.0, first_name: 0.9}

name.match?(other_name)                        # => true
name.match?(other_name, minimum_level: :exact) # => false
name.match?(other_name, minimum_score: 0.99)   # => false
```

`match?` needs a `:likely` match unless `minimum_level` says otherwise. `minimum_score` is checked as well as the level, so a score below 0.85 only makes a difference with `minimum_level: :possible`. `comparison.qualifies?` takes the same options.

Some short names belong mostly to one first name. "Jeff" and "Jeffrey" are `:likely`, but "Jeff" and "Jefferson" are only `:possible`. In the same way, "Jon" and "Jonathan" are `:likely`, but "Jon" and "John" are only `:possible`. Short names that are often names of their own, such as "Lynn" for "Carolyn" or "Shelly" for "Michelle", are only `:possible` too. Use `add_preferred_names` to make a pair `:likely`, which leaves the other pairs as they were.

Two different preferred names for the same first name, such as "Betty" and "Liz" or "Bill" and "Billy", are only `:possible`, because they are often two people in the same family. Two spellings of one, such as "Kathy" and "Cathy", are `:likely`.

A name's own preferred name is only `:likely` when it is a known one for that first name, such as "Robert (Bob) Jones" and "Bob Jones". Any other one could be a note, a spouse or a former last name, so "John Smith (Mary)" and "Mary Smith" are only `:possible`. It makes no difference whether it is in parentheses, in quotes or in the `preferred_name` field.

Last names that are spelled almost the same, such as "Smith" and "Smyth" or "Johnson" and "Johnsen", are `:possible`. Each word is scored with [Jaro-Winkler](https://github.com/tonytonyjan/jaro_winkler) and needs at least 0.88. Words shorter than four letters have to be identical. The names are `:none` when anything else would also limit them to `:possible`, such as an initial or an ambiguous preferred name as the first name, different middle initials, a suffix on only one name, or "Mr." and "Mrs.". First names are never matched this way, because "Daniel" and "Danielle" look more alike than "Brian" and "Bryan".

Different last names can be this close too, such as "Martin" and "Martinez", "Chen" and "Cheng", "Williams" and "Williamson" or "Hernandez" and "Fernandez", so `match?` with `minimum_level: :possible` is true for "Jose Martin" and "Jose Martinez".

Names that lost their last one to three letters, such as "Montgome" for "Montgomery" or "Elizabet" for "Elizabeth", are `:possible` too:

- At least six letters have to be left when one is missing, eight when two are missing and ten when three are missing.
- In a double last name, only the second half can be truncated, and two letters of it are enough, such as "Smith-Jo" for "Smith-Jones".
- A first or middle name that is complete is never treated as truncated, so "Daniel" and "Danielle" are `:none`. The complete names are the ones in `preferred_names.yml`, `spelling_variants.yml` and `complete_first_names.yml`, and any added with `add_preferred_names` or `replace_preferred_names`.
- A truncated first or last name is `:none` when anything else would also limit the names to `:possible`, as with similar last names. A truncated middle name counts the same as a different one, and only the reason says that it was truncated.

A name match only suggests that two records may be the same person. Confirm it with something else, such as a date of birth.

| Level             | Default score | Example                                                                |
| ----------------- | ------------- | ---------------------------------------------------------------------- |
| `:exact`          | 1.0           | "GARCIA, JOSE" and "José García", "Dr. Ann Lee, MD" and "Ann Lee"      |
| `:likely`         | 0.85 to 0.99  | "Bob Jones" and "Robert Jones", "John A. Smith" and "John Smith"       |
| `:possible`       | 0.75 to 0.84  | "J. Smith" and "John Smith", "John Smith" and "John Smyth"             |
| `:none`           | Below 0.75    | "John Smith Jr." and "John Smith Sr.", "Daniel Lee" and "Danielle Lee" |
| `:not_comparable` | `nil`         | "Baby Boy Smith" and "Baby Boy Smith"                                  |

Credentials are ignored, and so are titles unless one is for a man and the other is for a woman, such as "Mr." and "Mrs.". The suffixes "I" and "Sr." count as the same. `:exact` means the names agree, not that they are specific: "J. Smith" and "J. Smith" are exact. When names are not comparable, the score is `nil` and the reasons are the issues that make them unmatchable.

| Reason                      | Highest level | Meaning                                                                                                                                                                                                       |
| --------------------------- | ------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `:spelling_variant`         | `:likely`     | "Catherine" and "Katherine"                                                                                                                                                                                   |
| `:preferred_name`           | `:likely`     | "Bob" and "Robert", or a name's own preferred name when it is a known one for the first name                                                                                                                  |
| `:middle_name_missing`      | `:likely`     | One name has fewer middle names                                                                                                                                                                               |
| `:middle_initial`           | `:likely`     | "A." and "Andrew", or another spelling                                                                                                                                                                        |
| `:ambiguous_preferred_name` | `:possible`   | Shared by different first names, such as "Pat" or "DJ", often a name of its own, such as "Lynn", two different ones for the same first name, such as "Betty" and "Liz", or not a known one for the first name |
| `:first_initial`            | `:possible`   | "J." and "John"                                                                                                                                                                                               |
| `:middle_name_conflict`     | `:possible`   | "A." and "B.", or "A. B." and "Brian"                                                                                                                                                                         |
| `:partial_last_name`        | `:possible`   | "Smith-Jones" and "Jones"                                                                                                                                                                                     |
| `:similar_last_name`        | `:possible`   | "Smith" and "Smyth", or another spelling that is close enough                                                                                                                                                 |
| `:truncated_last_name`      | `:possible`   | "Montgome" and "Montgomery", or "Smith-Jo" and "Smith-Jones"                                                                                                                                                  |
| `:truncated_first_name`     | `:possible`   | "Elizabet" and "Elizabeth"                                                                                                                                                                                    |
| `:truncated_middle_name`    | `:possible`   | "Elizabet" and "Elizabeth" as middle names                                                                                                                                                                    |
| `:name_suffix_missing`      | `:possible`   | Only one name has a suffix                                                                                                                                                                                    |
| `:title_conflict`           | `:possible`   | "Mr." and "Mrs."                                                                                                                                                                                              |
| `:first_name_conflict`      | `:none`       | Different first names                                                                                                                                                                                         |
| `:last_name_conflict`       | `:none`       | Different last names                                                                                                                                                                                          |
| `:name_suffix_conflict`     | `:none`       | "Jr." and "Sr."                                                                                                                                                                                               |

### Match key

`match_key` is made from the last name and the first word of the first name, without case, accents or punctuation. Accents are only ignored on Latin letters. Order, middle names, suffixes, titles and credentials do not change it. Use it to find candidates, not to decide that two names match. It is `nil` when the name is not matchable.

It does not find preferred names, initials, similar last names, such as "Smith" and "Smyth", or truncated names, such as "Montgome" and "Montgomery", and it differs when two spellings are read as different parts:

- "Mary-Ann Smith" and "Mary Ann Smith", because "Ann" is read as a middle name in the second one, even though `compare` finds them `:exact`.
- "TJ Smith" and "Tj Smith", because only the first one is read as the initials "T. J.", even though `compare` finds them `:exact`.
- "john ben smith" and "John Ben Smith", because a lowercase "ben" is read as the start of the last name.
- "JOHN SMITH MA" and "John Smith MA", because "MA" is read as a last name when the whole name is in capitals.

```ruby
Nomenclator.parse("O'Brien, JOSÉ").match_key # => "obrien jose"
Nomenclator.parse("Jose OBrien").match_key   # => "obrien jose"
```

### Equality and privacy

Names are immutable. `==` is true only when every part is identical, so "Bob Jones" is not equal to "Robert Jones". `inspect` returns `#<PersonName [FILTERED]>` to keep names out of logs.

## Active Record

`nomenclates` builds one Person Name from several columns:

```ruby
class Account < ApplicationRecord
  include Nomenclator::Model

  nomenclates :owner_name, mapping: {
    first_name: :owner_fname,
    last_name: :owner_lname,
  }

  normalizes :owner_fname, with: Nomenclator.normalizer_for(:first_name)
  normalizes :owner_lname, with: Nomenclator.normalizer_for(:last_name)

  validates :owner_name, person_name: true
end

account = Account.create!(owner_name: "SMITH,JOHN")
account.owner_lname                # => "Smith"
account.owner_name.full_name       # => "John Smith"
Account.where(owner_name: account.owner_name)
```

Each line works without the others. Rails 7.2 to 8.1 are supported.

| Option      | Default                                                                                       | Purpose                                                          |
| ----------- | --------------------------------------------------------------------------------------------- | ---------------------------------------------------------------- |
| `mapping`   | `first_name`, `middle_name`, `last_name` and `name_suffix`, each to the column with that name | Connects name parts or their [aliases](#parsing) to columns      |
| `allow_nil` | `true`                                                                                        | Returns `nil` instead of a blank name when every column is `nil` |

A `mapping` replaces the default one, so list every column the model has. Call `nomenclates` once for each name on the model. With `allow_nil: false`, a record always has a `PersonName`, so `account.owner_name.incomplete?` is safe to call without checking for `nil`.

- A name can be assigned as text, a hash of parts or a `PersonName`. Assigning a blank value clears every column. Assigning `nil` does too, but with `allow_nil: false` Rails raises a `NoMethodError` instead.
- Columns are read with `parse_fields`, so untidy text such as "SMITH JR" loads as a clean name. `where` compares the stored text, so it only finds those rows after they are saved with clean values.
- `where` needs a `PersonName`, so use `Nomenclator.parse` for text.
- The name is built again when one of its columns changes.
- A first name of several words is split when it is read back without a middle name. `PersonName.new(first_name: "Mary Ann", last_name: "Smith")` loads with the first name "Mary" and the middle name "Ann", so it is not equal to the name that was assigned, and `where` with the loaded name does not find the row.
- Parts without a column are not saved. The Account above loses middle names and suffixes.
- `titles` and `credentials` hold lists, so they cannot be mapped to a column.
- When a column holds empty text, such as `""` from a form, the record returns a blank `PersonName` even with `allow_nil: true`. `blank?` is true for it, so `account.owner_name.present?` works.

### Validating names

`include Nomenclator::Model` also adds two validators. They work in form objects that include `ActiveModel::Model` too.

```ruby
validates :owner_name, person_name: true
validates :owner_name, person_name: { also_reject: [:incomplete_name] }
validates :owner_fname, name_part: { as: :first_name }
```

- `person_name` checks a whole name, as a `PersonName` or as text. It adds an error for each [issue](#bad-text-and-placeholders) that makes the name invalid.
- `name_part` checks one column. `as` can be left out when the attribute is named like the part. It cannot see problems that take two columns, such as "Baby" and "Boy", so prefer `person_name` where there is a whole name. Words that are only placeholders as a whole name, such as "Blank" and "Nil", are accepted, because they are also real names. Empty text is accepted, and so are values that count as blank in [separate fields](#separate-fields), such as "N/A" as a middle name.
- `also_reject` lists other issues to reject, such as `:incomplete_name` or `:multiple_people`.
- `if`, `on`, `allow_blank` and `message` work as usual.

`person_name` accepts `nil` but rejects a blank name. To require a name and get only one error when it is blank, use both:

```ruby
validates :owner_name, presence: true, person_name: { allow_blank: true }
```

The error type is the issue, such as `:placeholder_name`. The messages are in English. To change or translate them, add the issue under `errors.messages` in the app's own locale file:

```yaml
en:
  errors:
    messages:
      placeholder_name: is not a real name
```

### Normalizing columns

`normalizer_for` returns a normalizer for the `normalizes` method of Rails. It takes the same parts as `as` in [`normalize`](#normalization) and follows the same rules:

| Column        | Before         | After          |
| ------------- | -------------- | -------------- |
| `first_name`  | `" MARY  ANN"` | `Mary Ann`     |
| `last_name`   | `O’BRIEN`      | `O'Brien`      |
| `last_name`   | `SMITH JR`     | `Smith Jr`     |
| `name_suffix` | `JR`           | `Jr.`          |
| `full_name`   | `MARY LEE, MD` | `Mary Lee, MD` |
| Any           | `""`           | `nil`          |

It never moves text to another column, so "SMITH JR" stays in `last_name`, but `owner_name` still reads the suffix from it.

Rails normalizes the values in `where` too, so `where(owner_lname: "SMITH")` looks for "Smith" and misses rows that are still stored as "SMITH". Update the existing rows after adding a normalizer:

```ruby
Account.find_each do |account|
  account.normalize_attribute(:owner_fname)
  account.normalize_attribute(:owner_lname)
  account.save!(validate: false)
end
```

### Using `composed_of` directly

`composition_options` returns the options for `composed_of`, to use in place of `nomenclates`. Its `mapping` goes the other way, from columns to name parts:

```ruby
composed_of :owner_name, Nomenclator.composition_options(mapping: { owner_fname: :first_name, owner_lname: :last_name })
```

It takes the same `allow_nil`. With `composed_of`, a name that was already read or assigned does not change with its columns until the record is reloaded.

## Configuration

```ruby
Nomenclator.configure do |config|
  config.add_titles("Archdeacon")
  config.add_suffixes("Minor")
  config.add_credentials("RN-BC")
  config.add_particles("zorp")

  config.remove_titles("Judge")
  config.remove_credentials("OT")

  config.add_flagged_phrases("QATEAM", "Training Record", issue: :test_record)
  config.remove_flagged_phrases("None", issue: :placeholder_name)

  config.add_preferred_names("Elizabeth" => ["Zibby"])
  config.remove_preferred_names("Robert" => ["Bob"])

  config.weights = {
    last_name: 0.45,
    first_name: 0.40,
    middle_name: 0.10,
    name_suffix: 0.05,
  }

  config.thresholds = {
    likely: 0.85,
    possible: 0.75,
  }
end
```

The weights and thresholds shown are the defaults. Weights set how much each part counts toward the score, and thresholds set the score needed for each level. A reason's highest level still applies, whatever the weights are. `replace_preferred_names` takes the same hash as `add_preferred_names` and drops the default preferred names and any added before.

Titles, suffixes, credentials and particles must be single words, and each has an `add_` and a `remove_` method. Every spelling is separate, so removing "Dr" keeps "Doctor". `add_flagged_phrases` and `remove_flagged_phrases` accept phrases, for the issues `:placeholder_name`, `:test_record`, `:newborn_placeholder`, `:possible_placeholder` and `:organization_name`. An added phrase flags any name that contains it.

The configuration is frozen after `configure`, so it is safe to share between threads. Calling `configure` again keeps what was added before. `Nomenclator.reset_configuration!` goes back to the defaults, which is useful between specs.

## Development

After checking out the repo, run:

```bash
bin/setup
```

Run the test suite:

```bash
bundle exec rspec
```

Run the linter:

```bash
bundle exec rubocop
```

Measure how long parsing and comparing take:

```bash
bin/benchmark
```

The word lists are YAML files in `lib/nomenclator/data`. Put quotes around words that YAML reads as something else, such as `"on"`, `"no"` and `"null"`.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/kinnell/nomenclator.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
