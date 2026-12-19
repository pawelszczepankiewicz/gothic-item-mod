# Item Highlight – Union plugin for Gothic II: Night of the Raven

Shows names, amount, distance and a ground ring for items lying around the player.
Published on Steam Workshop: ID **3859094333** (public).
https://steamcommunity.com/sharedfiles/filedetails/?id=3859094333

## Layout
- `src/Plugin.hpp` – all plugin code (settings, rendering, hooks). `src/Plugin.cpp` includes it once per engine; only **G2A** is built.
- `menu/ItemHighlight.d` – settings menu (Options → Union → Item Highlight), Daedalus menu script loaded by zParserExtender. **UTF-8 without BOM.** `Str_GetLocalizedString` order: Russian, English, German, Polish.
- `tools/Pack-Vdf.ps1` – packs files into a VDF under `SYSTEM\AUTORUN\`.
- `workshop/` – Workshop content (`content/Data/ItemHighlight.vdf`), `update.bat`, descriptions (BBCode, PL/EN), `preview.jpg` (500×500), screenshots.
- `dependencies/union/` – union-api + gothic-api git submodules (from union-plugin-template).

## Build & test
- `.\build.ps1` – loads MSVC x86 env (VS 2022 Build Tools), CMake preset `G2A-Release`, packs `menu\ItemHighlight.d` + DLL into `workshop\content\Data\ItemHighlight.vdf`.
- `.\build.ps1 -Install` – also copies the VDF to `E:\SteamLibrary\steamapps\common\Gothic II\Data\`. Remove that copy again before testing the Workshop version (otherwise it loads twice).
- The game must be started via Steam → Workshop launcher with **Union** enabled; without Union the plugin is not loaded.
- Quick crash check without the launcher: run `system\Gothic2.exe -game:GothicGame.ini` from the game's `system` folder (works because the launcher already copied mod files there).
- Crash diagnosis that worked: ProcDump (`C:\Users\pawel\source\tools\procdump`) with `-e 1 -f E06D7363 -ma -w Gothic2.exe`, then `C:\Users\pawel\source\tools\dumpinfo\dumpinfo.exe <dmp>` prints exception, `what()` text and stack modules. Windows event log (Application, ID 1000) shows crash times.

## VDF format gotchas (both caused startup crashes)
- Signature must be `PSVDSC_V2.00` + **`\n\r\n\r`** (LF CR LF CR), not CRLF CRLF.
- Last header field: **`0x50` = uncompressed**. `0xA0` marks Union-compressed data → `vdfs32g.dll` throws "Decompress failed." Union.vdf, zUtilities, QuickLoot use 0xA0 (compressed); ours must be 0x50.
- Dirs: type `0x80000000`, last entry in a dir `|0x40000000`; dir offset = index of first child entry.

## Settings (Gothic.ini, section `[ITEMHIGHLIGHT]`)
Menu choice boxes store **indices**, mapped in `Plugin.hpp` (`RADIUS_VALUES`, `RINGSIZE_VALUES`, `FONTSIZE_VALUES`, `TOGGLEKEY_VALUES`) – keep them in sync with the `text[0]` lists in `menu/ItemHighlight.d`.
Keys: `Enabled`, `RadiusIdx`, `ShowDistance`, `Rings`, `RingSizeIdx`, `FontSizeIdx`, `ToggleKeyIdx`, `MaxLabels` (ini only). Defaults are written on first start so the menu shows correct values. Settings are re-read after any menu was shown (zCMenu::Render hook); the toggle key writes `Enabled` back to the ini.
Language for in-game messages comes from `system\SystemPack.ini` `[CORE] Language` (POL/ENG/DEU/RUS); strings are hard-coded in the game codepage (1250/1251/1252).

## Rendering notes
- Labels: `screen->Print` in a partial hook inside oCGame world render; smaller text = a memcpy'd copy of the screen `zCFont` with scaled `height`/`width[]` (no native font scaling). Works with GD3D11.
- Rings: `zlineCache->Line3D` circles (two concentric) on the item's bbox bottom, no depth test.
- The user plays with GD3D11 (DX11 renderer); **F11 opens the GD3D11 settings panel** – don't use it for anything.

## Publishing / Workshop
- Upload only via `launcher\GothicSteamWorkshopUploader.exe` (not steamcmd). Update: `workshop\update.bat "change note"` after `build.ps1`.
- `publish` with the long BBCode description failed at commit ("app ID is invalid … or preview smaller than 16 bytes"); a short `--description` worked. The uploader cannot change descriptions afterwards – edit them on the Workshop page.
- Workshop page should list **Union** as a Required Item.
- Check status without login: POST `https://api.steampowered.com/ISteamRemoteStorage/GetPublishedFileDetails/v1/` with `itemcount=1&publishedfileids[0]=3859094333` (`visibility` 0 = public).

## Ideas not done yet
Hide items behind walls (line of sight), mark items owned by NPCs (theft), value/category filters, hold-key mode, merge nearby stacks, off-screen arrows, label shadow.
