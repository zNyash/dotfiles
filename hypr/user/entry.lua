-- Personal Hyprland modules, loaded after Omarchy's defaults.
-- Comment out a line to disable that module. Paths are relative to
-- ~/.config/hypr/user/ (e.g. "rules.osu" -> user/rules/osu.lua).
local modules = {
  -- System
  "system.env",
  "system.autostart",

  -- Devices
  "devices.monitors",
  "devices.input",

  -- Appearance
  "appearance.looknfeel",
  "appearance.vrr",
  -- "appearance.tearing",

  -- Keybindings
  "bindings.tiling",
  "bindings.apps",
  "bindings.display",

  -- Window rules
  "rules.opacity",
  "rules.osu",
  "rules.osu-offset-suggester",
  "rules.cliamp",
  "rules.discord",
  "rules.obs",
}

for _, module in ipairs(modules) do
  require("hypr.user." .. module)
end
