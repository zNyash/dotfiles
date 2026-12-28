-- Keys for every shell. Omarchy's default binds are off, so all keys are here
-- or in shells/<shell>/bindings.lua
--
-- How I pick keys
--   SUPER            main stuff, apps by first letter
--   SUPER+SHIFT      same key, bigger version
--   SUPER+ALT        window placement
--   SUPER+CTRL       system and tools
--   SUPER+SHIFT+ALT  web apps and terminal apps
--   HJKL only for directions
require("hypr.nyash.lib.utils").load("hypr.nyash.bindings", {
  "apps",
  "windows",
  "workspaces",
  "capture",
  "transparency",
  "display",
})
