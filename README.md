# Nomenclator

A Ruby gem that parses, formats, validates and compares person names. (Ported from Kinn::Nomenclator)

```ruby
name = Nomenclator.parse("SMITH,JOHN A JR")

name.full_name   # => "John A. Smith Jr."
name.sorted_name # => "Smith, John A., Jr."
name.valid?      # => true

name.match?(Nomenclator.parse("John Smith Jr.")) # => true
```

## Installation

Add this line to your application's Gemfile and run `bundle install`:

```ruby
gem "nomenclator"
```

Requires Ruby 3.3 or later. The Active Record integration supports Rails 7.2 to 8.1.

## Usage

### Parsing

`parse` takes text or a hash of fields and returns a `Nomenclator::PersonName`:

```ruby
name = Nomenclator.parse('DR. ROBERT "BOB" JONES JR., MD, PhD')

name.titles         # => ["Dr."]
name.first_name     # => "Robert"
name.preferred_name # => "Bob"
name.middle_name    # => nil
name.last_name      # => "Jones"
name.name_suffix    # => "Jr."
name.credentials    # => ["MD", "PhD"]

name = Nomenclator.parse(first_name: "JOHN A", last_name: "SMITH JR")
name.full_name      # => "John A. Smith Jr."
```

A `first_name` field keeps all of its words except for middle initials, so "Mary Ann B" has the first name "Mary Ann" and the middle name "B.". A field with only initials is kept whole, so "D.J." has the first name "D. J.". A field with only a title or a nickname, such as "Rev" or "(Meg)", uses it as the first name, unless the title is also in the `titles` field or another field has a nickname. With both, as in "Dr. (Meg)", the nickname is the first name. A middle name that is also at the end of the `first_name` field is only kept once, so "Evan C" with the middle name "Charles" is "Evan Charles".

Text has no such separation, so "Mary Ann Smith" has the first name "Mary" and the middle name "Ann", and "D.J. Smith" has the first name "D." and the middle name "J.".

Initials without spaces or periods at the start of a first name stay together in both, so "TJ Smith" has the first name "TJ".

