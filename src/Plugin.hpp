// This file is included separately for each engine version
//
// ItemHighlight - shows the names of items lying on the ground around the player.
//
// Settings: in game under Options -> Union -> Item Highlight (menu\ItemHighlight.d),
// stored in Gothic.ini, section [ITEMHIGHLIGHT]:
//   Enabled      = 1   ; highlighting on/off (also toggled in game with the toggle key)
//   RadiusIdx    = 2   ; 5|10|15|20|25|30 m
//   ShowDistance = 1   ; append "(4m)" to the names
//   Rings        = 1   ; ring on the ground around each item
//   RingSizeIdx  = 2   ; 50|75|100|125|150 %
//   FontSizeIdx  = 3   ; 50|60|70|80|90|100 % of the normal game font
//   ToggleKeyIdx = 0   ; H|J|K|U|Y|F6|F7|F8
//   MaxLabels    = 40  ; ini only: max labels drawn at once (the closest ones win)

#include <vector>
#include <algorithm>
#include <cstring>
#include <cmath>

namespace GOTHIC_NAMESPACE
{
	namespace ItemHighlight
	{
		static bool  enabled   = true;
		static float radius    = 1500.0f;
		static int   maxLabels = 40;
		static int   toggleKey = KEY_H;
		static float fontScale = 0.8f;
		static bool  rings     = true;
		static float ringScale = 1.0f;
		static bool  loaded    = false;

		// Scaled copy of the screen font: same texture and glyph UVs, smaller height and widths,
		// so the engine draws the same letters into smaller quads. Never destroyed (lives in static memory).
		alignas(16) static unsigned char smallFontMem[sizeof(zCFont)];
		static zCFont* smallFont    = nullptr;
		static zCFont* smallFontSrc = nullptr;
		static float   smallFontFor = 0.0f;

		static zCFont* GetLabelFont(zCFont* src)
		{
			if (!src || fontScale >= 0.99f)
				return src;
			if (smallFont && smallFontSrc == src && smallFontFor == fontScale)
				return smallFont;

			std::memcpy(smallFontMem, src, sizeof(zCFont));
			smallFont = reinterpret_cast<zCFont*>(smallFontMem);
			smallFont->height = (std::max)(1, static_cast<int>(std::lround(src->height * fontScale)));
			for (int i = 0; i < zFONT_MAX_LETTER; i++)
			{
				const int w = src->width[i];
				smallFont->width[i] = w ? static_cast<unsigned char>((std::max)(1L, std::lround(w * fontScale))) : 0;
			}
			smallFontSrc = src;
			smallFontFor = fontScale;
			return smallFont;
		}

		struct Label
		{
			oCItem* item;
			float   dist;
		};

		// Values behind the choice boxes of the settings menu (menu\ItemHighlight.d).
		static const float RADIUS_VALUES[]    = { 500.0f, 1000.0f, 1500.0f, 2000.0f, 2500.0f, 3000.0f };
		static const float RINGSIZE_VALUES[]  = { 0.5f, 0.75f, 1.0f, 1.25f, 1.5f };
		static const float FONTSIZE_VALUES[]  = { 0.5f, 0.6f, 0.7f, 0.8f, 0.9f, 1.0f };
		static const int   TOGGLEKEY_VALUES[] = { KEY_H, KEY_J, KEY_K, KEY_U, KEY_Y, KEY_F6, KEY_F7, KEY_F8 };
		static const char* const SECTION = "ITEMHIGHLIGHT";

		static bool showDistance = true;

		template <class T, size_t N>
		static T Pick(const T (&values)[N], int idx)
		{
			if (idx < 0) idx = 0;
			if (idx >= static_cast<int>(N)) idx = static_cast<int>(N) - 1;
			return values[idx];
		}

		// --- Language (for in-game messages) ---------------------------------------------------
		enum class Lang { English, Polish, German, Russian };
		static Lang lang = Lang::English;

		static void DetectLanguage()
		{
			// Same setting Union uses for Str_GetLocalizedString: SystemPack.ini, [CORE] Language
			char exePath[MAX_PATH] = {};
			GetModuleFileNameA(nullptr, exePath, MAX_PATH);
			char* slash = strrchr(exePath, '\\');
			if (slash) *(slash + 1) = 0;
			char iniPath[MAX_PATH] = {};
			strcpy_s(iniPath, exePath);
			strcat_s(iniPath, "SystemPack.ini");

			char value[32] = {};
			GetPrivateProfileStringA("CORE", "Language", "", value, sizeof(value), iniPath);
			char* v = value;
			while (*v == ' ') v++;

			if (!_strnicmp(v, "POL", 3))      lang = Lang::Polish;
			else if (!_strnicmp(v, "RUS", 3)) lang = Lang::Russian;
			else if (!_strnicmp(v, "DEU", 3) || !_strnicmp(v, "GER", 3)) lang = Lang::German;
			else if (!_strnicmp(v, "ENG", 3)) lang = Lang::English;
			else
			{
				switch (PRIMARYLANGID(GetUserDefaultUILanguage()))
				{
				case LANG_POLISH:  lang = Lang::Polish;  break;
				case LANG_RUSSIAN: lang = Lang::Russian; break;
				case LANG_GERMAN:  lang = Lang::German;  break;
				default:           lang = Lang::English; break;
				}
			}
		}

