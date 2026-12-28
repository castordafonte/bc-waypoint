# Waypoint – Configurable Wizard for BC

Waypoint is an open-source application for Business Central that lets you build **Assisted Setup wizards from data, without writing code**. Define a wizard, add steps that open any existing page, tell Waypoint which setup fields to check, the help text to show next to each one and which default values to apply. Waypoint is completely free and open-source, distributed under the MIT license. Anyone can contribute or share ideas for its development on GitHub.

> **AI import is the core of Waypoint.** Export a template and the instructions, let your AI coding assistant write a whole setup wizard for your extension from your source code, and import the result back into Business Central.

**[Website and download](https://castordafonte.github.io/en/waypoint.html)** · **[User manual](docs/manual.md)**

---

Are you a consultant who ends up writing the same NavigatePage wizard for every project? Do your customers need a guided checklist to configure a module, but the setup lives in ten different pages across standard and custom extensions? Do you hard-code "default values" routines in every setup wizard you ship?

Standard Business Central gives you two options: write a dedicated wizard page per module, or hand the customer a Configuration Questionnaire in Excel. The first costs development hours on every project and breaks when setup pages change. The second has no guided experience, no validation and no way to open the page where the work actually happens.

Waypoint is a **wizard of wizards**. One generic Assisted Setup runner reads its steps from configuration tables. Each step opens a page by its ID, so Waypoint has no dependency on the extension being configured: it works with Microsoft pages, AppSource apps and your own per-tenant extensions. Each step can check fields in any table, show a help text next to each field, and apply configurable default values with one click. Wizards are created with another assisted setup, so building a wizard is itself a guided experience.

Key scenarios
- Module onboarding - Guide users through all setup pages of a module, standard or custom, in the right order
- Setup validation - Check that required fields are filled, with a help text for each one
- Default configuration - Apply default values to any table field with one click, configurable per step
- No dependencies - Steps open pages by ID at runtime, no reference to the target extension in app.json
- Wizard of wizards - Create and edit wizards with an assisted setup, no AL code involved
- Assisted Setup integration - Wizards appear in the standard Assisted Setup page and track completion
- Portable definitions - Export a wizard to JSON and import it in another environment
- AI-assisted creation - Let your AI coding assistant fill in a wizard for all the setup pages of your extension

---

# How it works

| Concept | What it is |
|---|---|
| **Wizard** | It has a code, a title and a welcome text. |
| **Waypoint** | A step of the wizard. It can open a page, check a table, or both. |
| **Waypoint field** | A field of the step table with a check, a help text and a default value. |

Checks available: **Not Blank**, **Equals**, **Not Equals** and **Record Exists**. **Equals** and **Not Equals** compare the field with its default value, so one value both fills and checks the field. The check enum is extensible, and other extensions can evaluate their own values through the `OnIsCheckPassed` event of codeunit **WPT Waypoint Mgt.**

**Apply Defaults** only fills fields that are blank. Fields that already have a value are never overwritten. The target record must already exist: Waypoint never creates a setup record on behalf of the user. The operation runs with the current user's permissions on the target table.

By default a step checks the first existing record of its table, which is what single-record setup tables need. For tables with a key, set **Record View**, for example `WHERE(Code=CONST(DEFAULT))`. When the page of the step shows that same table, it opens on that record. If no record matches, checks remain pending and **Apply Defaults** reports the missing record instead of creating one.

## Create a wizard
1. Open **Assisted Setup** and choose **Create a Waypoint wizard**, or choose **New Wizard Step by Step** on the **Waypoint Wizards** page.
2. Describe the wizard, add one line per step and define the checks, help texts and default values of its fields below the steps.
3. Choose **Finish**. You can start the new wizard right away.

## Run a wizard
- From **Assisted Setup**, choose **Run Waypoint wizards** and then **Start Wizard** on the wizard you want.
- From the **Waypoint Wizards** page or the wizard card, choose **Start Wizard**.
- With a direct link, for example from an email or a Role Center:
  `https://businesscentral.dynamics.com/<tenant>/<environment>?page=88010&filter='WPT Route'.Code IS 'MYWIZARD'`
- From another extension, without a dependency on Waypoint: run page 88010 on a record of table 88000 filtered by code.

Choosing **Finish** marks the wizard as completed. When every enabled wizard is completed, the **Run Waypoint wizards** entry in Assisted Setup is marked as completed too.

## Move wizards between environments
Use **Export** on a wizard to download it as JSON, and **Import** on the **Waypoint Wizards** page to load it. Pages, tables and fields are stored by ID, so the target environment needs the same extensions installed.

An import is validated before any data is changed. Waypoint checks the schema version, JSON types and lengths, collection limits, duplicate step and line numbers, enum values, object and field availability, and `Record View` syntax. A failed import leaves the existing wizard unchanged. Every imported wizard is created or replaced with **Enabled** turned off, regardless of the value in the file; an administrator must review and enable it explicitly.

## Generate a wizard with AI
Waypoint does not know your extension, but your AI coding assistant does. **Generate with AI** on the **Waypoint Wizards** page opens a page where you choose the installed extension to configure, with the steps, a privacy and AI costs notice, the instructions for the assistant and its actions:
- **Export Template** downloads `waypoint-template.json`, an empty wizard in the import format. Its `_help` section explains every field, and its `_objects` section lists the IDs read from Business Central: the pages of the extension with their source tables, the tables of the extension with all their fields, and the usual standard setup pages with their tables and fields, including the fields that extensions add to them. The assistant takes the IDs from there instead of searching the code or the symbol packages for them.
- **Export AI Instructions** downloads `waypoint-prompt.md` with the instructions shown on the page. They are generic for any AL extension: find the setup pages, order them, fill in page, table and field IDs, checks, help texts and defaults, never invent IDs, and return a valid JSON.

Then:
1. Save both files in the root folder of the AL project you want to configure.
2. Ask GitHub Copilot, Claude Code or any assistant that can read the project to follow `waypoint-prompt.md`.
3. Import the completed `waypoint-template.json` with **Import Wizard**. The wizard arrives disabled, so you can review it before your users see it.

Waypoint does not send anything outside Business Central and does not connect to any AI service. The template only contains metadata, never business records. The cost of the AI assistant, its terms and the wizard it produces are the responsibility of the user.

---

# Tips
- On the Business Manager Role Center, which a new CDX tenant opens, choose **Waypoint** in the navigation bar or in the top menu.
- Type **Waypoint** in the Business Central search to get started. The pages show welcome tips, and the **Waypoint Wizards** list notifies you when there is no wizard yet or when an enabled wizard has not been finished. Both notifications can be turned off in **My Notifications**.
- Assign **WPT Waypoint Administrator** to users who create, import, edit or delete wizards.
- Assign **WPT Waypoint User** to users who only run wizards. This set provides read access to wizard definitions and indirect modify access to completion tracking only through the runner's dedicated completion codeunit. Writing setup defaults still requires the user to have the necessary permissions on the target table; Waypoint does not grant indirect access to business data.
- Object ID range: 88000-88099.
- Translations: English and Spanish (es-ES and es-ES_tradnl).
- Requires Business Central 28 or later.

# How to install a Per Tenant Extension (.app file) in Business Central

1. Open **Extension Management** from the Search.
2. Choose **Upload Extension**, select the `.app` file and choose **Open**.
3. Choose **Deploy**, accept the terms if prompted and confirm.
4. Wait until the status changes to **Installed**.

---

# Build from source

The repository contains an AL app in `Source` and an automated test app in
`Test`. The apps use the 88000-88099 and 89000-89049 ranges respectively. The
test source stays in the repository so contributors can review and extend the
coverage, but compiled `.app` files are ignored and are never release assets.

1. Use Visual Studio Code with the Microsoft AL Language extension and Business Central 28 symbols or an AL-Go workflow.
2. Open `al.code-workspace`.
3. Build and publish the **Source** app to a dedicated sandbox.
4. Build the **Test** app against that installed Source app and publish it to the
   same sandbox temporarily.
5. Open the **Test Tool**, select the `WPT` test codeunits, and run the suite.
6. Uninstall **Waypoint - Tests** from **Extension Management** when validation
   finishes.

Do not publish the test app to a production environment or attach its `.app` to
a release. The AL-Go project lists `Source` in `appFolders` and `Test` in
`testFolders`: CI compiles and executes the test app, but `_BuildALGoProject`
publishes only the main `Apps` artifact plus test results. `CreateRelease`
filters release and delivery matrices to `Apps`, so neither GitHub releases,
NuGet nor Storage receive `Waypoint - Tests`.

The test app covers disabled and atomic imports, schema and ID validation, missing records, explicit record selection and the rule that existing values are never overwritten. The AL-Go configuration in `.AL-Go/settings.json` includes both folders.

The latest validation evidence is available in
[the 2026-12-26 test report](docs/evidence/2026-12-26-validation.md). It includes
the 10 test results and sanitized captures of the test app removal.

# Security and privacy

Waypoint is a metadata-driven configuration extension. It does not contact an external service, execute JSON as code or grant permissions to the pages and tables configured by a wizard. Imported object IDs and views are validated against the target environment, and imported definitions remain disabled until an administrator enables them.

The AI template contains page, table and field metadata, not business records. Sharing downloaded files with an AI assistant is an explicit user choice. Review the generated wizard, target tables, views and defaults before enabling it.

Report possible vulnerabilities through the repository's private GitHub vulnerability reporting channel when available. Do not include credentials, customer data or environment-specific identifiers in a public issue.

---

# Contributing
Issues and pull requests are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md) first. Release history is in [CHANGELOG.md](CHANGELOG.md).