Use `parse_text` or `parse_fields` to accept only one of them, and `parse!` to raise a `Nomenclator::InvalidNameError` for a name that is not [valid](#validating).

When the parts are already right, `PersonName.new` keeps them as they are instead of splitting them:

```ruby
Nomenclator::PersonName.new(first_name: "Mary Ann", last_name: "Smith Jones")
```

Parts can also be given and read by these aliases:

| Part             | Aliases                                    |
| ---------------- | ------------------------------------------ |
| `first_name`     | `first`, `given`, `given_name`, `forename` |
| `preferred_name` | `preferred`, `nickname`, `given_informal`  |
| `middle_name`    | `middle`, `given2`                         |
| `last_name`      | `last`, `surname`                          |
| `name_suffix`    | `suffix`, `generation`                     |
| `credentials`    | `title_suffix`                             |

### Formatting

For `Dr. William James "Bill" Carter Jr., MD`:

| Method                             | Output                             |
| ---------------------------------- | ---------------------------------- |
| `full_name`, `to_s`                | `William James Carter Jr.`         |
| `full_name_with_middle_initial`    | `William J. Carter Jr.`            |
| `standard_name`                    | `William Carter`                   |
| `formal_name`                      | `Dr. William James Carter Jr.`     |
| `professional_name`                | `Dr. William James Carter Jr., MD` |
| `salutation`                       | `Dr. Carter`                       |
| `informal_first_name`              | `Bill`                             |
| `informal_short_name`              | `Bill C.`                          |
| `informal_standard_name`           | `Bill Carter`                      |
| `sorted_name`                      | `Carter, William James, Jr.`       |
| `informal_sorted_name`             | `Carter, Bill`                     |
| `informal_sorted_name_with_suffix` | `Carter, Bill, Jr.`                |
| `abbreviated_name`                 | `W. Carter`                        |
| `citation_name`                    | `Carter WJ Jr`                     |
| `initials`                         | `WJC`                              |

Missing parts are left out along with their spacing and punctuation.

- `salutation` uses "Mx." without a title and keeps the title without a last name. `salutation(:formal)` uses the full name when there is no title, and `salutation(:informal)` returns "Bill".
- `initials` takes a `delimiter`: `:dots` (`W.J.C.`), `:spaces` (`W J C`), `:dots_and_spaces` (`W. J. C.`) or any text.
- `first_initial`, `first_initials`, `middle_initial`, `middle_initials` and `last_initial` return the initials of one part.
- `to_ascii` returns a copy without accents, and `to_h` and `as_json` return the parts.

Use `format_as` for a one-off layout. Values passed to it can add to the name or replace its parts:

```ruby
name.format_as("%{last_name}, %{first_name}")                                # => "Carter, William"
name.format_as(["%{first_name}", " <%{email}>"], email: "bill@example.com") # => "William <bill@example.com>"
name.format_as(["%{first_name}", " <%{email}>"], email: nil)                # => "William"
name.format_as("%{first_name} <%{email}>", email: nil)                       # => "William <>"
```

A list leaves out each piece with a missing part. A single text leaves only the part blank.

See [Custom formats](#custom-formats) for the template syntax and for changing the formats above.

### Cleaning up text

`capitalize` only corrects the case of letters. `normalize` also cleans up whitespace, Unicode, punctuation and suffixes, and returns `nil` for empty text. Neither one splits or reorders a name.

```ruby
Nomenclator.capitalize("TJ DEL ROSARIO JR")         # => "TJ Del Rosario Jr"
Nomenclator.capitalize("MACARTHUR", as: :last_name) # => "MacArthur"

Nomenclator.normalize("  SMITH,JOHN  A JR ")        # => "Smith,John A Jr"
Nomenclator.normalize("O’BRIEN", as: :last_name)    # => "O'Brien"
Nomenclator.normalize("JR", as: :name_suffix)       # => "Jr."
```

Text is treated as a full name unless `as` names a part: `:first_name`, `:preferred_name`, `:middle_name`, `:last_name` or `:name_suffix`. Each part also has a class with both methods, such as `Nomenclator::LastName.capitalize("MACARTHUR")`.

### Validating

```ruby
name = Nomenclator.parse("12345")

name.valid? # => false
name.issues # => [:non_name_content]
```

- `valid?` is false when the text is not a usable name.
- `matchable?` is false when the name should not be compared with others.
- `review_required?` is true when a valid name has an issue.

`present?` asks whether there is a name at all, and `valid?` asks whether it is usable. A valid name is always present, but a present name may not be valid:

| Text         | `present?` | `valid?` |
| ------------ | ---------- | -------- |
| "John Smith" | Yes        | Yes      |
| "Unknown"    | Yes        | No       |
| "12345"      | Yes        | No       |
| "", "N/A"    | No         | No       |

`present?` is also false for a name with only a title, suffix or credential. `blank?` is its opposite.

Each issue affects `valid?` and `matchable?` differently:

| Issue                   | Example                               | `valid?` | `matchable?` |
| ----------------------- | ------------------------------------- | -------- | ------------ |
| `:blank_name`           | "", "N/A"                             | No       | No           |
| `:non_name_content`     | "12345", "foo@example.com"            | No       | No           |
| `:placeholder_name`     | "Unknown", "FNU Smith"                | No       | No           |
| `:test_record`          | "Test Person", "DO NOT USE"           | No       | No           |
| `:name_too_long`        | Over 255 characters                   | No       | No           |
| `:organization_name`    | "Acme LLC"                            | No       | No           |
| `:incomplete_name`      | "Smith"                               | Yes      | No           |
| `:newborn_placeholder`  | "Baby Boy Smith"                      | Yes      | No           |
| `:multiple_people`      | "John & Mary Smith"                   | Yes      | No           |
| `:possible_placeholder` | "John Doe"                            | Yes      | Yes          |

Organizations are only recognized by words such as "LLC" or "Foundation", so "Wells Fargo" is read as a person.

### Comparing

```ruby
name = Nomenclator.parse("Bob Jones")
other_name = Nomenclator.parse("Robert Jones")

name.match?(other_name)                        # => true
name.match?(other_name, minimum_level: :exact) # => false

comparison = name.compare(other_name)
comparison.level       # => :likely
comparison.score       # => 0.9529
comparison.reasons     # => [:preferred_name]
comparison.part_scores # => {last_name: 1.0, first_name: 0.9}
```

| Level             | Score        | Example                                                    |
| ----------------- | ------------ | ---------------------------------------------------------- |
| `:exact`          | 1.0          | "GARCIA, JOSE" and "José García"                           |
| `:likely`         | 0.85 to 0.99 | "Bob Jones" and "Robert Jones"                             |
| `:possible`       | 0.75 to 0.84 | "J. Smith" and "John Smith", "John Smith" and "John Smyth" |
| `:none`           | Below 0.75   | "John Smith Jr." and "John Smith Sr."                      |
| `:not_comparable` | `nil`        | "Baby Boy Smith" and "Baby Boy Smith"                      |

`match?` needs at least a `:likely` match by default, and also takes a `minimum_score`. A match only suggests that two records are the same person, so confirm it with something else, such as a date of birth.

`match_key` returns a key for finding candidates in a large set, such as "obrien jose" for both "O'Brien, JOSÉ" and "Jose OBrien". It does not find preferred names, initials or other spellings. `==` is only true when every part is identical.

## Active Record

`nomenclates` builds one name from several columns:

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
account.owner_lname          # => "Smith"
account.owner_name.full_name # => "John Smith"

Account.where(owner_name: account.owner_name)
```

- Without a `mapping`, the columns are `first_name`, `middle_name`, `last_name` and `name_suffix`. Parts without a column are not saved.
- The name is `nil` when every column is `nil`. Pass `allow_nil: false` to get a blank name instead.
- Columns with empty text or "N/A" give a blank name instead of `nil`, so check `account.owner_name.present?`, which is false for both.
- `where` compares the stored text, so save existing rows again after adding a normalizer.

To use `composed_of` directly, pass it `Nomenclator.composition_options(mapping: { owner_fname: :first_name })`.

### Validators

```ruby
validates :owner_name, person_name: true
validates :owner_name, person_name: { also_reject: [:incomplete_name] }
validates :owner_fname, name_part: { as: :first_name }
```

`person_name` checks a whole name and `name_part` checks one column. Both also work with `ActiveModel::Model`. The error type is the [issue](#validating), so messages can be changed in a locale file:

```yaml
en:
  errors:
    messages:
      placeholder_name: is not a real name
```

## Configuration

```ruby
Nomenclator.configure do |config|
  config.add_titles("Archdeacon")
  config.add_suffixes("Minor")
  config.add_credentials("RN-BC")
  config.add_particles("zorp")
  config.add_preferred_names("Elizabeth" => ["Zibby"])
  config.add_flagged_phrases("QATEAM", "Training Record", issue: :test_record)

  config.weights = { last_name: 0.45, first_name: 0.40, middle_name: 0.10, name_suffix: 0.05 }
  config.thresholds = { likely: 0.85, possible: 0.75 }
  config.fallback_title = "Mx."
  config.filter_inspection = false
end
```

The last four are the defaults. Each `add_` method has a matching `remove_` method, except for formats.

`inspect` shows the name, so set `filter_inspection = true` to keep names out of logs and error reports.

### Custom formats

Add a format, or change one of the [defaults](lib/nomenclator/data/formats.yml):

```ruby
Nomenclator.configure do |config|
  config.add_formats(
    full_name: ["%{first_name}", " %{last_name}"],
    badge_name: ["%{informal_first_name}", " %{last_initial}.", ', %{credentials || "Visitor"}']
  )
end

name.full_name  # => "William Carter"
name.badge_name # => "Bill C., MD"
```

To keep them in a file, use `config.add_formats(YAML.load_file("config/name_formats.yml"))`.

- `%{...}` prints a part, an initial or another format.
- `||` uses the next one when the first is missing, and can end with text in double quotes.
- A list leaves out each piece with a missing part, including its text, brackets and quotation marks. Without any of the parts, it returns empty text.
- Start each piece with the spaces and punctuation that separate it from the one before. They are left out when nothing comes before the piece, and the comma in `["%{last_name}", ", %{first_name}", " %{middle_name}"]` is kept when only the first name is missing.
- A single text is printed as it is written, with nothing in place of a missing part.

## Development

```bash
bin/setup            # Install dependencies
bundle exec rspec    # Run the specs
bundle exec rubocop  # Run the linter
bin/benchmark        # Measure parsing and comparing
```

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/kinnell/nomenclator.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).
