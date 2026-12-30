# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [X.X.X] - YYYY-MM-DD

## [0.5.0] - 2026-12-30

### Added

- `Nomenclator::FirstName.normalize("KINNELL")` does the same as `Nomenclator.normalize("KINNELL", as: :first_name)`, and `Nomenclator::FirstName.capitalize("KINNELL")` the same as `Nomenclator.capitalize("KINNELL", as: :first_name)`. `FullName`, `PreferredName`, `MiddleName`, `LastName` and `NameSuffix` have both methods too.
- `Nomenclator.capitalize` accepts `:preferred_name`, `:name_suffix` and their aliases as `as`

### Changed

- `capitalize`, `normalize`, `parse` and `parse_fields` capitalize every particle that starts a last name in a single case, so "DE LA CRUZ" becomes "De La Cruz" instead of "De la Cruz". They do the same after a hyphen, as in "Garcia-De La Cruz", for sentence case, such as "De la cruz", and for all-caps particles in a mixed-case name, such as "Maria DE LA Cruz" and "Garcia-DE LA Cruz".
- `capitalize`, `normalize`, `parse` and `parse_fields` add a second capital to an all-caps or lowercase name that starts with "Mac" and a vowel, "C" or "H" only when it is a well-known last name, so "MACOMB" becomes "Macomb" instead of "MacOmb", and "MACARTHUR" becomes "MacArthur" as a last name and "Macarthur" as a first name. Names with "J", "X", "Y" or "Z" after "Mac" no longer get one either. The names of organizations follow the same rule, so "MACHINE SHOP LLC" becomes "Machine Shop LLC" instead of "MacHine Shop LLC".
- "Maclen", "Maclovia", "Maclovio", "Macready", "Macrino", "Macristina", "Macsen" and "Macwan" no longer get a second capital

### Fixed

- `capitalize`, `normalize`, `parse` and `parse_fields` correct stray capitals that cannot be deliberate, so "JOhn" becomes "John", "McDONALD" becomes "McDonald" and "SMITH-Jones" becomes "Smith-Jones". Capitals that could be deliberate are kept, such as "OBrien", "DJuan" and "SmithJR".

## [0.4.0] - 2026-12-30

### Fixed

- `capitalize` and `normalize` treat a word in single quotes like one in double quotes, so "SMITH 'LLC'" becomes "Smith 'LLC'" instead of "Smith 'Llc'", and "John 'Mcdonald' Smith" becomes "John 'McDonald' Smith"
- `capitalize` and `normalize` capitalize a particle that is alone in double quotes, so the first name "MARIA "DI" ROSSI" becomes "Maria "Di" Rossi" instead of "Maria "di" Rossi"
- `capitalize` keeps a numeral written as one character uppercase, so "John Smith Ⅲ" no longer becomes "John Smith ⅲ"
- `capitalize` recognizes particles, suffixes, credentials and initials that contain an invisible character, such as a zero-width space
- `capitalize` recognizes initials joined by a typographic hyphen, so "j‐P." becomes "J‐P."
- `parse` and `parse_fields` no longer read a stray zero-width joiner as a name, so "John Smith (Jack)" with one at the end has the last name "Smith"

## [0.3.0] - 2026-12-29

### Added

- `Nomenclator.capitalize` corrects the capitalization of a full name, or of one part with `as`, without changing anything else
- `nomenclates`, from `Nomenclator::Model`, builds a name from the columns of an Active Record model with a `mapping` of name parts to columns, and builds it again when a column changes
- `person_name` and `name_part` validators for whole names and single columns, with English messages that an app can change
- `Nomenclator.normalize` cleans up the text of a full name, or of one part with `as`, and returns `nil` when it is empty
- `Nomenclator.normalizer_for` returns the same rules as a normalizer for the `normalizes` method of Rails
- `PersonName#blank?` is true when there is no name, so `present?` and `presence: true` work
- More aliases for the parts, mostly from the Unicode standard for person names: `forename` for `first_name`, `given_informal` for `preferred_name`, `given2` for `middle_name`, `generation` for `name_suffix` and `title_suffix` for `credentials`

### Changed

