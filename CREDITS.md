# Credits and data provenance

CraftVision uses World of Warcraft's client API. World of Warcraft and Blizzard Entertainment are trademarks of their respective owners. This project is not affiliated with or endorsed by Blizzard.

## Optional integrations

- [Auctionator](https://www.curseforge.com/wow/addons/auctionator): pricing API.
- [SkillUp Forever](https://github.com/cjber/skillup-forever): recipe skill thresholds via its API.
- [BestSkillUp](https://github.com/Aganmar/BestSkillUp): optional recipe threshold lookup.

## Built-in data

The public preview does not distribute the threshold dataset used in earlier local builds. Optional add-on integrations remain supported. The complete catalog build contains data from [ForeverDB.net](https://foreverdb.net/), under its stated data licences and attribution conditions. The source checkout contains an empty placeholder; the generator writes the data licence and provenance notices into the complete build. No Wowhead data is bundled.

## Technical references

- [Blizzard UI source (Forever)](https://github.com/Gethe/wow-ui-source/tree/forever)
- [Arbitrage](https://github.com/derek-etherton/Arbitrage)
- [Forever Waylaid](https://github.com/Warlune/forever-waylaid-addon)
- [C_SkillInfo documentation](https://github.com/Atraeau/WoW-Addons/blob/main/docs/api/Professions-Crafting/C_SkillInfo.md)
- [ProfessionsForever](https://github.com/ProfessionsForever/Professions_Forever)
- [ForeverTome](https://forevertome.com/)
- [WoW Lua API](https://wowlua.dev/)

No external add-on installation is required for the core interface. Third-party rights and data-use terms remain applicable. Repository-wide licensing and permission to redistribute external data must be reviewed before public distribution; no license is granted by this file.