		// Strings are in the game's codepage (1250 Polish, 1251 Russian, 1252 German/English).
		static const char* MessageOnOff(bool on)
		{
			switch (lang)
			{
			case Lang::Polish:  return on ? "Pod\x9Cwietlanie przedmiot\xF3w: w\xB3." : "Pod\x9Cwietlanie przedmiot\xF3w: wy\xB3.";
			case Lang::German:  return on ? "Gegenst\xE4nde hervorheben: Ein" : "Gegenst\xE4nde hervorheben: Aus";
			case Lang::Russian: return on ? "\xCF\xEE\xE4\xF1\xE2\xE5\xF2\xEA\xE0 \xEF\xF0\xE5\xE4\xEC\xE5\xF2\xEE\xE2: \xE2\xEA\xEB"
			                              : "\xCF\xEE\xE4\xF1\xE2\xE5\xF2\xEA\xE0 \xEF\xF0\xE5\xE4\xEC\xE5\xF2\xEE\xE2: \xE2\xFB\xEA\xEB";
			default:            return on ? "Item Highlight: on" : "Item Highlight: off";
			}
		}

		// --- Settings ------------------------------------------------------------------------
		// Write defaults for missing keys so the menu choice boxes show the right values.
		static void WriteDefaults()
		{
			const zSTRING section = SECTION;
			if (!zoptions->EntryExists(section, "Enabled"))      zoptions->WriteBool(section, "Enabled", 1, 0);
			if (!zoptions->EntryExists(section, "RadiusIdx"))    zoptions->WriteInt(section, "RadiusIdx", 2, 0);
			if (!zoptions->EntryExists(section, "ShowDistance")) zoptions->WriteBool(section, "ShowDistance", 1, 0);
			if (!zoptions->EntryExists(section, "Rings"))        zoptions->WriteBool(section, "Rings", 1, 0);
			if (!zoptions->EntryExists(section, "RingSizeIdx"))  zoptions->WriteInt(section, "RingSizeIdx", 2, 0);
			if (!zoptions->EntryExists(section, "FontSizeIdx"))  zoptions->WriteInt(section, "FontSizeIdx", 3, 0);
			if (!zoptions->EntryExists(section, "ToggleKeyIdx")) zoptions->WriteInt(section, "ToggleKeyIdx", 0, 0);
			if (!zoptions->EntryExists(section, "MaxLabels"))    zoptions->WriteInt(section, "MaxLabels", 40, 0);
		}

		static void LoadSettings()
		{
			if (!zoptions)
				return;

			if (!loaded)
			{
				DetectLanguage();
				WriteDefaults();
			}

			const zSTRING section = SECTION;
			enabled      = zoptions->ReadBool(section, "Enabled", 1) != 0;
			radius       = Pick(RADIUS_VALUES, zoptions->ReadInt(section, "RadiusIdx", 2));
			showDistance = zoptions->ReadBool(section, "ShowDistance", 1) != 0;
			rings        = zoptions->ReadBool(section, "Rings", 1) != 0;
			ringScale    = Pick(RINGSIZE_VALUES, zoptions->ReadInt(section, "RingSizeIdx", 2));
			fontScale    = Pick(FONTSIZE_VALUES, zoptions->ReadInt(section, "FontSizeIdx", 3));
			toggleKey    = Pick(TOGGLEKEY_VALUES, zoptions->ReadInt(section, "ToggleKeyIdx", 0));
			maxLabels    = zoptions->ReadInt(section, "MaxLabels", 40);

			if (maxLabels < 1)   maxLabels = 1;
			if (maxLabels > 200) maxLabels = 200;
			loaded = true;
		}

		// World position -> virtual screen coordinates (0..8191). False if off screen / behind camera.
		static bool ProjectToScreen(const zVEC3& world, int& vx, int& vy)
		{
			zCCamera* cam = zCCamera::activeCam;
			if (!cam)
				return false;

			zVEC3 v = cam->camMatrix * world;
			if (v[2] <= 1.0f)
				return false;

			float px = 0.0f, py = 0.0f;
			cam->Project(&v, px, py);
			vx = screen->anx(static_cast<int>(px));
			vy = screen->any(static_cast<int>(py));
			return vx >= 0 && vx <= 8191 && vy >= 0 && vy <= 8191;
		}

