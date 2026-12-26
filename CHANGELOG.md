# Changelog

All notable changes to Waypoint are documented in this file.

## Unreleased

### Fixed

- A field line started before choosing the table of its step now takes the table from the step.
- Typing the code of a new wizard in the creation wizard no longer asks to confirm a rename.
- Opening the steps page of the creation wizard no longer warns about a step that is not saved yet.

### Security

- Imported wizard definitions are always disabled.
- JSON imports validate their complete schema, IDs, fields, views, limits and duplicates before changing stored data.
- Invalid imports cannot replace part of an existing wizard.
- Applying defaults no longer creates missing setup records.

### Changed

- Separate administrator and user permission sets are available.
- Defaults require an existing selected record and retain the rule that non-blank values are never overwritten.
- Public documentation now covers installation, source builds, tests, permissions, security and privacy.

### Tests

- Added automated AL tests for atomic imports, disabled imports, schema and ID failures, duplicate definitions, explicit record selection, missing records and non-overwrite behavior.
