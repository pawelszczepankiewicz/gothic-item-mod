# Item Highlight – Gothic II: Night of the Raven

A [Union](https://gothic-modding-community.github.io/gmc/zengin/union/) plugin that shows the names of items lying on the ground around the player and draws a coloured ring beneath each of them.

**Steam Workshop:** https://steamcommunity.com/sharedfiles/filedetails/?id=3859094333

![Preview](workshop/preview.jpg)

## Features

- Name, amount and distance above every item within range (5–30 m), e.g. `Gold x25 (4m)`
- Ring on the ground around each item
- Colours by category: weapons/ammo (orange), armour (blue), potions (pink), runes/scrolls/jewellery (purple), food/plants (green), documents (beige), gold and the rest (yellow)
- Far labels fade, near ones are drawn on top; closest items win when there are too many
- Hidden in the inventory and during dialogues; the focused item only gets a ring
- Toggle in game with a key (H by default)
- Settings menu in game: **Options → Union → Item Highlight**
- Menu and messages in English, Polish, German and Russian
- Tested with the DX11 renderer (GD3D11)

## Settings

Changed in the in-game menu and stored in `Gothic II\system\Gothic.ini`, section `[ITEMHIGHLIGHT]`:

| Key | Values | Default |
|---|---|---|
| `Enabled` | 0 / 1 | 1 |
| `RadiusIdx` | 5, 10, 15, 20, 25, 30 m (index 0–5) | 2 (15 m) |
| `ShowDistance` | 0 / 1 | 1 |
| `Rings` | 0 / 1 | 1 |
| `RingSizeIdx` | 50, 75, 100, 125, 150 % (index 0–4) | 2 (100 %) |
| `FontSizeIdx` | 50, 60, 70, 80, 90, 100 % (index 0–5) | 3 (80 %) |
| `ToggleKeyIdx` | H, J, K, U, Y, F6, F7, F8 (index 0–7) | 0 (H) |
| `MaxLabels` | 1–200 (ini only) | 40 |

## Installation (players)

1. Subscribe to **Union** and **Item Highlight** on the Steam Workshop.
2. Start the game through Steam and enable both in the Workshop launcher.

Manual install: copy `ItemHighlight.vdf` to `Gothic II\Data\` and start the game with Union.

## Building

Requirements: Windows, Visual Studio 2022 (or Build Tools) with the C++ x86 toolset and CMake, Git.

```powershell
git clone --recursive https://github.com/pawelszczepankiewicz/gothic-item-mod.git
cd gothic-item-mod
.\build.ps1            # builds G2A-Release and packs workshop\content\Data\ItemHighlight.vdf
.\build.ps1 -Install   # also copies the VDF into the game's Data folder for testing
```

`build.ps1` assumes the game in `E:\SteamLibrary\steamapps\common\Gothic II` – pass `-GameDir` to change it.

The VDF contains `SYSTEM\AUTORUN\ITEMHIGHLIGHT.DLL` (loaded by Union) and `SYSTEM\AUTORUN\ITEMHIGHLIGHT.D` (settings menu, loaded by zParserExtender). It must be an **uncompressed** volume – see `tools/Pack-Vdf.ps1` and `CLAUDE.md` for the format details that matter.

## Project layout

| Path | Contents |
|---|---|
| `src/Plugin.hpp` | Plugin code: settings, rendering, engine hooks |
| `menu/ItemHighlight.d` | In-game settings menu (Daedalus, UTF-8 without BOM) |
| `build.ps1` | Build + pack (+ install) |
| `tools/Pack-Vdf.ps1` | Packs files into a Gothic VDF volume |
| `tools/Capture-OnKey.ps1` | Saves screenshots on Page Down (for Workshop images) |
| `workshop/` | Workshop descriptions (BBCode, EN/PL), preview image, `update.bat` |
| `dependencies/union/` | union-api and gothic-api (git submodules) |

## Publishing an update

```bat
.\build.ps1
workshop\update.bat "What changed"
```

Uploads go through `GothicSteamWorkshopUploader.exe` from the game's `launcher` folder.

## Credits

- [Union API](https://gitlab.com/union-framework/union-api) and [Gothic API](https://gitlab.com/union-framework/gothic-api) by the Union team
- Project template: [union-plugin-template](https://github.com/gothicuef/union-plugin-template)
