# CraftVision

**Profession management, crafting economics and skill-up planning for World of Warcraft: Forever.**

Current development version: **0.5.6 — public preview** (Interface 16001). In-game UI: Russian.

[Report a bug or request a feature](https://github.com/Torbius/CraftVision-for-wow-forever/issues/new/choose).

## Features

- Overview of primary and secondary professions, skill progress and available operations.
- Learned recipe browser with nested, collapsible categories, search and independent sorting.
- Crafting cost, expected cost per skill point, material requirements and estimated sale value.
- Skill-up recommendations and a shopping list based on known recipes and available prices.
- Independent auction snapshot scanner, with optional Auctionator integration and manual prices.
- Cached recipe browsing and separate gathering, smelting and camp operation views.
- Single-item crafting via a protected action button, where permitted by the client; batch crafting through Blizzard UI.

## Installation

1. Download the source archive from **Code → Download ZIP**, then extract it.
2. Close the game.
3. Copy the `CraftVision` directory into the Forever client's `Interface/AddOns` directory.
4. Start the game and enable CraftVision in the add-on list.
5. Use `/cv` or `/craftvision` to open the profession overview, then select a profession.

If upgrading from ForeverCraft, see [migration instructions](docs/MIGRATION.md). Do not run both add-ons at the same time.

## Commands

| Command | Purpose |
| --- | --- |
| `/cv` | Toggle main window |
| `/cv scan` | Request an auction snapshot when the auction is open |
| `/cv scanstatus` | Auction diagnostics |
| `/cv craftstatus` | Crafting context diagnostics |
| `/cv profstatus` | Profession detection diagnostics |
| `/cv item ID` | Look up an item in the auction snapshot |
| `/cv price ID copper` | Set a manual unit price |
| `/cv clear ID` | Clear a manual unit price |
| `/cv age 1-30` | Set stale-price warning threshold in days |
| `/cv minimap` | Toggle minimap button |
| `/cv auto` | Toggle automatic profession window replacement |
| `/cv reset` | Reset window position |
| `/cv help` | Command help |

## Limitations

Auction prices are snapshot estimates; they do not guarantee availability or sale. Skill-up probabilities are estimates when full thresholds are unavailable. The current planner uses learned recipes only. Gathering actions are not automated. Some recipes require the native Blizzard interface, and protected actions may be rejected by the game. Live client compatibility of the renamed build has not yet been verified.

## Roadmap

- Catalog of learned and unlearned recipes for all supported professions.
- Acquisition sources (trainers, vendors, quest rewards and creature drops), where verified.
- Versioned offline recipe database built by an external data generation tool.
- Recipe collection progress, acquisition filters and acquisition-aware planning.

ForeverDB integration is planned, not implemented. If access is granted, the project will display visible attribution to [ForeverDB.net](https://foreverdb.net/) wherever its data is used, in accordance with its terms. API credentials will not be distributed.

The public preview does not bundle the previous third-party threshold dataset. Threshold estimates use available client data, observations and optional integrations. No repository-wide redistribution license has been selected yet.

See [credits and data provenance](CREDITS.md) and [changelog](CHANGELOG.md).