- `parse` and `parse_fields` correct title-cased names that start with "Mc", "O'" or "D'" and lowercase words after a hyphen, such as "Mcdonald", "O'brien", "D'andre" and "Anne-marie"
- `parse` and `parse_fields` capitalize a particle that starts a last name when the text is in a single case, so "VAN DYKE" becomes "Van Dyke" and "DE LA CRUZ" becomes "De la Cruz"
- Organization names, such as "Acme LLC", are now rejected: `valid?` is false and `parse!` raises. They were valid but not matchable before.
- `parse` and `parse_fields` leave out an organization or trust in parentheses or quotes, so "JOHN SMITH (ACME LLC)" is read as "John Smith" and can be compared, instead of being kept whole as an organization name
- Square and curly brackets, semicolons, backslashes, ellipses, exclamation marks and question marks are replaced with a space, so "JOHN [BOB] SMITH" is read as "John Bob Smith" instead of "John [bob] Smith"
- All-caps names with "ß" or "İ" are capitalized correctly, so "GROßMANN" becomes "Großmann" and "İBRAHİM" becomes "İbrahim"
- 24 more names that start with "Mac", such as "Macera" and "Machida", no longer get a second capital

## [0.2.0] - 2026-12-29

### Added

- `compare` finds similar last names, such as "Smith" and "Smyth", and rates them no higher than `:possible`, with the new reason `:similar_last_name`, or `:none` when another part would also limit them to `:possible`
- `compare` finds names that lost their last one to three letters, such as "Montgome" and "Montgomery" or "Elizabet" and "Elizabeth", and rates them no higher than `:possible`, with the new reasons `:truncated_last_name`, `:truncated_first_name` and `:truncated_middle_name`
- `bin/benchmark` measures how long parsing and comparing take

### Changed

- `parse`, `parse_fields`, `compare` and `match?` are faster, with the same results apart from similar last names and truncated names
- `match?` with `minimum_level: :possible` is now true for truncated names and similar last names, including different ones that are close, such as "Martin" and "Martinez"
- The word lists are now YAML files in `lib/nomenclator/data`
- `jaro_winkler` is now a runtime dependency
- `to_h` and `as_json` list `preferred_name` right after `first_name`

## [0.1.0] - 2026-12-29

### Added

- `Nomenclator.parse` reads first names, middle names, last names and generational suffixes from text in display or sort order, and never raises on bad text
- `Nomenclator.parse!` raises `Nomenclator::InvalidNameError` when the text cannot be a name
- `Nomenclator.parse_fields` builds a name from separate fields, pulls out suffixes, middle names, titles, credentials and preferred names, and keeps blank fields blank
- `Nomenclator::PersonName` is an immutable value that can also be built from separate fields, with `full_name`, `first_name_and_last_name`, `sortable_name`, `middle_initial`, `middle_initials`, `to_h` and `as_json`
- Cleanup of whitespace, Unicode, encodings, quotes, dashes, capitalization and suffixes
- `valid?`, `rejected?` and `issues` reject blank text, digits, contact details and symbols
- `inspect` and error messages never include the name
- `Nomenclator.parse` reads titles, credentials and preferred names, and keeps organization names whole
- `formal_name`, `preferred_name_and_last_name`, `initials`, `salutation`, `format_as` and `to_ascii`
- Parts can be read and passed in by their aliases: `first`, `given` and `given_name` for `first_name`, `middle` for `middle_name`, `preferred` and `nickname` for `preferred_name`, `last` and `surname` for `last_name`, and `suffix` for `name_suffix`
- `match_key` finds candidates by last name and first name, ignoring case, accents on Latin letters, punctuation, order, middle names, suffixes, titles and credentials, as long as both names are read as the same parts
- `matchable?`, `review_required?` and `organization_name_included?`, with new issues for placeholders, test records, newborn placeholders, possible placeholders, organizations, names for multiple people, incomplete names and names over 255 characters
- `Nomenclator.configure` adds or removes titles, suffixes, credentials, particles and the phrases that flag a name
- `Nomenclator.composition_options` returns the options for Active Record's `composed_of`, with a `mapping` of columns to name parts and `allow_nil`
- `compare` returns a level, a score, reasons and a score for each part, and `match?` checks for a minimum level or score
- Preferred names, spelling variants, initials, missing or different middle names, double last names, suffixes and conflicting titles are all taken into account
- `Nomenclator.configure` adds, removes or replaces preferred names and sets the weights and thresholds

### Changed

- Ruby 3.3 or later is now required

## [0.0.1] - 2026-12-28

- Initial repository scaffolding with version, errors, and configuration. No functionality yet.
