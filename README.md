# DexMinus
![Preview](./preview.png)

DexMinus is an extended version of Moon's Dex, made by [trustwis-h (wish)](https://github.com/trustwis-h). It is based on [Dex++](https://github.com/AZYsGithub/DexPlusPlus) by Chillz.

## Latest Version Script
```lua
loadstring(game:HttpGet("https://github.com/trustwis-h/DexMinus/releases/latest/download/out.lua"))()
```
For specific versions, go to [releases](https://github.com/trustwis-h/DexMinus/releases).

## What's the difference between Dex and DexMinus?
The original Dex has been discontinued and is missing some features.
Here are the features that were added/fixed. The full list of changes since Dex++ is in [CHANGES.md](./CHANGES.md).
- Using New Roblox Studio Icons
- Updated API
- Uses Konstant, [Advanced Decompiler](https://github.com/w-a-e/Advanced-Decompiler-V3) as a fallback decompiler (for shitsploits who doesn't have it)
    > 'getscriptbytecode' is required
- Uses [USSI](https://github.com/rbxlx/UniversalSynSaveInstance) as fallback saveinstance (UniversalSynSaveInstance https://discord.gg/wx4ThpAsmw)
- Dump Scripts (right click): saves every script under the selection to `dex/dumps`, in folders that mirror the game
- Script editor tabs, for keeping several scripts open at once
- Explorer keyboard shortcuts (with the pointer over the Explorer)
- Mobile Input Support (Window drag, resizing works fully on touch)
- Console Output
- Model Viewer (basically 3D Preview)
- Revived Save Instance (original Dex doesnt have it, but does in Dex 2.0)
- Click part to select (thx Toon :3)
- CodeFrame cursor offset (where cursor on textbox were not aligned properly)

## To Build
1. Download this repository
2. Ensure you have Python 3
3. Run build.py
4. The executable script will be created as out.lua

## Third Party Components
- Konstant Decompiler (Let me know)
- [UniversalSynapseSaveInstance (USSI)](https://codeberg.org/phoriah/UniversalSynSaveInstance)

## License
[![DexMinus License](https://img.shields.io/badge/DexMinus-License-green)](https://github.com/trustwis-h/DexMinus/blob/main/LICENSE)

[![USSI License](https://img.shields.io/badge/USSI-License-green)](https://codeberg.org/phoriah/UniversalSynSaveInstance/src/branch/main/LICENSE)

## Credits
- [wish](https://github.com/trustwis-h) – DexMinus
- [Chillz](https://github.com/AZYsGithub) – Dex++, which DexMinus is based on
- [Cazan](https://github.com/Cazzanos) – Helped develop the Model Viewer
- [Moon](https://github.com/LorekeeperZinnia/Dex) – Original Dex Explorer
- [Toon](https://github.com/Toon-arch) – Contributor and IY's Dex parts and components