		static bool IsGameplayActive()
		{
			if (!ogame || !player || !screen || !zCCamera::activeCam)
				return false;
			if (ogame->singleStep)
				return false;
			if (player->inventory2.IsOpen())
				return false;
			if (!oCInformationManager::GetInformationManager().HasFinished())
				return false; // dialogue running
			return true;
		}

		static zCOLOR ColorFor(oCItem* item, float dist)
		{
			if (item->HasFlag(ITM_CAT_NF) || item->HasFlag(ITM_CAT_FF) || item->HasFlag(ITM_CAT_MUN))
				return zCOLOR(255, 140, 90);   // weapons / ammo: orange
			if (item->HasFlag(ITM_CAT_ARMOR))
				return zCOLOR(150, 190, 255);  // armour: blue
			if (item->HasFlag(ITM_CAT_POTION))
				return zCOLOR(255, 110, 200);  // potions: pink
			if (item->HasFlag(ITM_CAT_RUNE) || item->HasFlag(ITM_CAT_MAGIC))
				return zCOLOR(190, 140, 255);  // runes, scrolls, rings, amulets: purple
			if (item->HasFlag(ITM_CAT_FOOD))
				return zCOLOR(140, 230, 120);  // food & plants: green
			if (item->HasFlag(ITM_CAT_DOCS))
				return zCOLOR(230, 220, 180);  // documents: beige
			return zCOLOR(255, 225, 90);       // everything else (gold, misc): yellow
		}

		// Ring on the ground around the item (two concentric circles for a slightly thicker line).
		static void DrawRing(oCItem* item, const zCOLOR& color)
		{
			if (!zlineCache)
				return;

			const zTBBox3D& bb = item->bbox3D;
			const float cx = (bb.mins[0] + bb.maxs[0]) * 0.5f;
			const float cz = (bb.mins[2] + bb.maxs[2]) * 0.5f;
			const float y  = bb.mins[1] + 3.0f;
			const float ex = (bb.maxs[0] - bb.mins[0]) * 0.5f;
			const float ez = (bb.maxs[2] - bb.mins[2]) * 0.5f;
			float r = (sqrtf(ex * ex + ez * ez) * 0.8f + 5.0f) * ringScale;
			if (r < 15.0f * ringScale) r = 15.0f * ringScale;
			if (r > 50.0f * ringScale) r = 50.0f * ringScale;

			const int   segments = 24;
			const float step     = 6.2831853f / segments;
			for (int ring = 0; ring < 2; ring++)
			{
				const float rr = r + ring * 2.0f;
				zVEC3 prev(cx + rr, y, cz);
				for (int i = 1; i <= segments; i++)
				{
					const float a = i * step;
					zVEC3 cur(cx + rr * cosf(a), y, cz + rr * sinf(a));
					zlineCache->Line3D(prev, cur, color, 0);
					prev = cur;
				}
			}
		}

		static void Render()
		{
			if (!loaded)
				LoadSettings();

			if (zinput && zinput->KeyToggled(toggleKey))
			{
				enabled = !enabled;
				if (zoptions)
					zoptions->WriteBool(SECTION, "Enabled", enabled ? 1 : 0, 0); // keep menu + next session in sync
				if (ogame && ogame->GetTextView())
					ogame->GetTextView()->PrintTimedCXY(MessageOnOff(enabled), 1500.0f, nullptr);
			}

			if (!enabled || !IsGameplayActive())
				return;

			oCWorld* world = ogame->GetGameWorld();
			if (!world || !world->voblist_items)
				return;

			const zVEC3 playerPos = player->GetPositionWorld();
			const float radius2   = radius * radius;

			std::vector<Label> labels;
			for (zCListSort<oCItem>* node = world->voblist_items->next; node; node = node->next)
			{
				oCItem* item = node->data;
				if (!item || !item->homeWorld)
					continue;
				if (item->HasFlag(ITM_FLAG_NFOCUS))
					continue; // items the game itself does not allow to focus

				const zVEC3 d = item->GetPositionWorld() - playerPos;
				const float dist2 = d[0] * d[0] + d[1] * d[1] + d[2] * d[2];
				if (dist2 > radius2)
					continue;

				labels.push_back({ item, sqrtf(dist2) });
			}

			if (labels.empty())
				return;

			std::sort(labels.begin(), labels.end(), [](const Label& a, const Label& b) { return a.dist < b.dist; });
			if (static_cast<int>(labels.size()) > maxLabels)
				labels.resize(maxLabels);

			zCCamera::activeCam->Activate();
			oCItem* focus = player->GetFocusVob() ? zDYNAMIC_CAST<oCItem>(player->GetFocusVob()) : nullptr;
			const zCOLOR oldColor = screen->fontColor;
			zCFont*      oldFont  = screen->GetFont();
			zCFont*      labelFont = GetLabelFont(oldFont);
			if (labelFont)
				screen->SetFont(labelFont);
			const int    fontH    = screen->FontY();

			// Draw farthest first so that nearer labels end up on top.
			for (auto it = labels.rbegin(); it != labels.rend(); ++it)
			{
				oCItem* item = it->item;
				// Fade far labels a little.
				zCOLOR color = ColorFor(item, it->dist);
				const float t = it->dist / radius;
				color.alpha = static_cast<unsigned char>(255 - 135 * t);

				if (rings)
					DrawRing(item, color);

				if (item == focus)
					continue; // the game already shows the focused item's name

				const zTBBox3D& bb = item->bbox3D;
				zVEC3 top((bb.mins[0] + bb.maxs[0]) * 0.5f, bb.maxs[1] + 15.0f, (bb.mins[2] + bb.maxs[2]) * 0.5f);

				int vx, vy;
				if (!ProjectToScreen(top, vx, vy))
					continue;

				zSTRING text = item->name;
				if (text.IsEmpty())
					text = item->GetInstanceName();
				if (item->amount > 1)
					text = text + " x" + zSTRING(item->amount);
				if (showDistance)
					text = text + " (" + zSTRING(static_cast<int>(it->dist / 100.0f + 0.5f)) + "m)";

				screen->SetFontColor(color);
				const int x = vx - screen->FontSize(text) / 2;
				const int y = vy - fontH;
				screen->Print(x, y, text);
			}

			screen->SetFontColor(oldColor);
			if (oldFont)
				screen->SetFont(oldFont);
		}
	}

