# Waypoint – Configurable Wizard for BC: user manual

Waypoint builds Business Central setup wizards from data, with no code. Its main feature is **AI import**: your AI coding assistant reads the source code of an extension, writes the wizard, and you import it into Business Central.

The example is **Equipment Rental Sample**, a small extension for a construction equipment rental company: rental setup, equipment categories, equipment and rental contracts.

## 1. Generate a wizard with AI

Search for **Generate a Wizard with AI**, read the conditions and accept them. Nothing is sent to any AI service from Business Central.

![Choose the installed extension](img/ai.jpg)

Choose the extension you want to configure.

![Extension lookup](img/ai-lookup.jpg)

Download the two files with **Export Template** (`waypoint-template.json`) and **Export AI Instructions** (`waypoint-prompt.md`). Save both in the root folder of the AL project of the extension.

Open your AI coding assistant in that project and ask:

> Follow the instructions in waypoint-prompt.md

It reads the tables and pages of the extension and fills in the template with the steps, the fields to check, the help texts and the default values.

## 2. Import the wizard

Choose **Import Wizard** and select the completed `waypoint-template.json`.

![Import dialog](img/import.jpg)

![Wizard imported](img/imported.jpg)

The wizard arrives disabled. Review it and enable it. For the sample, the assistant wrote three steps: number series, rental setup and equipment categories.

![Imported wizard](img/review.jpg)

## 3. Run the wizard

Choose **Start Wizard**.

![Welcome](img/welcome.jpg)

Each step shows which fields still need attention, with the help text written for them.

![Pending checks](img/setup-pending.jpg)

**Open Page** opens the setup page without leaving the wizard. The checks refresh when you close it.

![Setup page](img/setup-page.jpg)

**Apply Defaults** fills only the blank fields.

![All checks passed](img/setup-ok.jpg)

The last page confirms that everything is in place. **Finish** marks the wizard as completed.

![Finished](img/done.jpg)

## 4. Adjust a wizard by hand

**Edit Step by Step** lets you change anything the assistant wrote, or build a wizard from scratch.

![Describe the wizard](img/edit-describe.jpg)

One line per step: the page to open and the table to check.

![Steps](img/edit-steps.jpg)

For each field: the check, the help text and the default value.

![Fields](img/edit-fields.jpg)

## 5. Move wizards between environments

**AI and Files** has **Export** and **Import** (JSON).
