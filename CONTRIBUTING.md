# Contributing to Waypoint

Contributions must remain focused on the generic, open-source Wizard configuration scenario. Do not include customer-specific data, object dependencies, credentials, environment URLs or local paths.

## Development

- Use Business Central 28 and the Microsoft AL Language extension.
- Work in the `Source` and `Test` folders defined by `al.code-workspace`.
- Preserve the app ID, publisher, versioning policy, object ranges and published IDs unless a breaking change is explicitly approved.
- Keep new AL fields and captions localized and assign an appropriate `DataClassification`.
- Grant the smallest permission required and update both administrator and executor permission sets when applicable.
- Do not add explicit `Commit` calls unless a documented modal-page or transaction boundary requires one.

## Pull requests

1. Add or update Given/When/Then tests for behavior changes and data-integrity risks.
2. Run the AL compiler and available tests with Business Central 28 symbols.
3. Keep changes limited to one behavior or release concern.
4. Update `README.md` and `CHANGELOG.md` when public behavior, permissions or installation requirements change.
5. Confirm that the diff contains no secrets, private data or machine-specific paths.

## Build and run the tests

The main app is the `Source` folder. Keep the automated test app in `Test`; its
source is part of the public project and must remain reviewable.

1. Use a dedicated Business Central 28 sandbox and publish a build of `Source`.
2. Build `Test` against the same Source version and publish it only to that
   sandbox for the duration of the test.
3. Run the `WPT` test codeunits from the **Test Tool** and retain the pass/fail
   count. Save only sanitized documentation, screenshots or logs as evidence.
4. Uninstall `Waypoint - Tests` after the run. Do not select **Delete extension
   data** unless the test explicitly requires and approves it.

AL-Go runs the same test project because `Test` is listed in
`testFolders`. Test binaries remain ephemeral under `.buildartifacts/TestApps`;
CI retains test results but does not upload the `TestApps` artifact. The release
workflow filters release, NuGet and Storage delivery to the `Apps` artifact.

Never force-add a `.app` file. The repository-wide `*.app` ignore rule applies to
both main and test packages, and releases must contain only the main Waypoint
app. Add dependencies only to `app.json` when the implementation requires them;
do not add test, build or screenshot dependencies to the production app.

## Import format compatibility

The JSON format is a public contract. Add a new schema version for breaking changes. New readers should validate the complete payload before changing database records and should keep security defaults, including imported routes being disabled.
