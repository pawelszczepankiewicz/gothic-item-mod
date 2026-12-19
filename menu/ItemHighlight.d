META
{
  Parser = Menu;
  After  = zUnionMenu.d;
};

// Item Highlight - settings menu (Options -> Union -> Item Highlight)
// File encoding: UTF-8 without BOM.
// Values are stored in Gothic.ini, section [ITEMHIGHLIGHT].
// Str_GetLocalizedString order: Russian, English, German, Polish.

const int ITEMHIGHLIGHT_MENU_TEXT_X    = 1000;
const int ITEMHIGHLIGHT_MENU_TEXT_DX   = 4500;
const int ITEMHIGHLIGHT_MENU_TEXT_DY   = 750;
const int ITEMHIGHLIGHT_MENU_CHOICE_X  = 5300;
const int ITEMHIGHLIGHT_MENU_CHOICE_DX = 1900;
const int ITEMHIGHLIGHT_MENU_CHOICE_DY = 350;
const int ITEMHIGHLIGHT_MENU_TITLE_Y   = 900;
const int ITEMHIGHLIGHT_MENU_START_Y   = 1500;
const int ITEMHIGHLIGHT_MENU_DY        = 550;
const int ITEMHIGHLIGHT_MENU_BACK_Y    = 6500;


// Entry in the Union plugin list
instance MENUITEM_UNION_AUTO_ITEMHIGHLIGHT(C_MENU_ITEM_UNION_DEF)
{
  text[0]          = "Item Highlight";
  text[1]          = Str_GetLocalizedString(
    "Подсветка предметов вокруг игрока",
    "Highlights items lying around the player",
    "Hebt Gegenstände um den Spieler hervor",
    "Podświetla przedmioty wokół gracza"
  );
  onselaction[0]   = SEL_ACTION_STARTMENU;
  onselaction_s[0] = "ITEMHIGHLIGHT_MENU_OPT";
};


instance ITEMHIGHLIGHT_MENU_OPT(C_MENU_DEF)
{
  backpic   = "MENU_INGAME.TGA";
  items[0]  = "ITEMHIGHLIGHT_MENUITEM_HEADLINE";
  items[1]  = "ITEMHIGHLIGHT_MENUITEM_ENABLED";
  items[2]  = "ITEMHIGHLIGHT_MENUITEM_ENABLED_CHOICE";
  items[3]  = "ITEMHIGHLIGHT_MENUITEM_RADIUS";
  items[4]  = "ITEMHIGHLIGHT_MENUITEM_RADIUS_CHOICE";
  items[5]  = "ITEMHIGHLIGHT_MENUITEM_DISTANCE";
  items[6]  = "ITEMHIGHLIGHT_MENUITEM_DISTANCE_CHOICE";
  items[7]  = "ITEMHIGHLIGHT_MENUITEM_RINGS";
  items[8]  = "ITEMHIGHLIGHT_MENUITEM_RINGS_CHOICE";
  items[9]  = "ITEMHIGHLIGHT_MENUITEM_RINGSIZE";
  items[10] = "ITEMHIGHLIGHT_MENUITEM_RINGSIZE_CHOICE";
  items[11] = "ITEMHIGHLIGHT_MENUITEM_FONTSIZE";
  items[12] = "ITEMHIGHLIGHT_MENUITEM_FONTSIZE_CHOICE";
  items[13] = "ITEMHIGHLIGHT_MENUITEM_KEY";
  items[14] = "ITEMHIGHLIGHT_MENUITEM_KEY_CHOICE";
  items[15] = "ITEMHIGHLIGHT_MENUITEM_BACK";
  flags     = flags | MENU_SHOW_INFO;
};


prototype C_ITEMHIGHLIGHT_MENU_TEXT(C_MENU_ITEM)
{
  C_MENU_ITEM_DEF();
  backpic        = "";
  posx           = ITEMHIGHLIGHT_MENU_TEXT_X;
  posy           = ITEMHIGHLIGHT_MENU_START_Y;
  dimx           = ITEMHIGHLIGHT_MENU_TEXT_DX;
  dimy           = ITEMHIGHLIGHT_MENU_TEXT_DY;
  flags          = flags | IT_EFFECTS_NEXT;
  fontname       = MENU_FONT_SMALL;
  onselaction[0] = SEL_ACTION_UNDEF;
};

