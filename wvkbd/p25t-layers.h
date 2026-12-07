/* SPDX-License-Identifier: GPL-3.0-only (as wvkbd, whose LICENSE is the GPL version 3) */
/* p25t-layers.h - two wvkbd layers for the Teclast P25T, in the style of
 * Hacker's Keyboard (Android): a full US keyboard in 5 rows, and an Fn
 * layer with F1-F12, a number pad and Home/End/PgUp/PgDn/Ins/Del.
 * Included at the end of wvkbd 0.15's layout.mobintl.h by
 * 0001-p25t-layers.patch; layer names "p25t" and "p25tfn".
 *
 * Every row is 14.25 units wide. The arrow keys form an inverted T at the
 * bottom right, and the Home/End/PgUp/PgDn column stands above the left
 * arrow. Cmp + a letter gives wvkbd's accented letters (Cmp e -> é,
 * Cmp n -> ñ); Cmp + space shows the index of all layers.
 *
 * Key: {label, shift label, width, type, code, compose layer}
 * .scheme = 1 draws the key darker (special keys).
 */

static struct key keys_p25t[] = {
  {"`", "~", 0.75, Code, KEY_GRAVE},
  {"1", "!", 1.0, Code, KEY_1},
  {"2", "@", 1.0, Code, KEY_2},
  {"3", "#", 1.0, Code, KEY_3},
  {"4", "$", 1.0, Code, KEY_4},
  {"5", "%", 1.0, Code, KEY_5},
  {"6", "^", 1.0, Code, KEY_6},
  {"7", "&", 1.0, Code, KEY_7},
  {"8", "*", 1.0, Code, KEY_8},
  {"9", "(", 1.0, Code, KEY_9, &layouts[ComposeBracket]},
  {"0", ")", 1.0, Code, KEY_0, &layouts[ComposeBracket]},
  {"-", "_", 1.0, Code, KEY_MINUS, &layouts[ComposeMath]},
  {"=", "+", 1.0, Code, KEY_EQUAL, &layouts[ComposeMath]},
  {"⌫", "⌫", 1.5, Code, KEY_BACKSPACE, .scheme = 1},
  {"", "", 0.0, EndRow},

  {"Tab", "Tab", 1.25, Code, KEY_TAB, .scheme = 1},
  {"q", "Q", 1.0, Code, KEY_Q, &layouts[Emoji]},
  {"w", "W", 1.0, Code, KEY_W, &layouts[ComposeW]},
  {"e", "E", 1.0, Code, KEY_E, &layouts[ComposeE]},
  {"r", "R", 1.0, Code, KEY_R, &layouts[ComposeR]},
  {"t", "T", 1.0, Code, KEY_T, &layouts[ComposeT]},
  {"y", "Y", 1.0, Code, KEY_Y, &layouts[ComposeY]},
  {"u", "U", 1.0, Code, KEY_U, &layouts[ComposeU]},
  {"i", "I", 1.0, Code, KEY_I, &layouts[ComposeI]},
  {"o", "O", 1.0, Code, KEY_O, &layouts[ComposeO]},
  {"p", "P", 1.0, Code, KEY_P, &layouts[ComposeP]},
  {"[", "{", 1.0, Code, KEY_LEFTBRACE, &layouts[ComposeBracket]},
  {"]", "}", 1.0, Code, KEY_RIGHTBRACE, &layouts[ComposeBracket]},
  {"\\", "|", 1.0, Code, KEY_BACKSLASH},
  {"", "", 0.0, EndRow},

