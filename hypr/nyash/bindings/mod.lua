-- Keybindings shared by every shell profile. Omarchy's default bindings are
-- off (hyprland.lua), so every key that exists is defined in these files or
-- in shells/<profile>/bindings.lua.
--
-- Keybinding guideline
--   SUPER            do the main thing: core actions, main apps by first letter
--   SUPER+SHIFT      same key, alternate or bigger version
--   SUPER+ALT        window placement and precision
--   SUPER+CTRL       system and tools
--   SUPER+SHIFT+ALT  web apps and terminal apps by first letter
--   Shell keys (shells/<profile>/bindings.lua): every profile binds the same
--   keys with the same descriptions; only the backend differs. A key that one
--   shell can't back doesn't get added. List them in tests/keymap.shared.txt.
--   HJKL are for directions only. Use key names (1, minus), not code:N, so
--   tests/check-keymap.sh can verify them. Add new keys to tests/keymap.*.txt.
require("hypr.nyash.lib.utils").load("hypr.nyash.bindings", {
  "apps",
  "windows",
  "workspaces",
  "capture",
  "transparency",
  "display",
})
