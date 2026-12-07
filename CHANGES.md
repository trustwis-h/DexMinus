# DexMinus changes

Everything changed or added on top of [Dex++](https://github.com/AZYsGithub/DexPlusPlus) (commit `5226448`).

## Rename
- Dex++ is now DexMinus, made by trustwis-h (wish): https://github.com/trustwis-h/DexMinus
- Settings are saved to `DexMinusSettings.json`. An existing `DexPlusPlusSettings.json` is still read.
- The donation and Discord server sections were removed from the README.

## New features

### Dump Scripts
Right-click anything in the Explorer and choose **Dump Scripts**.

- Saves every script under your selection to `dex/dumps/Place_<id>_<date>/`.
- Folders match the game's hierarchy.
- Files end in `.lua` (ModuleScript), `.client.lua` (LocalScript) or `.server.lua` (server Script).
- Scripts are decompiled in parallel, so expect a short lag spike.
- Identical scripts are decompiled only once if your executor has `getscripthash`.
- Names that aren't valid file names are cleaned up, and duplicate names get a number.
- A notification shows how many were saved and how many failed.

### Script editor tabs
- Keep several scripts open at once. Each tab keeps its own text, cursor and scroll position.
- **View Script** opens a new tab, or reuses the current one if it's blank.
- Reopening a script keeps your edits.
- **+** opens a blank tab. **x** or middle-click closes one.
- **Dump Functions** adds its output to that script's tab.

### Explorer keyboard shortcuts
These work while the pointer is over the Explorer and no text box is focused.

| Keys | Action |
|---|---|
| Ctrl+C | Copy |
| Ctrl+X | Cut |
| Ctrl+Shift+V | Paste |
| Ctrl+D | Duplicate |
| Ctrl+G | Group |
| Ctrl+U | Ungroup |
| Del | Delete |
| Shift+Del | Delete children |
| F2 | Rename |

## Save Instance
- The fallback is now [UniversalSynSaveInstance](https://github.com/rbxlx/UniversalSynSaveInstance), loaded from the Codeberg copy that repository points to.
- It and its helper downloads are locked to specific versions, so an upstream change can't run until the version is updated in `main.lua`.
- It's downloaded only when you first save, not at startup.
- Executors whose `saveinstance` expects `(instance, options)` now work.

## Bug fixes

### Explorer
- **Only Nil Instances showing:** Dex was using a `cloneref` copy of `game`, which never matched the parent of any service. It now uses the normal reference.
- **Copy Path** gave wrong results for the same reason.

### Startup
- Executors without `cloneref` no longer break.
- A missing or failed download no longer stops Dex from loading.
- The Roblox API dump is fetched over HTTPS, with a backup source, and a corrupted cached copy is replaced.
- A broken plugin shows a warning instead of stopping startup.
- Old settings files keep newly added options.

### Decompiler
- A decompiler you already have is used first. Konstant is only a fallback, unless "Prefer Fallback Decompiler" is on.
- Advanced Decompiler is downloaded only when first used.
- An unreachable Konstant service shows an error message instead of crashing.
- Many Konstant requests at once are now spaced half a second apart.

### Other
- Console messages containing `<` or `&` display correctly.
- The Console no longer piles up connections over time.
- Save Instance and Settings no longer fail when place info can't be fetched.
- The settings reload prompt is created only once.
- Syntax errors are now reported instead of failing silently.
- Fixed a typo in a BindableEvent action.
- The Cut menu item now shows Ctrl+X.
- Saved file names no longer contain `/` or `"`.

## Performance

| Area | Change |
|---|---|
| Startup | Indexing the game is spread over frames instead of freezing |
| Explorer | Deleted items are cleaned up only where something was removed, not by scanning everything |
| Explorer | No rebuilding while minimized |
| Properties | No reloading while closed or minimized |
| Console | Rows are built only while the Console is visible |
| Script editor | Typing in large scripts only re-colors changed lines |
| 3D Preview | Auto Refresh runs one loop at most, and pauses while the window is hidden |

## Project files
- `build.py` runs from any folder, reads files as UTF-8, skips non-Lua files and builds in the same order on every system.
- `README.md` lists the new features and updated links.

To rebuild `out.lua` after editing the source:

```
python build.py
```

## Testing
The changes were tested with simulated Roblox objects, not by running them in Roblox.

## Known issues
- Pressing Ctrl+A in a very long script can pause briefly.
- Settings > Restart doesn't fully shut down the previous copy's background connections.
- Rarely, an item moved through several new folders in a single frame can stay listed under its old parent.

All three were already in the original code.
