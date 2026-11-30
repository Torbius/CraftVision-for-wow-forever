# Migration from ForeverCraft 0.5.4

Close the game completely before editing SavedVariables. Back up `WTF` and the old add-on folder. Install `CraftVision` and remove or disable `ForeverCraft`.

To preserve settings, cached recipes and auction prices, copy (do not delete) the existing `ForeverCraft.lua` SavedVariables file to `CraftVision.lua` in each applicable folder, only if the destination does not already exist:

- Account-wide: `WTF/Account/<account>/SavedVariables/`
- Character-specific: `WTF/Account/<account>/<realm>/<character>/SavedVariables/`

The Lua variable names `ForeverCraftAuctionDB` and `ForeverCraftDB` have intentionally been retained, so the contents of those files do not need editing. The old `/fc` and `/forevercraft` commands are retained as compatibility aliases. Launch the game and check `/cv scanstatus` and profession progress. If migration fails, close the game and restore the backups.

Without migration CraftVision starts with a clean database. The old files remain available for rollback.