  {"Ctrl", "Ctrl", 1.5, Mod, Ctrl, .scheme = 1},
  {"a", "A", 1.0, Code, KEY_A, &layouts[ComposeA]},
  {"s", "S", 1.0, Code, KEY_S, &layouts[ComposeS]},
  {"d", "D", 1.0, Code, KEY_D, &layouts[ComposeD]},
  {"f", "F", 1.0, Code, KEY_F, &layouts[ComposeF]},
  {"g", "G", 1.0, Code, KEY_G, &layouts[ComposeG]},
  {"h", "H", 1.0, Code, KEY_H, &layouts[ComposeH]},
  {"j", "J", 1.0, Code, KEY_J, &layouts[ComposeJ]},
  {"k", "K", 1.0, Code, KEY_K, &layouts[ComposeK]},
  {"l", "L", 1.0, Code, KEY_L, &layouts[ComposeL]},
  {";", ":", 1.0, Code, KEY_SEMICOLON, &layouts[ComposePunctuation]},
  {"'", "\"", 1.0, Code, KEY_APOSTROPHE, &layouts[ComposeBracket]},
  {"Enter", "Enter", 1.75, Code, KEY_ENTER, .scheme = 1},
  {"", "", 0.0, EndRow},

  {"⇧", "⇫", 2.25, Mod, Shift, .scheme = 1},
  {"z", "Z", 1.0, Code, KEY_Z, &layouts[ComposeZ]},
  {"x", "X", 1.0, Code, KEY_X, &layouts[ComposeX]},
  {"c", "C", 1.0, Code, KEY_C, &layouts[ComposeC]},
  {"v", "V", 1.0, Code, KEY_V, &layouts[ComposeV]},
  {"b", "B", 1.0, Code, KEY_B, &layouts[ComposeB]},
  {"n", "N", 1.0, Code, KEY_N, &layouts[ComposeN]},
  {"m", "M", 1.0, Code, KEY_M, &layouts[ComposeM]},
  {",", "<", 1.0, Code, KEY_COMMA, &layouts[ComposeMath]},
  {".", ">", 1.0, Code, KEY_DOT, &layouts[ComposePunctuation]},
  {"/", "?", 1.0, Code, KEY_SLASH, &layouts[ComposePunctuation]},
  {"↑", "↑", 1.0, Code, KEY_UP, .scheme = 1},
  {"⇧", "⇫", 1.0, Mod, Shift, .scheme = 1},
  {"", "", 0.0, EndRow},

  {"Esc", "Esc", 1.5, Code, KEY_ESC, .scheme = 1},
  {"Cmp", "Cmp", 1.0, Compose, .scheme = 1},
  {"Alt", "Alt", 1.0, Mod, Alt, .scheme = 1},
  {"Sup", "Sup", 1.0, Mod, Super, .scheme = 1},
  {"", "", 4.75, Code, KEY_SPACE},
  {"Fn", "Fn", 1.0, Layout, 0, &layouts[P25tFn], .scheme = 1},
  {"Ctrl", "Ctrl", 1.0, Mod, Ctrl, .scheme = 1},
  {"←", "←", 1.0, Code, KEY_LEFT, .scheme = 1},
  {"↓", "↓", 1.0, Code, KEY_DOWN, .scheme = 1},
  {"→", "→", 1.0, Code, KEY_RIGHT, .scheme = 1},

  /* end of layout */
  {"", "", 0.0, Last},
};

static struct key keys_p25t_fn[] = {
  {"Esc", "Esc", 1.25, Code, KEY_ESC, .scheme = 1},
  {"F1", "F1", 1.5, Code, KEY_F1, .scheme = 1},
  {"F2", "F2", 1.5, Code, KEY_F2, .scheme = 1},
  {"F3", "F3", 1.5, Code, KEY_F3, .scheme = 1},
  {"F4", "F4", 1.5, Code, KEY_F4, .scheme = 1},
  {"7", "7", 1.0, Code, KEY_7},
  {"8", "8", 1.0, Code, KEY_8},
  {"9", "9", 1.0, Code, KEY_9},
  {"/", "/", 1.0, Code, KEY_SLASH},
  {"Home", "Home", 1.0, Code, KEY_HOME, .scheme = 1},
  {"⌫", "⌫", 2.0, Code, KEY_BACKSPACE, .scheme = 1},
  {"", "", 0.0, EndRow},