	void Game_EntryPoint()
	{

	}

	void Game_Init()
	{
		ItemHighlight::LoadSettings();
	}

	void Game_Exit()
	{

	}

	void Game_PreLoop()
	{

	}

	static bool menuWasOpen = false;

	void Game_Loop()
	{
		// A menu (possibly our settings menu) was shown since the last frame -> re-read Gothic.ini values.
		if (menuWasOpen)
		{
			menuWasOpen = false;
			ItemHighlight::LoadSettings();
		}
		ItemHighlight::Render();
	}

	void Game_PostLoop()
	{

	}

	void Game_MenuLoop()
	{
		menuWasOpen = true;
	}

	void Game_SaveBegin()
	{

	}

	void Game_SaveEnd()
	{

	}

	void LoadBegin()
	{

	}

	void LoadEnd()
	{

	}

	void Game_LoadBegin_NewGame()
	{
		LoadBegin();
	}

	void Game_LoadEnd_NewGame()
	{
		LoadEnd();
	}

	void Game_LoadBegin_SaveGame()
	{
		LoadBegin();
	}

	void Game_LoadEnd_SaveGame()
	{
		LoadEnd();
	}

	void Game_LoadBegin_ChangeLevel()
	{
		LoadBegin();
	}

	void Game_LoadEnd_ChangeLevel()
	{
		LoadEnd();
	}

	void Game_LoadBegin_TriggerChangeLevel()
	{

	}

	void Game_LoadEnd_TriggerChangeLevel()
	{

	}

	void Game_Pause()
	{

	}

	void Game_Unpause()
	{

	}

	void Game_DefineExternals()
	{

	}

	void Game_ApplySettings()
	{

	}

	void __fastcall oCGame_Init(oCGame* self, void* vtable);
	auto Hook_oCGame_Init = Union::CreateHook(reinterpret_cast<void*>(zSwitch(0x00636F50, 0x0065D480, 0x006646D0, 0x006C1060)), &oCGame_Init, Union::HookType::Hook_Detours);
	void __fastcall oCGame_Init(oCGame* self, void* vtable)
	{
		Hook_oCGame_Init(self, vtable);
		Game_Init();
	}

	void __fastcall zCMenu_Render(zCMenu* self, void* vtable);
	auto Hook_zCMenu_Render = Union::CreateHook(reinterpret_cast<void*>(zSwitch(0x004D0DA0, 0x004E14E0, 0x004DB270, 0x004DDC20)), &zCMenu_Render, Union::HookType::Hook_Detours);
	void __fastcall zCMenu_Render(zCMenu* self, void* vtable)
	{
		Hook_zCMenu_Render(self, vtable);
		Game_MenuLoop();
	}

	void __fastcall oCGame_MainWorld_Render(Union::Registers& reg);
	auto Partial_zCWorld_Render = Union::CreatePartialHook(reinterpret_cast<void*>(zSwitch(0x0063DC76, 0x0066498B, 0x0066BA76, 0x006C87EB)), &oCGame_MainWorld_Render);
	void __fastcall oCGame_MainWorld_Render(Union::Registers& reg)
	{
		Game_Loop();
	}
}