prototype C_ITEMHIGHLIGHT_MENU_CHOICE(C_MENU_ITEM)
{
  C_MENU_ITEM_DEF();
  backpic               = "MENU_CHOICE_BACK.TGA";
  type                  = MENU_ITEM_CHOICEBOX;
  fontname              = MENU_FONT_SMALL;
  posx                  = ITEMHIGHLIGHT_MENU_CHOICE_X;
  posy                  = ITEMHIGHLIGHT_MENU_START_Y;
  dimx                  = ITEMHIGHLIGHT_MENU_CHOICE_DX;
  dimy                  = ITEMHIGHLIGHT_MENU_CHOICE_DY;
  flags                 = flags & ~IT_SELECTABLE;
  flags                 = flags | IT_TXT_CENTER;
  onchgsetoptionsection = "ITEMHIGHLIGHT";
};


instance ITEMHIGHLIGHT_MENUITEM_HEADLINE(C_MENU_ITEM_DEF)
{
  type    = MENU_ITEM_TEXT;
  posx    = 0;
  posy    = ITEMHIGHLIGHT_MENU_TITLE_Y;
  dimx    = 8100;
  flags   = flags & ~IT_SELECTABLE;
  flags   = flags | IT_TXT_CENTER;
  text[0] = Str_GetLocalizedString(
    "ПОДСВЕТКА ПРЕДМЕТОВ",
    "ITEM HIGHLIGHT",
    "GEGENSTÄNDE HERVORHEBEN",
    "PODŚWIETLANIE PRZEDMIOTÓW"
  );
};


// 1. Enabled
instance ITEMHIGHLIGHT_MENUITEM_ENABLED(C_ITEMHIGHLIGHT_MENU_TEXT)
{
  posy   += ITEMHIGHLIGHT_MENU_DY * 0;
  text[0] = Str_GetLocalizedString("Подсветка", "Highlighting", "Hervorhebung", "Podświetlanie");
  text[1] = Str_GetLocalizedString(
    "Показывать предметы вокруг игрока",
    "Show items around the player",
    "Gegenstände um den Spieler anzeigen",
    "Pokazuj przedmioty wokół gracza"
  );
};
instance ITEMHIGHLIGHT_MENUITEM_ENABLED_CHOICE(C_ITEMHIGHLIGHT_MENU_CHOICE)
{
  posy          += ITEMHIGHLIGHT_MENU_DY * 0;
  onchgsetoption = "Enabled";
  text[0]        = Str_GetLocalizedString("выкл|вкл", "off|on", "Aus|Ein", "wył.|wł.");
};


// 2. Radius
instance ITEMHIGHLIGHT_MENUITEM_RADIUS(C_ITEMHIGHLIGHT_MENU_TEXT)
{
  posy   += ITEMHIGHLIGHT_MENU_DY * 1;
  text[0] = Str_GetLocalizedString("Радиус", "Radius", "Radius", "Zasięg");
  text[1] = Str_GetLocalizedString(
    "Как далеко от игрока искать предметы",
    "How far from the player items are shown",
    "Wie weit vom Spieler Gegenstände angezeigt werden",
    "Jak daleko od gracza pokazywać przedmioty"
  );
};
instance ITEMHIGHLIGHT_MENUITEM_RADIUS_CHOICE(C_ITEMHIGHLIGHT_MENU_CHOICE)
{
  posy          += ITEMHIGHLIGHT_MENU_DY * 1;
  onchgsetoption = "RadiusIdx";
  text[0]        = "5 m|10 m|15 m|20 m|25 m|30 m";
};


// 3. Show distance
instance ITEMHIGHLIGHT_MENUITEM_DISTANCE(C_ITEMHIGHLIGHT_MENU_TEXT)
{
  posy   += ITEMHIGHLIGHT_MENU_DY * 2;
  text[0] = Str_GetLocalizedString("Показывать расстояние", "Show distance", "Entfernung anzeigen", "Pokaż odległość");
  text[1] = Str_GetLocalizedString(
    "Добавляет расстояние в метрах к названию",
    "Adds the distance in metres to the name",
    "Fügt die Entfernung in Metern zum Namen hinzu",
    "Dopisuje odległość w metrach do nazwy"
  );
};
instance ITEMHIGHLIGHT_MENUITEM_DISTANCE_CHOICE(C_ITEMHIGHLIGHT_MENU_CHOICE)
{
  posy          += ITEMHIGHLIGHT_MENU_DY * 2;
  onchgsetoption = "ShowDistance";
  text[0]        = Str_GetLocalizedString("выкл|вкл", "off|on", "Aus|Ein", "wył.|wł.");
};