  {"Tab", "Tab", 1.25, Code, KEY_TAB, .scheme = 1},
  {"F5", "F5", 1.5, Code, KEY_F5, .scheme = 1},
  {"F6", "F6", 1.5, Code, KEY_F6, .scheme = 1},
  {"F7", "F7", 1.5, Code, KEY_F7, .scheme = 1},
  {"F8", "F8", 1.5, Code, KEY_F8, .scheme = 1},
  {"4", "4", 1.0, Code, KEY_4},
  {"5", "5", 1.0, Code, KEY_5},
  {"6", "6", 1.0, Code, KEY_6},
  {"*", "*", 1.0, Code, KEY_8, 0, Shift},
  {"End", "End", 1.0, Code, KEY_END, .scheme = 1},
  {"Ins", "Ins", 1.0, Code, KEY_INSERT, .scheme = 1},
  {"Del", "Del", 1.0, Code, KEY_DELETE, .scheme = 1},
  {"", "", 0.0, EndRow},

  {"Ctrl", "Ctrl", 1.25, Mod, Ctrl, .scheme = 1},
  {"F9", "F9", 1.5, Code, KEY_F9, .scheme = 1},
  {"F10", "F10", 1.5, Code, KEY_F10, .scheme = 1},
  {"F11", "F11", 1.5, Code, KEY_F11, .scheme = 1},
  {"F12", "F12", 1.5, Code, KEY_F12, .scheme = 1},
  {"1", "1", 1.0, Code, KEY_1},
  {"2", "2", 1.0, Code, KEY_2},
  {"3", "3", 1.0, Code, KEY_3},
  {"-", "-", 1.0, Code, KEY_MINUS},
  {"PgUp", "PgUp", 1.0, Code, KEY_PAGEUP, .scheme = 1},
  {"Enter", "Enter", 2.0, Code, KEY_ENTER, .scheme = 1},
  {"", "", 0.0, EndRow},

  {"⇧", "⇫", 1.25, Mod, Shift, .scheme = 1},
  {"Prt", "Prt", 1.5, Code, KEY_SYSRQ, .scheme = 1},
  {"ScrL", "ScrL", 1.5, Code, KEY_SCROLLLOCK, .scheme = 1},
  {"Brk", "Brk", 1.5, Code, KEY_PAUSE, .scheme = 1},
  {"NumL", "NumL", 1.5, Code, KEY_NUMLOCK, .scheme = 1},
  {"0", "0", 1.0, Code, KEY_0},
  {",", ",", 1.0, Code, KEY_COMMA},
  {".", ".", 1.0, Code, KEY_DOT},
  {"+", "+", 1.0, Code, KEY_EQUAL, 0, Shift},
  {"PgDn", "PgDn", 1.0, Code, KEY_PAGEDOWN, .scheme = 1},
  {"↑", "↑", 1.0, Code, KEY_UP, .scheme = 1},
  {"⇧", "⇫", 1.0, Mod, Shift, .scheme = 1},
  {"", "", 0.0, EndRow},

  {"Esc", "Esc", 1.5, Code, KEY_ESC, .scheme = 1},
  {"Cmp", "Cmp", 1.0, Compose, .scheme = 1},
  {"Alt", "Alt", 1.0, Mod, Alt, .scheme = 1},
  {"Sup", "Sup", 1.0, Mod, Super, .scheme = 1},
  {"", "", 4.75, Code, KEY_SPACE},
  {"Fn", "Fn", 1.0, BackLayer, .scheme = 1},
  {"Ctrl", "Ctrl", 1.0, Mod, Ctrl, .scheme = 1},
  {"←", "←", 1.0, Code, KEY_LEFT, .scheme = 1},
  {"↓", "↓", 1.0, Code, KEY_DOWN, .scheme = 1},
  {"→", "→", 1.0, Code, KEY_RIGHT, .scheme = 1},

  /* end of layout */
  {"", "", 0.0, Last},
};
