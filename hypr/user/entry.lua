-- Personal Hyprland config, loaded after Omarchy's defaults.
-- Each folder has a mod.lua that loads the files next to it; comment a line
-- out there to disable that module. Paths are relative to ~/.config/hypr/user/.
require("hypr.user.lib.utils").load("hypr.user", {
  "system.mod",
  "devices.mod",
  "appearance.mod",
  "bindings.mod",
  "rules.mod",
  "shells.mod", -- last: shell profile bindings and colors
})