// 4. Rings
instance ITEMHIGHLIGHT_MENUITEM_RINGS(C_ITEMHIGHLIGHT_MENU_TEXT)
{
  posy   += ITEMHIGHLIGHT_MENU_DY * 3;
  text[0] = Str_GetLocalizedString("Круги на земле", "Rings on the ground", "Ringe am Boden", "Kółka na ziemi");
  text[1] = Str_GetLocalizedString(
    "Рисовать круг вокруг каждого предмета",
    "Draw a ring around each item",
    "Einen Ring um jeden Gegenstand zeichnen",
    "Rysuj kółko wokół każdego przedmiotu"
  );
};
instance ITEMHIGHLIGHT_MENUITEM_RINGS_CHOICE(C_ITEMHIGHLIGHT_MENU_CHOICE)
{
  posy          += ITEMHIGHLIGHT_MENU_DY * 3;
  onchgsetoption = "Rings";
  text[0]        = Str_GetLocalizedString("выкл|вкл", "off|on", "Aus|Ein", "wył.|wł.");
};


// 5. Ring size
instance ITEMHIGHLIGHT_MENUITEM_RINGSIZE(C_ITEMHIGHLIGHT_MENU_TEXT)
{
  posy   += ITEMHIGHLIGHT_MENU_DY * 4;
  text[0] = Str_GetLocalizedString("Размер кругов", "Ring size", "Ringgröße", "Rozmiar kółek");
  text[1] = Str_GetLocalizedString(
    "Размер круга вокруг предмета",
    "Size of the ring around an item",
    "Größe des Rings um einen Gegenstand",
    "Wielkość kółka wokół przedmiotu"
  );
};
instance ITEMHIGHLIGHT_MENUITEM_RINGSIZE_CHOICE(C_ITEMHIGHLIGHT_MENU_CHOICE)
{
  posy          += ITEMHIGHLIGHT_MENU_DY * 4;
  onchgsetoption = "RingSizeIdx";
  text[0]        = "50%|75%|100%|125%|150%";
};


// 6. Font size
instance ITEMHIGHLIGHT_MENUITEM_FONTSIZE(C_ITEMHIGHLIGHT_MENU_TEXT)
{
  posy   += ITEMHIGHLIGHT_MENU_DY * 5;
  text[0] = Str_GetLocalizedString("Размер текста", "Text size", "Textgröße", "Rozmiar napisów");
  text[1] = Str_GetLocalizedString(
    "Размер названий предметов",
    "Size of the item names",
    "Größe der Gegenstandsnamen",
    "Wielkość nazw przedmiotów"
  );
};
instance ITEMHIGHLIGHT_MENUITEM_FONTSIZE_CHOICE(C_ITEMHIGHLIGHT_MENU_CHOICE)
{
  posy          += ITEMHIGHLIGHT_MENU_DY * 5;
  onchgsetoption = "FontSizeIdx";
  text[0]        = "50%|60%|70%|80%|90%|100%";
};


// 7. Toggle key
instance ITEMHIGHLIGHT_MENUITEM_KEY(C_ITEMHIGHLIGHT_MENU_TEXT)
{
  posy   += ITEMHIGHLIGHT_MENU_DY * 6;
  text[0] = Str_GetLocalizedString("Клавиша вкл/выкл", "Toggle key", "Umschalttaste", "Klawisz wł./wył.");
  text[1] = Str_GetLocalizedString(
    "Клавиша для включения и выключения подсветки в игре",
    "Key that turns highlighting on and off in game",
    "Taste zum Ein- und Ausschalten im Spiel",
    "Klawisz włączający i wyłączający podświetlanie w grze"
  );
};
instance ITEMHIGHLIGHT_MENUITEM_KEY_CHOICE(C_ITEMHIGHLIGHT_MENU_CHOICE)
{
  posy          += ITEMHIGHLIGHT_MENU_DY * 6;
  onchgsetoption = "ToggleKeyIdx";
  text[0]        = "H|J|K|U|Y|F6|F7|F8";
};


instance ITEMHIGHLIGHT_MENUITEM_BACK(C_MENU_ITEM_DEF)
{
  posx           = 1000;
  posy           = ITEMHIGHLIGHT_MENU_BACK_Y;
  dimx           = 6192;
  onselaction[0] = SEL_ACTION_BACK;
  flags          = flags | IT_TXT_CENTER;
  text[0]        = Str_GetLocalizedString("НАЗАД", "BACK", "ZURÜCK", "WRÓĆ");
};
