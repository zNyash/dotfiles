-- My Hyprland config, loaded after Omarchy's defaults
-- Each folder has a mod.lua, comment a line there to turn that thing off
require("hypr.nyash.lib.utils").load("hypr.nyash", {
  "system.mod",
  "devices.mod",
  "appearance.mod",
  "bindings.mod",
  "rules.mod",
  "shells.mod", -- last: shell profile bindings and colors
})
