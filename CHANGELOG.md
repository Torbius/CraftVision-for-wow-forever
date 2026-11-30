## 0.6.2
- Russian localization layer for recipe, item, NPC, quest, zone, currency, category and source labels.
- ID-based CMaNGOS name lookup, optional QuestieDB API, and explicitly marked unofficial translations.
- No raw provider explanations in player-facing panels; original recipe names remain searchable.

# Changelog

## 0.6.1 — catalog navigation and state

- Persistent unlearned-recipe checkbox, shared category tree and group counts.
- Explicit learned/unlearned/unchecked state, cached positive and negative evidence, synchronization control available on every recipe tab.
- Hide skill-up estimates for catalog-only recipes; preserve native crafting safeguards.
- Compact empty state and bulk category expansion/collapse.

## 0.6.0 — catalog preview

- Full offline ForeverDB profession catalog, including unlearned and unchecked recipes.
- Separate character state, source filters, acquisition details, recipe-item auction prices and collection progress.
- Localized recipe names; gathering zone and resource data.
- Centralized authenticated fetch and reproducible offline build with all-record Lua checks.
- Visible ForeverDB attribution and data licence notices.
- Existing learned-only planner and protected craft controls remain separate from catalog entries.

## 0.5.6 — Public preview

- Prepared public repository documentation and issue templates.
- Removed the bundled third-party threshold dataset pending redistribution review; live observations and optional integrations remain available.
- No other changes to game logic.

## 0.5.5 — CraftVision

- Renamed the add-on, frame identifiers, display labels and slash commands.
- Retained legacy slash aliases and SavedVariables table names for manual migration.
- Added repository documentation and migration instructions.
- No changes to recipe, crafting, profession detection or auction calculation algorithms.

## 0.5.4

- Persistent single-item crafting button with availability explanation.
- Profession opening moved into the crafting controls; batch crafting uses Blizzard UI.

## 0.5.3

- Nested, collapsible recipe categories; separate sorting and search.

## 0.5.2

- Protected spell controls, live context checks and compact recommendations.

## 0.5.1 / 0.5.0

- Profession overview and separate gathering, smelting and camp operation views.
- Revised native-window lifecycle and profession switching.

## 0.4.x / 0.3.x

- Crafting controls, reagent details and estimated sale margin.
- Independent auction scanning, saved recipe snapshots, skill-up recommendations.
